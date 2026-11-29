#pragma once

#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <vector>

#include "models/Artifact.h"
#include "models/Content.h"

namespace dcsv {

// US08–US10 – Biên tập và duyệt nội dung (FR17–FR24). Lỗi ném ArtifactError
// với mã NOT_FOUND, NOT_OWNER, CONTENT_LOCKED, INVALID_STATE, INCOMPLETE,
// INVALID_INPUT. type không thuộc isContentType: NOT_FOUND.
class ContentService {
 public:
  // BTV editorId sửa được nội dung có trạng thái state không: không có
  // (NOT_FOUND với notFoundMessage), BTV khác viết (NOT_OWNER), Chờ duyệt
  // (CONTENT_LOCKED, FR19). Dùng chung cho bài hiện vật và triển lãm.
  static void ensureEditable(const std::optional<ContentState> &state,
                             long editorId, const char *notFoundMessage);

  // FR17, FR19, FR20 – BTV lưu tóm tắt và bài giới thiệu; trả chi tiết hiện
  // vật dạng BTV.
  static drogon::Task<Artifact> saveArtifactDescription(
      long id, PublicDescriptionRequest request, long editorId);

  // FR21 – Nội dung của tôi.
  static drogon::Task<std::vector<ContentItem>> mine(long editorId,
                                                     ContentQuery query);

  // FR22 – Danh sách chờ duyệt.
  static drogon::Task<std::vector<ContentItem>> pending();

  // FR19 – Gửi duyệt.
  static drogon::Task<ContentItem> submit(std::string type, long id,
                                          long editorId);
  // FR23 – Duyệt.
  static drogon::Task<ContentItem> approve(std::string type, long id);
  // FR23 – Từ chối kèm lý do.
  static drogon::Task<ContentItem> reject(std::string type, long id,
                                          RejectRequest request);
  // FR24 – Gỡ xuất bản.
  static drogon::Task<ContentItem> unpublish(std::string type, long id);
};

}  // namespace dcsv
