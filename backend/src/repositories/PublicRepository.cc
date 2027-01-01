#include "repositories/PublicRepository.h"

#include "repositories/VnTime.h"

namespace dcsv {

namespace {

const char *CARD_COLUMNS =
    "a.id, a.code, a.zone_id, z.name AS zone_name, a.name, a.dating, "
    "a.year_from, a.year_to, a.material, a.summary, (SELECT m.id FROM media_assets m "
    "WHERE m.artifact_id = a.id AND m.is_cover AND m.visibility = 'PUBLIC') "
    "AS cover_id";

const char *FROM =
    " FROM artifacts a JOIN zones z ON z.id = a.zone_id "
    "WHERE a.status = 'PUBLISHED' ";

// $1 mẫu LIKE ("" là không lọc), $2 khu (0 là mọi khu).
const char *FILTER =
    "AND ($1::text = '' OR unaccent(lower(a.name)) LIKE unaccent(lower($1::text)) "
    "OR unaccent(lower(a.summary)) LIKE unaccent(lower($1::text))) "
    "AND ($2::bigint = 0 OR a.zone_id = $2::bigint) ";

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

Artifact cardFrom(const drogon::orm::Row &row) {
  Artifact artifact;
  artifact.id = row["id"].as<long>();
  artifact.code = row["code"].as<std::string>();
  artifact.zoneId = row["zone_id"].as<long>();
  artifact.zoneName = row["zone_name"].as<std::string>();
  artifact.name = row["name"].as<std::string>();
  artifact.dating = row["dating"].as<std::string>();
  if (!row["year_from"].isNull()) {
    artifact.yearFrom = row["year_from"].as<int>();
    artifact.yearTo = row["year_to"].as<int>();
  }
  artifact.material = row["material"].as<std::string>();
  artifact.summary = row["summary"].as<std::string>();
  artifact.status = "PUBLISHED";
  if (!row["cover_id"].isNull()) artifact.coverMediaId = row["cover_id"].as<long>();
  return artifact;
}

const char *ARTICLE_COLUMNS =
    ", a.dimensions, a.discovery_place, a.public_description";

Artifact articleFrom(const drogon::orm::Row &row) {
  Artifact artifact = cardFrom(row);
  artifact.dimensions = row["dimensions"].as<std::string>();
  artifact.discoveryPlace = row["discovery_place"].as<std::string>();
  artifact.publicDescription = row["public_description"].as<std::string>();
  return artifact;
}

}  // namespace

drogon::Task<std::vector<Zone>> PublicRepository::findZones(
    drogon::orm::DbClientPtr db) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT z.id, z.code, z.name, z.period_range, z.description, z.sort_order, "
      "z.cover_file IS NOT NULL AS has_cover, (SELECT count(*) FROM artifacts a "
      "WHERE a.zone_id = z.id AND a.status = 'PUBLISHED') AS artifact_count "
      "FROM zones z ORDER BY z.sort_order, z.id");
  std::vector<Zone> zones;
  for (const auto &row : rows) {
    Zone zone;
    zone.id = row["id"].as<long>();
    zone.code = row["code"].as<std::string>();
    zone.name = row["name"].as<std::string>();
    zone.periodRange = row["period_range"].as<std::string>();
    zone.description = row["description"].as<std::string>();
    zone.sortOrder = row["sort_order"].as<int>();
    zone.hasCover = row["has_cover"].as<bool>();
    zone.artifactCount = row["artifact_count"].as<long>();
    zones.push_back(std::move(zone));
  }
  co_return zones;
}

drogon::Task<ArtifactPage> PublicRepository::findArtifactPage(
    drogon::orm::DbClientPtr db, ArtifactQuery query) {
  const std::string pattern = likePattern(query.q);
  const long offset = static_cast<long>(query.page - 1) * query.pageSize;
  const auto count = co_await db->execSqlCoro(
      std::string("SELECT count(*) AS total") + FROM + FILTER, pattern,
      query.zoneId);
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + CARD_COLUMNS + FROM + FILTER +
          "ORDER BY z.sort_order, a.code LIMIT $3 OFFSET $4",
      pattern, query.zoneId, static_cast<long>(query.pageSize), offset);
  ArtifactPage page;
  page.total = count[0]["total"].as<long>();
  for (const auto &row : rows) page.items.push_back(cardFrom(row));
  co_return page;
}

drogon::Task<ArtifactPage> PublicRepository::findTimeline(
    drogon::orm::DbClientPtr db) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + CARD_COLUMNS + FROM +
      "AND a.year_from IS NOT NULL ORDER BY a.year_from, a.year_to, a.code");
  ArtifactPage page;
  for (const auto &row : rows) page.items.push_back(cardFrom(row));
  page.total = static_cast<long>(page.items.size());
  co_return page;
}

drogon::Task<std::vector<Artifact>> PublicRepository::findFeatured(
    drogon::orm::DbClientPtr db, long limit) {
  // shortcut: chưa có cờ "nổi bật" do người chọn; lấy hiện vật mới xuất bản
  // nhất có ảnh. Cần chọn tay thì thêm cột featured vào artifacts.
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT * FROM (SELECT ") + CARD_COLUMNS +
          ", a.published_at" + FROM +
          ") f WHERE f.cover_id IS NOT NULL "
          "ORDER BY f.published_at DESC NULLS LAST, f.id LIMIT $1",
      limit);
  std::vector<Artifact> items;
  for (const auto &row : rows) items.push_back(cardFrom(row));
  co_return items;
}

drogon::Task<std::optional<Artifact>> PublicRepository::findArtifactByCode(
    drogon::orm::DbClientPtr db, std::string code) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + CARD_COLUMNS + ARTICLE_COLUMNS + ", " +
          vnTime("a.published_at") + " AS published_at" + FROM +
          "AND a.code = $1",
      code);
  if (rows.empty()) co_return std::nullopt;
  const auto &row = rows[0];
  Artifact artifact = articleFrom(row);
  if (!row["published_at"].isNull()) {
    artifact.publishedAt = row["published_at"].as<std::string>();
  }
  co_return artifact;
}

drogon::Task<std::vector<Artifact>> PublicRepository::findAllArticles(
    drogon::orm::DbClientPtr db) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + CARD_COLUMNS + ARTICLE_COLUMNS + FROM +
      "ORDER BY z.sort_order, a.code");
  std::vector<Artifact> items;
  for (const auto &row : rows) items.push_back(articleFrom(row));
  co_return items;
}

drogon::Task<std::vector<std::string>> PublicRepository::findForQuestion(
    drogon::orm::DbClientPtr db, std::string text, long limit) {
  // plainto_tsquery nối các từ bằng & (phải có đủ); đổi thành | để bài có càng
  // nhiều từ của câu hỏi thì điểm càng cao.
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT f.code FROM (SELECT a.code, ts_rank("
          "setweight(to_tsvector('simple', unaccent(a.name || ' ' || a.code)), 'A') || "
          "setweight(to_tsvector('simple', unaccent(concat_ws(' ', a.summary, "
          "a.dating, a.material, a.discovery_place, z.name))), 'B') || "
          "to_tsvector('simple', unaccent(a.public_description)), "
          "replace(plainto_tsquery('simple', unaccent($1::text))::text, '&', '|')"
          "::tsquery) AS score") +
          FROM + ") f WHERE f.score > 0 ORDER BY f.score DESC, f.code LIMIT $2",
      text, limit);
  std::vector<std::string> codes;
  for (const auto &row : rows) codes.push_back(row["code"].as<std::string>());
  co_return codes;
}

drogon::Task<std::optional<std::pair<std::string, std::string>>>
PublicRepository::findMediaFile(drogon::orm::DbClientPtr db, long mediaId) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT m.file_key, m.content_type FROM media_assets m "
      "JOIN artifacts a ON a.id = m.artifact_id WHERE m.id = $1 "
      "AND m.type <> 'VIDEO' AND m.visibility = 'PUBLIC' "
      "AND a.status = 'PUBLISHED'",
      mediaId);
  if (rows.empty()) co_return std::nullopt;
  co_return std::make_pair(rows[0]["file_key"].as<std::string>(),
                           rows[0]["content_type"].as<std::string>());
}

drogon::Task<std::vector<ClosedDay>> PublicRepository::findUpcomingClosedDays(
    drogon::orm::DbClientPtr db, long limit) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT to_char(day, 'YYYY-MM-DD') AS day, reason FROM closed_days "
      "WHERE day >= (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date "
      "ORDER BY day LIMIT $1",
      limit);
  std::vector<ClosedDay> days;
  for (const auto &row : rows) {
    days.push_back({row["day"].as<std::string>(), row["reason"].as<std::string>()});
  }
  co_return days;
}

}  // namespace dcsv
