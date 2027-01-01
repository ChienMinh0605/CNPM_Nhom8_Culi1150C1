#include "repositories/ArtifactRepository.h"

#include "repositories/VnTime.h"

namespace dcsv {

namespace {

// Chuỗi tùy chọn từ cột có thể NULL.
std::optional<std::string> nullableText(const drogon::orm::Field &field) {
  if (field.isNull()) return std::nullopt;
  return field.as<std::string>();
}

// Cột của dòng danh sách; internalParam là tham số SQL kiểu boolean.
std::string summaryColumns(const std::string &internalParam) {
  return "a.id, a.code, a.zone_id, z.name AS zone_name, a.name, a.dating, "
         "a.material, a.status, " +
         vnTime("a.updated_at") +
         " AS updated_at, (SELECT m.id FROM media_assets m "
         "WHERE m.artifact_id = a.id AND m.is_cover AND (" +
         internalParam + "::boolean OR m.visibility = 'PUBLIC')) AS cover_id";
}

const char *FROM = " FROM artifacts a JOIN zones z ON z.id = a.zone_id ";

// Lọc theo $1 (mẫu LIKE, "" là không lọc), $2 khu, $3 trạng thái. unaccent
// để "binh gom" tìm được "Bình gốm".
const char *FILTER =
    "WHERE ($1::text = '' OR unaccent(lower(a.code)) LIKE unaccent(lower($1::text)) "
    "OR unaccent(lower(a.name)) LIKE unaccent(lower($1::text))) "
    "AND ($2::bigint = 0 OR a.zone_id = $2::bigint) "
    "AND ($3::text = '' OR a.status = $3::text) ";

const char *EDITED =
    "status = CASE WHEN status IN ('PUBLISHED', 'UNPUBLISHED') THEN 'DRAFT' "
    "ELSE status END, updated_at = now()";

// "%q%" với %, _ và \ trong q được thoát để tìm đúng ký tự đó.
std::string likePattern(const std::string &q) {
  if (q.empty()) return "";
  std::string pattern = "%";
  for (const char c : q) {
    if (c == '%' || c == '_' || c == '\\') pattern.push_back('\\');
    pattern.push_back(c);
  }
  return pattern + "%";
}

Artifact summaryFrom(const drogon::orm::Row &row) {
  Artifact artifact;
  artifact.id = row["id"].as<long>();
  artifact.code = row["code"].as<std::string>();
  artifact.zoneId = row["zone_id"].as<long>();
  artifact.zoneName = row["zone_name"].as<std::string>();
  artifact.name = row["name"].as<std::string>();
  artifact.dating = row["dating"].as<std::string>();
  artifact.material = row["material"].as<std::string>();
  artifact.status = row["status"].as<std::string>();
  artifact.updatedAt = row["updated_at"].as<std::string>();
  if (!row["cover_id"].isNull()) artifact.coverMediaId = row["cover_id"].as<long>();
  return artifact;
}

}  // namespace

drogon::Task<ArtifactPage> ArtifactRepository::findPage(
    drogon::orm::DbClientPtr db, ArtifactQuery query, bool internal) {
  const std::string pattern = likePattern(query.q);
  const long offset = static_cast<long>(query.page - 1) * query.pageSize;
  const auto count = co_await db->execSqlCoro(
      std::string("SELECT count(*) AS total") + FROM + FILTER, pattern,
      query.zoneId, query.status);
  const auto rows = co_await db->execSqlCoro(
      "SELECT " + summaryColumns("$6") + FROM + FILTER +
          "ORDER BY a.updated_at DESC, a.id DESC LIMIT $4 OFFSET $5",
      pattern, query.zoneId, query.status, static_cast<long>(query.pageSize),
      offset, internal);
  ArtifactPage page;
  page.total = count[0]["total"].as<long>();
  for (const auto &row : rows) page.items.push_back(summaryFrom(row));
  co_return page;
}

drogon::Task<std::optional<Artifact>> ArtifactRepository::findById(
    drogon::orm::DbClientPtr db, long id, bool internal) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT " + summaryColumns("$2") +
          ", a.year_from, a.year_to, a.dimensions, a.discovery_place, a.conservation_status, "
          "a.storage_location, a.expert_description, " +
          vnTime("a.created_at") +
          " AS created_at, a.summary, a.public_description, a.editor_id, "
          "(SELECT e.full_name FROM accounts e WHERE e.id = a.editor_id) "
          "AS editor_name, a.reject_reason, " +
          vnTime("a.submitted_at") + " AS submitted_at, " +
          vnTime("a.published_at") + " AS published_at" + FROM +
          "WHERE a.id = $1",
      id, internal);
  if (rows.empty()) co_return std::nullopt;
  const auto &row = rows[0];
  Artifact artifact = summaryFrom(row);
  if (!row["year_from"].isNull()) {
    artifact.yearFrom = row["year_from"].as<int>();
    artifact.yearTo = row["year_to"].as<int>();
  }
  artifact.dimensions = row["dimensions"].as<std::string>();
  artifact.discoveryPlace = row["discovery_place"].as<std::string>();
  if (internal) {
    artifact.conservationStatus = row["conservation_status"].as<std::string>();
    artifact.storageLocation = row["storage_location"].as<std::string>();
  }
  artifact.expertDescription = row["expert_description"].as<std::string>();
  artifact.createdAt = row["created_at"].as<std::string>();
  artifact.summary = row["summary"].as<std::string>();
  artifact.publicDescription = row["public_description"].as<std::string>();
  if (!row["editor_id"].isNull()) artifact.editorId = row["editor_id"].as<long>();
  artifact.editorName = nullableText(row["editor_name"]);
  artifact.rejectReason = nullableText(row["reject_reason"]);
  artifact.submittedAt = nullableText(row["submitted_at"]);
  artifact.publishedAt = nullableText(row["published_at"]);
  co_return artifact;
}

drogon::Task<long> ArtifactRepository::insert(drogon::orm::DbClientPtr db,
                                              std::string code,
                                              ArtifactRequest request,
                                              long createdBy) {
  const auto rows = co_await db->execSqlCoro(
      "INSERT INTO artifacts (code, zone_id, name, dating, material, "
      "dimensions, discovery_place, conservation_status, storage_location, "
      "expert_description, created_by, year_from, year_to) "
      "VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13) "
      "RETURNING id",
      code, request.zoneId, request.name, request.dating, request.material,
      request.dimensions, request.discoveryPlace, request.conservationStatus,
      request.storageLocation, request.expertDescription, createdBy,
      request.yearFrom, request.yearTo);
  co_return rows[0]["id"].as<long>();
}

drogon::Task<bool> ArtifactRepository::update(drogon::orm::DbClientPtr db,
                                              long id,
                                              ArtifactRequest request) {
  const auto result = co_await db->execSqlCoro(
      std::string("UPDATE artifacts SET zone_id = $1, name = $2, dating = $3, "
                  "material = $4, dimensions = $5, discovery_place = $6, "
                  "conservation_status = $7, storage_location = $8, "
                  "expert_description = $9, year_from = $10, year_to = $11, ") +
          EDITED + " WHERE id = $12 AND status <> 'PENDING'",
      request.zoneId, request.name, request.dating, request.material,
      request.dimensions, request.discoveryPlace, request.conservationStatus,
      request.storageLocation, request.expertDescription, request.yearFrom,
      request.yearTo, id);
  co_return result.affectedRows() > 0;
}

drogon::Task<bool> ArtifactRepository::markEdited(drogon::orm::DbClientPtr db,
                                                  long id) {
  const auto result = co_await db->execSqlCoro(
      std::string("UPDATE artifacts SET ") + EDITED +
          " WHERE id = $1 AND status <> 'PENDING'",
      id);
  co_return result.affectedRows() > 0;
}

drogon::Task<std::optional<std::vector<std::string>>>
ArtifactRepository::removeDraft(drogon::orm::DbClientPtr db, long id) {
  // Câu SELECT chính đọc media_assets theo ảnh chụp trước khi xóa, nên vẫn
  // thấy các ảnh sắp bị xóa theo hồ sơ.
  const auto rows = co_await db->execSqlCoro(
      "WITH d AS (DELETE FROM artifacts WHERE id = $1 AND status = 'DRAFT' "
      "RETURNING id) SELECT (SELECT count(*) FROM d) AS deleted, "
      "m.file_key FROM (SELECT 1) one LEFT JOIN media_assets m "
      "ON m.artifact_id = $1 AND m.file_key IS NOT NULL",
      id);
  if (rows.empty() || rows[0]["deleted"].as<long>() == 0) co_return std::nullopt;
  std::vector<std::string> keys;
  for (const auto &row : rows) {
    if (!row["file_key"].isNull()) keys.push_back(row["file_key"].as<std::string>());
  }
  co_return keys;
}

drogon::Task<bool> ArtifactRepository::exists(drogon::orm::DbClientPtr db,
                                              long id) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT 1 FROM artifacts WHERE id = $1", id);
  co_return !rows.empty();
}

drogon::Task<bool> ArtifactRepository::savePublicDescription(
    drogon::orm::DbClientPtr db, long id, long editorId, std::string summary,
    std::string publicDescription) {
  // Một câu UPDATE: hai BTV lưu cùng lúc thì chỉ người đầu nhận hiện vật.
  // Chữ thay đổi thì bản thuyết minh không còn khớp nên về Nội bộ (FR49); mọi
  // phần của câu WITH đọc dữ liệu trước khi sửa nên so được với chữ cũ.
  const auto rows = co_await db->execSqlCoro(
      std::string("WITH saved AS (UPDATE artifacts SET summary = $1, "
                  "public_description = $2, "
                  "editor_id = COALESCE(editor_id, $3), ") +
          EDITED +
          " WHERE id = $4 AND status <> 'PENDING' "
          "AND (editor_id IS NULL OR editor_id = $3) RETURNING id), "
          "stale AS (UPDATE media_assets m SET visibility = 'INTERNAL' "
          "FROM saved s JOIN artifacts a ON a.id = s.id "
          "WHERE m.artifact_id = s.id AND m.type = 'AUDIO' "
          "AND (a.summary <> $1 OR a.public_description <> $2)) "
          "SELECT id FROM saved",
      summary, publicDescription, editorId, id);
  co_return !rows.empty();
}

drogon::Task<bool> ArtifactRepository::allPublicImages(
    drogon::orm::DbClientPtr db, long id, std::set<long> mediaIds) {
  // Drogon không truyền được mảng, nên gửi dạng chữ {1,2,3} rồi ép kiểu.
  std::string array = "{";
  for (const long mediaId : mediaIds) {
    if (array.size() > 1) array += ",";
    array += std::to_string(mediaId);
  }
  array += "}";
  const auto rows = co_await db->execSqlCoro(
      "SELECT count(*) AS found FROM media_assets WHERE id = ANY($1::bigint[]) "
      "AND artifact_id = $2 AND type = 'IMAGE' AND visibility = 'PUBLIC'",
      array, id);
  co_return rows[0]["found"].as<long>() == static_cast<long>(mediaIds.size());
}

}  // namespace dcsv
