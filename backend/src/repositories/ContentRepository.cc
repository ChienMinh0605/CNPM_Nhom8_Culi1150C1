#include "repositories/ContentRepository.h"

#include <stdexcept>

#include "repositories/VnTime.h"

namespace dcsv {

namespace {

// Bảng của từng loại nội dung (FR27).
std::string tableOf(const std::string &type) {
  if (type == "artifact") return "artifacts";
  if (type == "exhibition") return "exhibitions";
  throw std::invalid_argument("Loại nội dung không hỗ trợ: " + type);
}

// Điều kiện thêm để gửi duyệt: triển lãm cần ảnh bìa và ít nhất một hiện vật.
std::string completeCondition(const std::string &type) {
  if (type != "exhibition") return "";
  return " AND cover_file IS NOT NULL AND EXISTS (SELECT 1 FROM exhibition_items i "
         "WHERE i.exhibition_id = exhibitions.id)";
}

// Mọi nội dung của hai loại trong cùng một dạng dòng, đặt tên c.
std::string itemSelect() {
  return "SELECT c.type, c.id, c.title, c.code, c.status, c.summary, "
         "c.reject_reason, e.full_name AS editor_name, " +
         vnTime("c.submitted_at") + " AS submitted_at, " +
         vnTime("c.updated_at") +
         " AS updated_at FROM (SELECT 'artifact' AS type, id, name AS title, "
         "code, status, summary, reject_reason, editor_id, submitted_at, "
         "updated_at FROM artifacts UNION ALL SELECT 'exhibition', id, title, "
         "'', status, summary, reject_reason, editor_id, submitted_at, "
         "updated_at FROM exhibitions) c "
         "LEFT JOIN accounts e ON e.id = c.editor_id ";
}

std::optional<std::string> nullableText(const drogon::orm::Field &field) {
  if (field.isNull()) return std::nullopt;
  return field.as<std::string>();
}

std::vector<ContentItem> itemsFrom(const drogon::orm::Result &rows) {
  std::vector<ContentItem> items;
  for (const auto &row : rows) {
    ContentItem item;
    item.type = row["type"].as<std::string>();
    item.id = row["id"].as<long>();
    item.title = row["title"].as<std::string>();
    item.code = row["code"].as<std::string>();
    item.status = row["status"].as<std::string>();
    item.summary = row["summary"].as<std::string>();
    item.rejectReason = nullableText(row["reject_reason"]);
    item.editorName = nullableText(row["editor_name"]);
    item.submittedAt = nullableText(row["submitted_at"]);
    item.updatedAt = row["updated_at"].as<std::string>();
    items.push_back(std::move(item));
  }
  return items;
}

}  // namespace

drogon::Task<std::vector<ContentItem>> ContentRepository::findByEditor(
    drogon::orm::DbClientPtr db, long editorId, std::string status) {
  const auto rows = co_await db->execSqlCoro(
      itemSelect() +
          "WHERE c.editor_id = $1 AND ($2::text = '' OR c.status = $2::text) "
          "ORDER BY c.updated_at DESC, c.type, c.id DESC",
      editorId, status);
  co_return itemsFrom(rows);
}

drogon::Task<std::vector<ContentItem>> ContentRepository::findPending(
    drogon::orm::DbClientPtr db) {
  const auto rows = co_await db->execSqlCoro(
      itemSelect() +
      "WHERE c.status = 'PENDING' ORDER BY c.submitted_at ASC, c.type, c.id ASC");
  co_return itemsFrom(rows);
}

drogon::Task<std::optional<ContentItem>> ContentRepository::findItem(
    drogon::orm::DbClientPtr db, std::string type, long id) {
  const auto rows = co_await db->execSqlCoro(
      itemSelect() + "WHERE c.type = $1 AND c.id = $2", type, id);
  auto items = itemsFrom(rows);
  if (items.empty()) co_return std::nullopt;
  co_return items.front();
}

drogon::Task<std::optional<ContentState>> ContentRepository::findState(
    drogon::orm::DbClientPtr db, std::string type, long id) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT status, editor_id, summary <> '' AS has_summary, "
      "public_description <> '' AS has_description, " +
          std::string(type == "exhibition"
                          ? "cover_file IS NOT NULL AS has_cover, EXISTS (SELECT 1 "
                            "FROM exhibition_items i WHERE i.exhibition_id = $1) "
                            "AS has_items"
                          : "TRUE AS has_cover, TRUE AS has_items") +
          " FROM " + tableOf(type) + " WHERE id = $1",
      id);
  if (rows.empty()) co_return std::nullopt;
  ContentState state;
  state.status = rows[0]["status"].as<std::string>();
  if (!rows[0]["editor_id"].isNull()) state.editorId = rows[0]["editor_id"].as<long>();
  state.hasSummary = rows[0]["has_summary"].as<bool>();
  state.hasPublicDescription = rows[0]["has_description"].as<bool>();
  state.hasCover = rows[0]["has_cover"].as<bool>();
  state.hasItems = rows[0]["has_items"].as<bool>();
  co_return state;
}

drogon::Task<bool> ContentRepository::submit(drogon::orm::DbClientPtr db,
                                             std::string type, long id,
                                             long editorId) {
  const auto result = co_await db->execSqlCoro(
      "UPDATE " + tableOf(type) +
          " SET status = 'PENDING', reject_reason = NULL, submitted_at = now(), "
          "updated_at = now() WHERE id = $1 AND status = 'DRAFT' "
          "AND editor_id = $2 AND summary <> '' AND public_description <> ''" +
          completeCondition(type),
      id, editorId);
  co_return result.affectedRows() > 0;
}

drogon::Task<bool> ContentRepository::approve(drogon::orm::DbClientPtr db,
                                              std::string type, long id) {
  const auto result = co_await db->execSqlCoro(
      "UPDATE " + tableOf(type) +
          " SET status = 'PUBLISHED', published_at = now(), updated_at = now() "
          "WHERE id = $1 AND status = 'PENDING'",
      id);
  co_return result.affectedRows() > 0;
}

drogon::Task<bool> ContentRepository::reject(drogon::orm::DbClientPtr db,
                                             std::string type, long id,
                                             std::string reason) {
  const auto result = co_await db->execSqlCoro(
      "UPDATE " + tableOf(type) +
          " SET status = 'DRAFT', reject_reason = $2, updated_at = now() "
          "WHERE id = $1 AND status = 'PENDING'",
      id, reason);
  co_return result.affectedRows() > 0;
}

drogon::Task<bool> ContentRepository::unpublish(drogon::orm::DbClientPtr db,
                                                std::string type, long id) {
  const auto result = co_await db->execSqlCoro(
      "UPDATE " + tableOf(type) +
          " SET status = 'UNPUBLISHED', updated_at = now() "
          "WHERE id = $1 AND status = 'PUBLISHED'",
      id);
  co_return result.affectedRows() > 0;
}

}  // namespace dcsv
