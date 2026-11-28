#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <vector>

#include "models/Content.h"

namespace dcsv {

// Quy trình duyệt nội dung (FR19–FR24) trên các cột status, editor_id,
// reject_reason, submitted_at, published_at của bảng artifacts và exhibitions.
// type đã qua isContentType.
// Mỗi lần chuyển là một câu UPDATE có điều kiện trạng thái nguồn, trả false
// nếu không có dòng nào đổi (không có, hoặc sai trạng thái).
class ContentRepository {
 public:
  // Nội dung do editorId viết, sửa gần nhất trước; status "" là không lọc.
  static drogon::Task<std::vector<ContentItem>> findByEditor(
      drogon::orm::DbClientPtr db, long editorId, std::string status);

  // Mọi nội dung Chờ duyệt, gửi sớm nhất trước.
  static drogon::Task<std::vector<ContentItem>> findPending(
      drogon::orm::DbClientPtr db);

  static drogon::Task<std::optional<ContentItem>> findItem(
      drogon::orm::DbClientPtr db, std::string type, long id);

  static drogon::Task<std::optional<ContentState>> findState(
      drogon::orm::DbClientPtr db, std::string type, long id);

  // Nháp → Chờ duyệt, chỉ khi editorId là người viết và đã có tóm tắt, bài
  // (triển lãm: thêm ảnh bìa và ít nhất một hiện vật).
  static drogon::Task<bool> submit(drogon::orm::DbClientPtr db,
                                   std::string type, long id, long editorId);
  // Chờ duyệt → Đã xuất bản.
  static drogon::Task<bool> approve(drogon::orm::DbClientPtr db,
                                    std::string type, long id);
  // Chờ duyệt → Nháp, lưu lý do.
  static drogon::Task<bool> reject(drogon::orm::DbClientPtr db,
                                   std::string type, long id,
                                   std::string reason);
  // Đã xuất bản → Đã gỡ.
  static drogon::Task<bool> unpublish(drogon::orm::DbClientPtr db,
                                      std::string type, long id);
};

}  // namespace dcsv
