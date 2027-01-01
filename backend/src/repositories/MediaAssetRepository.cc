#include "repositories/MediaAssetRepository.h"

namespace dcsv {

namespace {

const char *COLUMNS =
    "id, artifact_id, type, COALESCE(file_key, '') AS file_key, "
    "COALESCE(content_type, '') AS content_type, "
    "COALESCE(youtube_id, '') AS youtube_id, title, source, license, "
    "visibility, sort_order, is_cover";

// Thứ tự tiếp theo của hiện vật $1, đọc trong câu INSERT ... SELECT.
const char *NEXT_ORDER =
    "(SELECT COALESCE(MAX(sort_order) + 1, 0) FROM media_assets "
    "WHERE artifact_id = $1)";

MediaAsset fromRow(const drogon::orm::Row &row) {
  MediaAsset media;
  media.id = row["id"].as<long>();
  media.artifactId = row["artifact_id"].as<long>();
  media.type = row["type"].as<std::string>();
  media.fileKey = row["file_key"].as<std::string>();
  media.contentType = row["content_type"].as<std::string>();
  media.youtubeId = row["youtube_id"].as<std::string>();
  media.title = row["title"].as<std::string>();
  media.source = row["source"].as<std::string>();
  media.license = row["license"].as<std::string>();
  media.visibility = row["visibility"].as<std::string>();
  media.sortOrder = row["sort_order"].as<int>();
  media.isCover = row["is_cover"].as<bool>();
  return media;
}

// "{1,2,3}" để truyền vào tham số kiểu bigint[].
std::string idArray(const std::vector<long> &ids) {
  std::string text = "{";
  for (std::size_t i = 0; i < ids.size(); ++i) {
    if (i > 0) text += ',';
    text += std::to_string(ids[i]);
  }
  return text + "}";
}

}  // namespace

drogon::Task<std::vector<MediaAsset>> MediaAssetRepository::findByArtifact(
    drogon::orm::DbClientPtr db, long artifactId, bool internal) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + COLUMNS +
          " FROM media_assets WHERE artifact_id = $1 "
          "AND ($2::boolean OR visibility = 'PUBLIC') ORDER BY sort_order, id",
      artifactId, internal);
  std::vector<MediaAsset> media;
  for (const auto &row : rows) media.push_back(fromRow(row));
  co_return media;
}

drogon::Task<std::optional<MediaAsset>> MediaAssetRepository::findById(
    drogon::orm::DbClientPtr db, long id) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT ") + COLUMNS + " FROM media_assets WHERE id = $1", id);
  if (rows.empty()) co_return std::nullopt;
  co_return fromRow(rows[0]);
}

drogon::Task<MediaAsset> MediaAssetRepository::insertImage(
    drogon::orm::DbClientPtr db, long artifactId, std::string fileKey,
    std::string contentType) {
  const auto rows = co_await db->execSqlCoro(
      std::string("INSERT INTO media_assets "
                  "(artifact_id, type, file_key, content_type, sort_order, "
                  "is_cover) SELECT $1, 'IMAGE', $2, $3, ") +
          NEXT_ORDER +
          ", NOT EXISTS (SELECT 1 FROM media_assets "
          "WHERE artifact_id = $1 AND is_cover) RETURNING " +
          COLUMNS,
      artifactId, fileKey, contentType);
  co_return fromRow(rows[0]);
}

drogon::Task<MediaAsset> MediaAssetRepository::insertVideo(
    drogon::orm::DbClientPtr db, long artifactId, std::string youtubeId,
    std::string title) {
  const auto rows = co_await db->execSqlCoro(
      std::string("INSERT INTO media_assets "
                  "(artifact_id, type, youtube_id, title, sort_order) "
                  "SELECT $1, 'VIDEO', $2, $3, ") +
          NEXT_ORDER + " RETURNING " + COLUMNS,
      artifactId, youtubeId, title);
  co_return fromRow(rows[0]);
}

drogon::Task<MediaAsset> MediaAssetRepository::replaceAudio(
    drogon::orm::DbClientPtr db, long artifactId, std::string fileKey,
    std::string contentType) {
  co_await db->execSqlCoro(
      "DELETE FROM media_assets WHERE artifact_id = $1 AND type = 'AUDIO'",
      artifactId);
  const auto rows = co_await db->execSqlCoro(
      std::string("INSERT INTO media_assets "
                  "(artifact_id, type, file_key, content_type, sort_order) "
                  "SELECT $1, 'AUDIO', $2, $3, ") +
          NEXT_ORDER + " RETURNING " + COLUMNS,
      artifactId, fileKey, contentType);
  co_return fromRow(rows[0]);
}

drogon::Task<MediaAsset> MediaAssetRepository::update(
    drogon::orm::DbClientPtr db, long id, MediaUpdateRequest request) {
  const auto rows = co_await db->execSqlCoro(
      std::string("UPDATE media_assets SET title = $1, source = $2, "
                  "license = $3, visibility = $4 WHERE id = $5 RETURNING ") +
          COLUMNS,
      request.title, request.source, request.license, request.visibility, id);
  co_return fromRow(rows[0]);
}

drogon::Task<> MediaAssetRepository::remove(drogon::orm::DbClientPtr db,
                                            MediaAsset media) {
  co_await db->execSqlCoro("DELETE FROM media_assets WHERE id = $1", media.id);
  if (!media.isCover) co_return;
  co_await db->execSqlCoro(
      "UPDATE media_assets SET is_cover = true WHERE id = "
      "(SELECT id FROM media_assets WHERE artifact_id = $1 AND type = 'IMAGE' "
      "ORDER BY sort_order, id LIMIT 1)",
      media.artifactId);
}

drogon::Task<> MediaAssetRepository::reorder(drogon::orm::DbClientPtr db,
                                             long artifactId,
                                             std::vector<long> ids,
                                             std::optional<long> coverId) {
  co_await db->execSqlCoro(
      "UPDATE media_assets m SET sort_order = o.n - 1 "
      "FROM unnest($2::bigint[]) WITH ORDINALITY AS o(id, n) "
      "WHERE m.id = o.id AND m.artifact_id = $1",
      artifactId, idArray(ids));
  // Hai câu riêng: chỉ mục "một ảnh đại diện" kiểm từng dòng, bỏ cũ trước
  // rồi mới đặt mới.
  const long cover = coverId.value_or(0);
  co_await db->execSqlCoro(
      "UPDATE media_assets SET is_cover = false "
      "WHERE artifact_id = $1 AND is_cover AND id <> $2",
      artifactId, cover);
  if (coverId) {
    co_await db->execSqlCoro(
        "UPDATE media_assets SET is_cover = true WHERE id = $1 "
        "AND artifact_id = $2",
        cover, artifactId);
  }
}

}  // namespace dcsv
