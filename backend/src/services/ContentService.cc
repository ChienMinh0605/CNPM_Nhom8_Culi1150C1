#include "services/ContentService.h"

#include <drogon/drogon.h>

#include "repositories/ArtifactRepository.h"
#include "repositories/ContentRepository.h"
#include "services/ArtifactService.h"

namespace dcsv {

namespace {

ArtifactError notFound() {
  return ArtifactError("NOT_FOUND", "Không tìm thấy nội dung");
}

ArtifactError invalidState(const char *message) {
  return ArtifactError("INVALID_STATE", message);
}

const char *NOT_PENDING = "Nội dung không ở trạng thái Chờ duyệt";
const char *ARTIFACT_NOT_FOUND = "Không tìm thấy hồ sơ hiện vật";

ArtifactError notOwner() {
  return ArtifactError("NOT_OWNER",
                       "Nội dung này do Biên tập viên khác phụ trách");
}

bool ownedByOther(const ContentState &state, long editorId) {
  return state.editorId && *state.editorId != editorId;
}

// Chuyển trạng thái của QL không thực hiện được: không có (404) hay sai
// trạng thái (409).
drogon::Task<> throwTransitionError(drogon::orm::DbClientPtr db,
                                    std::string type, long id,
                                    const char *message) {
  const auto state = co_await ContentRepository::findState(db, type, id);
  if (!state) throw notFound();
  throw invalidState(message);
}

drogon::Task<ContentItem> loadItem(drogon::orm::DbClientPtr db,
                                   std::string type, long id) {
  auto item = co_await ContentRepository::findItem(db, type, id);
  if (!item) throw notFound();
  co_return *item;
}

}  // namespace

void ContentService::ensureEditable(const std::optional<ContentState> &state,
                                    long editorId, const char *notFoundMessage) {
  if (!state) throw ArtifactError("NOT_FOUND", notFoundMessage);
  if (ownedByOther(*state, editorId)) throw notOwner();
  if (state->status == "PENDING") {
    throw ArtifactError("CONTENT_LOCKED", "Nội dung đang chờ duyệt, chưa sửa được");
  }
}

drogon::Task<Artifact> ContentService::saveArtifactDescription(
    long id, PublicDescriptionRequest request, long editorId) {
  const auto db = drogon::app().getDbClient();
  // Báo lỗi quyền, trạng thái trước lỗi ảnh. Câu UPDATE tự kiểm lại các điều
  // kiện này nên hai người lưu cùng lúc không làm sai.
  const auto state = co_await ContentRepository::findState(db, "artifact", id);
  ensureEditable(state, editorId, ARTIFACT_NOT_FOUND);
  if (!request.mediaIds.empty()) {
    const bool allowed =
        co_await ArtifactRepository::allPublicImages(db, id, request.mediaIds);
    if (!allowed) {
      throw ArtifactError("INVALID_INPUT",
                          "Chỉ chèn được ảnh Công khai của hiện vật này");
    }
  }
  const bool saved = co_await ArtifactRepository::savePublicDescription(
      db, id, editorId, request.summary, request.publicDescription);
  if (!saved) {
    const auto now = co_await ContentRepository::findState(db, "artifact", id);
    ensureEditable(now, editorId, ARTIFACT_NOT_FOUND);
    throw ArtifactError("INVALID_STATE", "Nội dung vừa thay đổi, hãy thử lại");
  }
  co_return co_await ArtifactService::detail(id, Role::Editor);
}

drogon::Task<std::vector<ContentItem>> ContentService::mine(long editorId,
                                                            ContentQuery query) {
  co_return co_await ContentRepository::findByEditor(
      drogon::app().getDbClient(), editorId, query.status);
}

drogon::Task<std::vector<ContentItem>> ContentService::pending() {
  co_return co_await ContentRepository::findPending(drogon::app().getDbClient());
}

drogon::Task<ContentItem> ContentService::submit(std::string type, long id,
                                                 long editorId) {
  if (!isContentType(type)) throw notFound();
  const auto db = drogon::app().getDbClient();
  const bool changed = co_await ContentRepository::submit(db, type, id, editorId);
  if (changed) co_return co_await loadItem(db, type, id);
  const auto state = co_await ContentRepository::findState(db, type, id);
  if (!state) throw notFound();
  if (ownedByOther(*state, editorId)) throw notOwner();
  if (state->status != "DRAFT") {
    throw invalidState("Chỉ gửi duyệt được nội dung ở trạng thái Nháp");
  }
  // FR19: nêu thiếu gì. Chưa ai viết (editor_id NULL) thì cả hai đều trống.
  std::vector<std::string> parts;
  if (!state->hasSummary || !state->editorId) parts.push_back("tóm tắt");
  if (!state->hasPublicDescription || !state->editorId) parts.push_back("bài giới thiệu");
  if (!state->hasCover) parts.push_back("ảnh bìa");
  if (!state->hasItems) parts.push_back("ít nhất một hiện vật");
  if (parts.empty()) throw invalidState("Nội dung vừa thay đổi, hãy thử lại");
  std::string missing;
  for (std::size_t i = 0; i < parts.size(); ++i) {
    if (i > 0) missing += i + 1 == parts.size() ? " và " : ", ";
    missing += parts[i];
  }
  throw ArtifactError("INCOMPLETE", "Cần có " + missing + " trước khi gửi duyệt");
}

drogon::Task<ContentItem> ContentService::approve(std::string type, long id) {
  if (!isContentType(type)) throw notFound();
  const auto db = drogon::app().getDbClient();
  const bool changed = co_await ContentRepository::approve(db, type, id);
  if (!changed) co_await throwTransitionError(db, type, id, NOT_PENDING);
  co_return co_await loadItem(db, type, id);
}

drogon::Task<ContentItem> ContentService::reject(std::string type, long id,
                                                 RejectRequest request) {
  if (!isContentType(type)) throw notFound();
  const auto db = drogon::app().getDbClient();
  const bool changed = co_await ContentRepository::reject(db, type, id, request.reason);
  if (!changed) co_await throwTransitionError(db, type, id, NOT_PENDING);
  co_return co_await loadItem(db, type, id);
}

drogon::Task<ContentItem> ContentService::unpublish(std::string type, long id) {
  if (!isContentType(type)) throw notFound();
  const auto db = drogon::app().getDbClient();
  const bool changed = co_await ContentRepository::unpublish(db, type, id);
  if (!changed) {
    co_await throwTransitionError(db, type, id,
                                  "Chỉ gỡ được nội dung Đã xuất bản");
  }
  co_return co_await loadItem(db, type, id);
}

}  // namespace dcsv
