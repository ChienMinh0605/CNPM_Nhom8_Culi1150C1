#include "services/MediaService.h"

#include <drogon/drogon.h>

#include <set>

#include "integrations/MediaStorage.h"
#include "repositories/ArtifactRepository.h"
#include "repositories/MediaAssetRepository.h"
#include "services/ArtifactService.h"
#include "utils/DbCommit.h"
#include "utils/MediaRules.h"

namespace dcsv {

namespace {

const char *ARTIFACT_NOT_FOUND = "Không tìm thấy hồ sơ hiện vật";

ArtifactError pendingLocked() {
  return ArtifactError("CONTENT_LOCKED",
                       "Hiện vật đang chờ duyệt, chưa sửa được hồ sơ, ảnh và video");
}

drogon::Task<> markEditedOrThrow(drogon::orm::DbClientPtr db, long artifactId) {
  if (co_await ArtifactRepository::markEdited(db, artifactId)) co_return;
  // Câu UPDATE bỏ qua hồ sơ Chờ duyệt: còn hồ sơ nghĩa là đang bị khóa.
  if (co_await ArtifactRepository::exists(db, artifactId)) throw pendingLocked();
  throw ArtifactError("NOT_FOUND", ARTIFACT_NOT_FOUND);
}

drogon::Task<MediaAsset> findOrThrow(drogon::orm::DbClientPtr db, long id) {
  std::optional<MediaAsset> media = co_await MediaAssetRepository::findById(db, id);
  if (!media) throw ArtifactError("NOT_FOUND", "Không tìm thấy ảnh hoặc video");
  co_return *media;
}

}  // namespace

const MediaService &MediaService::defaultInstance() {
  static const MediaService instance(MediaStorage::defaultInstance());
  return instance;
}

std::string MediaService::checkImage(const drogon::HttpFile &file) {
  const std::string problem = imageProblem(file.fileContent());
  if (!problem.empty()) {
    throw ArtifactError("INVALID_FILE",
                        "Ảnh \"" + file.getFileName() + "\": " + problem);
  }
  return *detectImageType(file.fileContent());
}

drogon::Task<std::vector<MediaAsset>> MediaService::uploadImagesCoro(
    long artifactId, std::vector<drogon::HttpFile> files) const {
  if (files.empty()) {
    throw ArtifactError("INVALID_FILE", "Cần chọn ít nhất một ảnh");
  }
  std::vector<std::string> types;
  for (const auto &file : files) types.push_back(checkImage(file));

  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await markEditedOrThrow(tx, artifactId);
  std::vector<std::string> keys;
  std::vector<MediaAsset> created;
  try {
    for (std::size_t i = 0; i < files.size(); ++i) {
      keys.push_back(imageStorage_.store(files[i].fileContent()));
      created.push_back(co_await MediaAssetRepository::insertImage(
          tx, artifactId, keys.back(), types[i]));
    }
  } catch (...) {
    // Lỗi giữa chừng (ghi file hoặc CSDL): hủy giao dịch, xóa các file đã ghi.
    for (const auto &key : keys) imageStorage_.erase(key);
    tx->rollback();
    throw;
  }
  co_await commit(std::move(tx));
  co_return created;
}

drogon::Task<std::vector<MediaAsset>> MediaService::uploadImages(
    long artifactId, std::vector<drogon::HttpFile> files) {
  co_return co_await defaultInstance().uploadImagesCoro(artifactId,
                                                        std::move(files));
}

drogon::Task<MediaAsset> MediaService::addVideoCoro(long artifactId,
                                                    VideoRequest request) const {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await markEditedOrThrow(tx, artifactId);
  MediaAsset video = co_await MediaAssetRepository::insertVideo(
      tx, artifactId, request.youtubeId, request.title);
  co_await commit(std::move(tx));
  co_return video;
}

drogon::Task<MediaAsset> MediaService::addVideo(long artifactId,
                                                VideoRequest request) {
  co_return co_await defaultInstance().addVideoCoro(artifactId,
                                                    std::move(request));
}

drogon::Task<MediaAsset> MediaService::setNarrationCoro(
    long artifactId, drogon::HttpFile file) const {
  const std::string problem = audioProblem(file.fileContent());
  if (!problem.empty()) {
    throw ArtifactError("INVALID_FILE",
                        "Thuyết minh \"" + file.getFileName() + "\": " + problem);
  }
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await markEditedOrThrow(tx, artifactId);
  std::string oldKey;
  for (const auto &media :
       co_await MediaAssetRepository::findByArtifact(tx, artifactId, true)) {
    if (media.isAudio()) oldKey = media.fileKey;
  }
  const std::string key = imageStorage_.store(file.fileContent());
  MediaAsset narration;
  try {
    narration = co_await MediaAssetRepository::replaceAudio(tx, artifactId, key,
                                                            "audio/mpeg");
  } catch (...) {
    imageStorage_.erase(key);
    tx->rollback();
    throw;
  }
  co_await commit(std::move(tx));
  if (!oldKey.empty()) imageStorage_.erase(oldKey);
  co_return narration;
}

drogon::Task<MediaAsset> MediaService::setNarration(long artifactId,
                                                    drogon::HttpFile file) {
  co_return co_await defaultInstance().setNarrationCoro(artifactId,
                                                        std::move(file));
}

drogon::Task<std::vector<MediaAsset>> MediaService::reorderCoro(
    long artifactId, MediaOrderRequest request) const {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await markEditedOrThrow(tx, artifactId);
  const std::vector<MediaAsset> current =
      co_await MediaAssetRepository::findByArtifact(tx, artifactId, true);
  std::set<long> currentIds;
  bool coverIsImage = !request.coverId;
  for (const auto &media : current) {
    currentIds.insert(media.id);
    if (request.coverId && media.id == *request.coverId) {
      coverIsImage = media.isImage();
    }
  }
  if (currentIds != std::set<long>(request.ids.begin(), request.ids.end())) {
    tx->rollback();
    throw ArtifactError("INVALID_INPUT",
                        "Danh sách phải gồm đúng mọi ảnh và video của hiện vật");
  }
  if (!coverIsImage) {
    tx->rollback();
    throw ArtifactError("INVALID_INPUT",
                        "Ảnh đại diện phải là một ảnh của hiện vật");
  }
  co_await MediaAssetRepository::reorder(tx, artifactId, request.ids,
                                         request.coverId);
  std::vector<MediaAsset> ordered =
      co_await MediaAssetRepository::findByArtifact(tx, artifactId, true);
  co_await commit(std::move(tx));
  co_return ordered;
}

drogon::Task<std::vector<MediaAsset>> MediaService::reorder(
    long artifactId, MediaOrderRequest request) {
  co_return co_await defaultInstance().reorderCoro(artifactId,
                                                   std::move(request));
}

drogon::Task<MediaAsset> MediaService::updateCoro(
    long id, MediaUpdateRequest request) const {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const MediaAsset media = co_await findOrThrow(tx, id);
  co_await markEditedOrThrow(tx, media.artifactId);
  MediaAsset updated = co_await MediaAssetRepository::update(tx, id, request);
  co_await commit(std::move(tx));
  co_return updated;
}

drogon::Task<MediaAsset> MediaService::update(long id,
                                              MediaUpdateRequest request) {
  co_return co_await defaultInstance().updateCoro(id, std::move(request));
}

drogon::Task<> MediaService::removeCoro(long id) const {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const MediaAsset media = co_await findOrThrow(tx, id);
  co_await markEditedOrThrow(tx, media.artifactId);
  co_await MediaAssetRepository::remove(tx, media);
  // Chỉ xóa file sau khi commit xong, để không mất ảnh của dòng còn trong CSDL.
  co_await commit(std::move(tx));
  if (!media.fileKey.empty()) imageStorage_.erase(media.fileKey);
}

drogon::Task<> MediaService::remove(long id) {
  co_await defaultInstance().removeCoro(id);
}

drogon::Task<MediaAsset> MediaService::fileForViewerCoro(long id,
                                                          Role viewer) const {
  const MediaAsset media = co_await findOrThrow(drogon::app().getDbClient(), id);
  if (!media.hasFile()) throw ArtifactError("NOT_FOUND", "Video không có file");
  if (!media.isPublic() && !seesInternal(viewer)) {
    throw ArtifactError("FORBIDDEN", "Bạn không có quyền xem tài nguyên nội bộ");
  }
  co_return media;
}

drogon::Task<MediaAsset> MediaService::fileForViewer(long id, Role viewer) {
  co_return co_await defaultInstance().fileForViewerCoro(id, viewer);
}

}  // namespace dcsv
