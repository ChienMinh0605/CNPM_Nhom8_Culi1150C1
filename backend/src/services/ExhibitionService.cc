#include "services/ExhibitionService.h"

#include <drogon/drogon.h>

#include "integrations/MediaStorage.h"
#include "repositories/ContentRepository.h"
#include "repositories/ExhibitionRepository.h"
#include "services/ArtifactService.h"
#include "services/ContentService.h"
#include "services/MediaService.h"
#include "utils/DbCommit.h"

namespace dcsv {

namespace {

const char *NOT_FOUND = "Không tìm thấy triển lãm";

ArtifactError notFound() { return ArtifactError("NOT_FOUND", NOT_FOUND); }

// Lỗi quyền hoặc trạng thái khi BTV sửa (404, 403, 409).
drogon::Task<> ensureEditable(drogon::orm::DbClientPtr db, long id,
                              long editorId) {
  const auto state = co_await ContentRepository::findState(db, "exhibition", id);
  ContentService::ensureEditable(state, editorId, NOT_FOUND);
}

// FR26: chỉ chọn được hiện vật Đã xuất bản.
drogon::Task<> ensurePublishedArtifacts(drogon::orm::DbClientPtr db,
                                        const ExhibitionRequest &request) {
  if (request.items.empty()) co_return;
  std::vector<long> ids;
  for (const auto &item : request.items) ids.push_back(item.artifactId);
  const long found = co_await ExhibitionRepository::countPublishedArtifacts(db, ids);
  if (found != static_cast<long>(ids.size())) {
    throw ArtifactError("INVALID_INPUT",
                        "Chỉ chọn được hiện vật đang ở trạng thái Đã xuất bản");
  }
}

drogon::Task<Exhibition> loadDetail(drogon::orm::DbClientPtr db, long id,
                                    bool internalCovers) {
  auto exhibition =
      co_await ExhibitionRepository::findById(db, id, false, internalCovers);
  if (!exhibition) throw notFound();
  co_return *exhibition;
}

// BTV chỉ xem được triển lãm của mình (ma trận phân quyền, "Của mình").
void ensureCanView(long editorId, const Account &viewer) {
  if (viewer.role == Role::Editor && editorId != viewer.id) {
    throw ArtifactError("NOT_OWNER", "Triển lãm này do Biên tập viên khác phụ trách");
  }
}

}  // namespace

drogon::Task<std::vector<Exhibition>> ExhibitionService::list(Account viewer,
                                                              ContentQuery query) {
  co_return co_await ExhibitionRepository::findForStaff(
      drogon::app().getDbClient(), viewer.role == Role::Editor ? viewer.id : 0,
      query.status);
}

drogon::Task<Exhibition> ExhibitionService::detail(long id, Account viewer) {
  Exhibition exhibition = co_await loadDetail(drogon::app().getDbClient(), id,
                                              seesInternal(viewer.role));
  ensureCanView(exhibition.editorId, viewer);
  co_return exhibition;
}

drogon::Task<Exhibition> ExhibitionService::create(ExhibitionRequest request,
                                                   long editorId) {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await ensurePublishedArtifacts(tx, request);
  const long id = co_await ExhibitionRepository::insert(tx, request, editorId);
  co_await ExhibitionRepository::replaceItems(tx, id, request.items);
  Exhibition created = co_await loadDetail(tx, id, false);
  co_await commit(std::move(tx));
  co_return created;
}

drogon::Task<Exhibition> ExhibitionService::update(long id,
                                                   ExhibitionRequest request,
                                                   long editorId) {
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  co_await ensureEditable(tx, id, editorId);
  co_await ensurePublishedArtifacts(tx, request);
  const bool updated =
      co_await ExhibitionRepository::update(tx, id, request, editorId);
  if (!updated) {
    // Trạng thái vừa đổi giữa lúc kiểm và lúc sửa.
    tx->rollback();
    throw ArtifactError("INVALID_STATE", "Nội dung vừa thay đổi, hãy thử lại");
  }
  co_await ExhibitionRepository::replaceItems(tx, id, request.items);
  Exhibition saved = co_await loadDetail(tx, id, false);
  co_await commit(std::move(tx));
  co_return saved;
}

drogon::Task<> ExhibitionService::remove(long id, long editorId) {
  const auto db = drogon::app().getDbClient();
  const auto key = co_await ExhibitionRepository::removeDraft(db, id, editorId);
  if (key) {
    if (!key->empty()) MediaStorage::remove(*key);
    co_return;
  }
  const auto state = co_await ContentRepository::findState(db, "exhibition", id);
  ContentService::ensureEditable(state, editorId, NOT_FOUND);
  throw ArtifactError("NOT_DRAFT", "Chỉ xóa được triển lãm ở trạng thái Nháp");
}

drogon::Task<Exhibition> ExhibitionService::setCover(long id,
                                                     drogon::HttpFile file,
                                                     long editorId) {
  const auto db = drogon::app().getDbClient();
  // Báo lỗi quyền, trạng thái trước lỗi ảnh.
  co_await ensureEditable(db, id, editorId);
  const std::string contentType = MediaService::checkImage(file);
  const std::string key = MediaStorage::save(file.fileContent());
  std::optional<std::string> oldKey;
  try {
    oldKey = co_await ExhibitionRepository::setCover(db, id, key, contentType,
                                                     editorId);
  } catch (...) {
    MediaStorage::remove(key);
    throw;
  }
  if (!oldKey) {
    MediaStorage::remove(key);
    throw ArtifactError("INVALID_STATE", "Nội dung vừa thay đổi, hãy thử lại");
  }
  if (!oldKey->empty()) MediaStorage::remove(*oldKey);
  co_return co_await loadDetail(db, id, false);
}

drogon::Task<std::pair<std::string, std::string>> ExhibitionService::cover(
    long id, Account viewer) {
  const auto cover = co_await ExhibitionRepository::findCover(
      drogon::app().getDbClient(), id, false);
  if (!cover) throw ArtifactError("NOT_FOUND", "Triển lãm chưa có ảnh bìa");
  ensureCanView(cover->editorId, viewer);
  co_return std::make_pair(cover->fileKey, cover->contentType);
}

}  // namespace dcsv
