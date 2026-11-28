#include "repositories/ExhibitionRepository.h"

#include "repositories/VnTime.h"

namespace dcsv {

namespace {

// Hôm nay theo giờ Việt Nam: triển lãm đổi giai đoạn lúc nửa đêm ở Việt Nam.
const char *TODAY = "(now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date";

std::string phaseExpression() {
  return std::string("CASE WHEN x.start_date > ") + TODAY +
         " THEN 'UPCOMING' WHEN x.end_date < " + TODAY +
         " THEN 'PAST' ELSE 'CURRENT' END";
}

const char *PUBLISHED_ONLY = " AND a.status = 'PUBLISHED'";

std::string columns(bool publicView) {
  return "x.id, x.title, x.summary, to_char(x.start_date, 'YYYY-MM-DD') "
         "AS start_date, to_char(x.end_date, 'YYYY-MM-DD') AS end_date, " +
         phaseExpression() +
         " AS phase, x.status, x.cover_file IS NOT NULL AS has_cover, "
         "(SELECT count(*) FROM exhibition_items i JOIN artifacts a "
         "ON a.id = i.artifact_id WHERE i.exhibition_id = x.id" +
         (publicView ? PUBLISHED_ONLY : "") +
         ") AS artifact_count, (SELECT m.id FROM exhibition_items i "
         "JOIN artifacts a ON a.id = i.artifact_id JOIN media_assets m "
         "ON m.artifact_id = a.id AND m.is_cover AND m.visibility = 'PUBLIC' "
         "WHERE i.exhibition_id = x.id AND a.status = 'PUBLISHED' "
         "ORDER BY i.sort_order LIMIT 1) AS artifact_cover_id, x.editor_id, e.full_name AS editor_name, " +
         vnTime("x.updated_at") + " AS updated_at";
}

const char *FROM =
    " FROM exhibitions x JOIN accounts e ON e.id = x.editor_id ";

std::optional<std::string> nullableText(const drogon::orm::Field &field) {
  if (field.isNull()) return std::nullopt;
  return field.as<std::string>();
}

Exhibition summaryFrom(const drogon::orm::Row &row) {
  Exhibition exhibition;
  exhibition.id = row["id"].as<long>();
  exhibition.title = row["title"].as<std::string>();
  exhibition.summary = row["summary"].as<std::string>();
  exhibition.startDate = row["start_date"].as<std::string>();
  exhibition.endDate = row["end_date"].as<std::string>();
  exhibition.phase = row["phase"].as<std::string>();
  exhibition.status = row["status"].as<std::string>();
  exhibition.hasCover = row["has_cover"].as<bool>();
  exhibition.artifactCount = row["artifact_count"].as<long>();
  if (!row["artifact_cover_id"].isNull()) {
    exhibition.artifactCoverMediaId = row["artifact_cover_id"].as<long>();
  }
  exhibition.editorId = row["editor_id"].as<long>();
  exhibition.editorName = row["editor_name"].as<std::string>();
  exhibition.updatedAt = row["updated_at"].as<std::string>();
  return exhibition;
}

std::vector<Exhibition> summariesFrom(const drogon::orm::Result &rows) {
  std::vector<Exhibition> items;
  for (const auto &row : rows) items.push_back(summaryFrom(row));
  return items;
}

// Điều kiện sửa được của BTV $editorParam (FR19, FR20).
std::string editable(const std::string &editorParam) {
  return " AND status <> 'PENDING' AND editor_id = " + editorParam;
}

const char *EDITED =
    "status = CASE WHEN status IN ('PUBLISHED', 'UNPUBLISHED') THEN 'DRAFT' "
    "ELSE status END, updated_at = now()";

// Drogon không truyền được mảng, nên gửi dạng chữ {1,2,3} rồi ép kiểu.
std::string arrayLiteral(const std::vector<long> &ids) {
  std::string array = "{";
  for (const long id : ids) {
    if (array.size() > 1) array += ",";
    array += std::to_string(id);
  }
  return array + "}";
}

}  // namespace

drogon::Task<std::vector<Exhibition>> ExhibitionRepository::findForStaff(
    drogon::orm::DbClientPtr db, long editorId, std::string status) {
  co_return summariesFrom(co_await db->execSqlCoro(
      "SELECT " + columns(false) + FROM +
          "WHERE ($1::bigint = 0 OR x.editor_id = $1::bigint) "
          "AND ($2::text = '' OR x.status = $2::text) "
          "ORDER BY x.updated_at DESC, x.id DESC",
      editorId, status));
}

drogon::Task<std::vector<Exhibition>> ExhibitionRepository::findPublished(
    drogon::orm::DbClientPtr db, std::string phase) {
  co_return summariesFrom(co_await db->execSqlCoro(
      "SELECT * FROM (SELECT " + columns(true) + FROM +
          "WHERE x.status = 'PUBLISHED') p "
          "WHERE $1::text = '' OR p.phase = $1::text "
          "ORDER BY p.start_date, p.id",
      phase));
}

drogon::Task<std::optional<Exhibition>> ExhibitionRepository::findById(
    drogon::orm::DbClientPtr db, long id, bool publicView, bool internalCovers) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT " + columns(publicView) +
          ", x.public_description, x.reject_reason, " +
          vnTime("x.submitted_at") + " AS submitted_at, " +
          vnTime("x.published_at") + " AS published_at, " +
          vnTime("x.created_at") + " AS created_at" + FROM +
          "WHERE x.id = $1" + (publicView ? " AND x.status = 'PUBLISHED'" : ""),
      id);
  if (rows.empty()) co_return std::nullopt;
  const auto &row = rows[0];
  Exhibition exhibition = summaryFrom(row);
  exhibition.description = row["public_description"].as<std::string>();
  exhibition.rejectReason = nullableText(row["reject_reason"]);
  exhibition.submittedAt = nullableText(row["submitted_at"]);
  exhibition.publishedAt = nullableText(row["published_at"]);
  exhibition.createdAt = row["created_at"].as<std::string>();

  const auto items = co_await db->execSqlCoro(
      std::string(
          "SELECT i.artifact_id, i.caption, a.code, a.name, z.name AS zone_name, "
          "a.dating, a.status, (SELECT m.id FROM media_assets m "
          "WHERE m.artifact_id = a.id AND m.is_cover "
          "AND ($2::boolean OR m.visibility = 'PUBLIC')) AS cover_id "
          "FROM exhibition_items i JOIN artifacts a ON a.id = i.artifact_id "
          "JOIN zones z ON z.id = a.zone_id WHERE i.exhibition_id = $1") +
          (publicView ? PUBLISHED_ONLY : "") + " ORDER BY i.sort_order",
      id, internalCovers && !publicView);
  for (const auto &item : items) {
    ExhibitionItem parsed;
    parsed.artifactId = item["artifact_id"].as<long>();
    parsed.caption = item["caption"].as<std::string>();
    parsed.code = item["code"].as<std::string>();
    parsed.name = item["name"].as<std::string>();
    parsed.zoneName = item["zone_name"].as<std::string>();
    parsed.dating = item["dating"].as<std::string>();
    parsed.status = item["status"].as<std::string>();
    if (!item["cover_id"].isNull()) parsed.coverMediaId = item["cover_id"].as<long>();
    exhibition.items.push_back(std::move(parsed));
  }
  co_return exhibition;
}

drogon::Task<long> ExhibitionRepository::countPublishedArtifacts(
    drogon::orm::DbClientPtr db, std::vector<long> ids) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT count(*) AS found FROM artifacts "
      "WHERE id = ANY($1::bigint[]) AND status = 'PUBLISHED'",
      arrayLiteral(ids));
  co_return rows[0]["found"].as<long>();
}

drogon::Task<long> ExhibitionRepository::insert(drogon::orm::DbClientPtr db,
                                                ExhibitionRequest request,
                                                long editorId) {
  const auto rows = co_await db->execSqlCoro(
      "INSERT INTO exhibitions (title, summary, public_description, "
      "start_date, end_date, editor_id) "
      "VALUES ($1, $2, $3, $4::date, $5::date, $6) RETURNING id",
      request.title, request.summary, request.description, request.startDate,
      request.endDate, editorId);
  co_return rows[0]["id"].as<long>();
}

drogon::Task<bool> ExhibitionRepository::update(drogon::orm::DbClientPtr db,
                                                long id,
                                                ExhibitionRequest request,
                                                long editorId) {
  const auto result = co_await db->execSqlCoro(
      std::string("UPDATE exhibitions SET title = $1, summary = $2, "
                  "public_description = $3, start_date = $4::date, "
                  "end_date = $5::date, ") +
          EDITED + " WHERE id = $6" + editable("$7"),
      request.title, request.summary, request.description, request.startDate,
      request.endDate, id, editorId);
  co_return result.affectedRows() > 0;
}

drogon::Task<> ExhibitionRepository::replaceItems(
    drogon::orm::DbClientPtr db, long id,
    std::vector<ExhibitionRequest::Item> items) {
  co_await db->execSqlCoro("DELETE FROM exhibition_items WHERE exhibition_id = $1",
                           id);
  int order = 0;
  for (const auto &item : items) {
    co_await db->execSqlCoro(
        "INSERT INTO exhibition_items (exhibition_id, artifact_id, sort_order, "
        "caption) VALUES ($1, $2, $3, $4)",
        id, item.artifactId, ++order, item.caption);
  }
}

drogon::Task<std::optional<std::string>> ExhibitionRepository::setCover(
    drogon::orm::DbClientPtr db, long id, std::string fileKey,
    std::string contentType, long editorId) {
  // Nối với chính bảng để RETURNING trả được ảnh cũ.
  const auto rows = co_await db->execSqlCoro(
      std::string("UPDATE exhibitions x SET cover_file = $2, "
                  "cover_content_type = $3, ") +
          "status = CASE WHEN x.status IN ('PUBLISHED', 'UNPUBLISHED') "
          "THEN 'DRAFT' ELSE x.status END, updated_at = now() "
          "FROM exhibitions old WHERE x.id = $1 AND old.id = $1 "
          "AND x.status <> 'PENDING' AND x.editor_id = $4 "
          "RETURNING old.cover_file",
      id, fileKey, contentType, editorId);
  if (rows.empty()) co_return std::nullopt;
  const auto &old = rows[0]["cover_file"];
  co_return old.isNull() ? std::string() : old.as<std::string>();
}

drogon::Task<std::optional<std::string>> ExhibitionRepository::removeDraft(
    drogon::orm::DbClientPtr db, long id, long editorId) {
  const auto rows = co_await db->execSqlCoro(
      "DELETE FROM exhibitions WHERE id = $1 AND status = 'DRAFT' "
      "AND editor_id = $2 RETURNING cover_file",
      id, editorId);
  if (rows.empty()) co_return std::nullopt;
  const auto &key = rows[0]["cover_file"];
  co_return key.isNull() ? std::string() : key.as<std::string>();
}

drogon::Task<std::optional<ExhibitionRepository::Cover>>
ExhibitionRepository::findCover(drogon::orm::DbClientPtr db, long id,
                                bool publishedOnly) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT cover_file, cover_content_type, editor_id "
                  "FROM exhibitions WHERE id = $1 AND cover_file IS NOT NULL") +
          (publishedOnly ? " AND status = 'PUBLISHED'" : ""),
      id);
  if (rows.empty()) co_return std::nullopt;
  co_return Cover{rows[0]["cover_file"].as<std::string>(),
                  rows[0]["cover_content_type"].as<std::string>(),
                  rows[0]["editor_id"].as<long>()};
}

}  // namespace dcsv
