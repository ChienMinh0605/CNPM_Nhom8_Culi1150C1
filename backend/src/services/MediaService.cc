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

drogon::Task<> markEditedOrThrow(drogon::orm::DbClientPtr db, long artifactId) {
  const bool found = co_await ArtifactRepository::markEdited(db, artifactId);
  if (!found) throw ArtifactError("NOT_FOUND", ARTIFACT_NOT_FOUND);
}

drogon::Task<MediaAsset> findOrThrow(drogon::orm::DbClientPtr db, long id) {
  std::optional<MediaAsset> media = co_await MediaAssetRepository::findById(db, id);
  if (!media) throw ArtifactError("NOT_FOUND", "Không tìm thấy ảnh hoặc video");
  co_return *media;
}

}  // namespace

std::string MediaService::checkImage(const drogon::HttpFile &file) {
  const std::string problem = imageProblem(file.fileContent());
  if (!problem.empty()) {
    throw ArtifactError("INVALID_FILE",
                        "Ảnh \"" + file.getFileName() + "\": " + problem);
  }
  return *detectImageType(file.fileContent());
}

drogon::Task<std::vector<MediaAsset>> MediaService::uploadImages(
    long artifactId, std::vector<drogon::HttpFile> files) {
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
      keys.push_back(MediaStorage::save(files[i].fileContent()));
      created.push_back(co_await MediaAssetRepository::insertImage(
          tx, artifactId, keys.back(), types[i]));
    }
  } catch (...) {
    // Lỗi giữa chừng (ghi file hoặc CSDL): hủy giao dịch, xóa các file đã ghi.
    for (const auto &key : keys) MediaStorage::remove(key);
    tx->rollback();
    throw;
  }
  co_await commit(std::move(tx));
  co_return created;
}

drogon::Task<MediaAsset> MediaService::addVideo(long artifactId,
                                                VideoRequest request) {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await markEditedOrThrow(tx, artifactId);
  MediaAsset video = co_await MediaAssetRepository::insertVideo(
      tx, artifactId, request.youtubeId, request.title);
  co_await commit(std::move(tx));
  co_return video;
}

drogon::Task<std::vector<MediaAsset>> MediaService::reorder(
    long artifactId, MediaOrderRequest request) {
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

drogon::Task<MediaAsset> MediaService::update(long id,
                                              MediaUpdateRequest request) {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const MediaAsset media = co_await findOrThrow(tx, id);
  co_await markEditedOrThrow(tx, media.artifactId);
  MediaAsset updated = co_await MediaAssetRepository::update(tx, id, request);
  co_await commit(std::move(tx));
  co_return updated;
}

drogon::Task<> MediaService::remove(long id) {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const MediaAsset media = co_await findOrThrow(tx, id);
  co_await markEditedOrThrow(tx, media.artifactId);
  co_await MediaAssetRepository::remove(tx, media);
  // Chỉ xóa file sau khi commit xong, để không mất ảnh của dòng còn trong CSDL.
  co_await commit(std::move(tx));
  if (!media.fileKey.empty()) MediaStorage::remove(media.fileKey);
}

drogon::Task<MediaAsset> MediaService::imageForViewer(long id, Role viewer) {
  const MediaAsset media = co_await findOrThrow(drogon::app().getDbClient(), id);
  if (!media.isImage()) throw ArtifactError("NOT_FOUND", "Video không có file ảnh");
  if (!media.isPublic() && !seesInternal(viewer)) {
    throw ArtifactError("FORBIDDEN", "Bạn không có quyền xem ảnh nội bộ");
  }
  co_return media;
}

}  // namespace dcsv
