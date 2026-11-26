#include "repositories/ZoneRepository.h"

#include <drogon/drogon.h>

namespace dcsv {

namespace {

// Dùng được cả sau SELECT ... FROM zones và UPDATE zones ... RETURNING.
const char *COLUMNS =
    "zones.id, zones.code, zones.name, zones.period_range, zones.description, "
    "zones.sort_order, zones.cover_file IS NOT NULL AS has_cover, "
    "(SELECT count(*) FROM artifacts a WHERE a.zone_id = zones.id) "
    "AS artifact_count";

Zone fromRow(const drogon::orm::Row &row) {
  Zone zone;
  zone.id = row["id"].as<long>();
  zone.code = row["code"].as<std::string>();
  zone.name = row["name"].as<std::string>();
  zone.periodRange = row["period_range"].as<std::string>();
  zone.description = row["description"].as<std::string>();
  zone.sortOrder = row["sort_order"].as<int>();
  zone.hasCover = row["has_cover"].as<bool>();
  zone.artifactCount = row["artifact_count"].as<long>();
  return zone;
}

std::optional<Zone> firstRow(const drogon::orm::Result &rows) {
  if (rows.empty()) return std::nullopt;
  return fromRow(rows[0]);
}

// Cột khóa file có thể NULL: đổi thành "".
std::optional<std::string> keyOrEmpty(const drogon::orm::Result &rows) {
  if (rows.empty()) return std::nullopt;
  const auto &field = rows[0]["cover_file"];
  return field.isNull() ? std::string() : field.as<std::string>();
}

drogon::orm::DbClientPtr db() { return drogon::app().getDbClient(); }

}  // namespace

drogon::Task<std::vector<Zone>> ZoneRepository::findAll() {
  const auto rows = co_await db()->execSqlCoro(
      std::string("SELECT ") + COLUMNS + " FROM zones ORDER BY sort_order, id");
  std::vector<Zone> zones;
  for (const auto &row : rows) zones.push_back(fromRow(row));
  co_return zones;
}

drogon::Task<std::optional<Zone>> ZoneRepository::findById(long id) {
  co_return firstRow(co_await db()->execSqlCoro(
      std::string("SELECT ") + COLUMNS + " FROM zones WHERE id = $1", id));
}

drogon::Task<std::optional<Zone>> ZoneRepository::update(long id,
                                                         ZoneRequest request) {
  co_return firstRow(co_await db()->execSqlCoro(
      std::string("UPDATE zones SET name = $1, period_range = $2, "
                  "description = $3 WHERE id = $4 RETURNING ") +
          COLUMNS,
      request.name, request.periodRange, request.description, id));
}

drogon::Task<std::optional<std::string>> ZoneRepository::remove(long id) {
  co_return keyOrEmpty(co_await db()->execSqlCoro(
      "DELETE FROM zones WHERE id = $1 RETURNING cover_file", id));
}

drogon::Task<std::optional<std::string>> ZoneRepository::setCover(
    long id, std::string fileKey, std::string contentType) {
  // Nối với chính bảng zones để RETURNING trả được giá trị trước khi sửa.
  co_return keyOrEmpty(co_await db()->execSqlCoro(
      "UPDATE zones z SET cover_file = $2, cover_content_type = $3 "
      "FROM zones old WHERE z.id = $1 AND old.id = $1 "
      "RETURNING old.cover_file",
      id, fileKey, contentType));
}

drogon::Task<std::optional<std::pair<std::string, std::string>>>
ZoneRepository::findCover(long id) {
  const auto rows = co_await db()->execSqlCoro(
      "SELECT cover_file, cover_content_type FROM zones "
      "WHERE id = $1 AND cover_file IS NOT NULL",
      id);
  if (rows.empty()) co_return std::nullopt;
  co_return std::make_pair(rows[0]["cover_file"].as<std::string>(),
                           rows[0]["cover_content_type"].as<std::string>());
}

drogon::Task<std::optional<std::pair<std::string, int>>>
ZoneRepository::takeSequence(drogon::orm::DbClientPtr db, long id) {
  const auto rows = co_await db->execSqlCoro(
      "UPDATE zones SET next_seq = next_seq + 1 WHERE id = $1 "
      "RETURNING code, next_seq",
      id);
  if (rows.empty()) co_return std::nullopt;
  co_return std::make_pair(rows[0]["code"].as<std::string>(),
                           rows[0]["next_seq"].as<int>());
}

}  // namespace dcsv
