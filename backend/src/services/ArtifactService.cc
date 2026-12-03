#include "services/ArtifactService.h"
#include "utils/DbCommit.h"

#include <drogon/drogon.h>

#include "integrations/MediaStorage.h"
#include "repositories/ArtifactRepository.h"
#include "repositories/MediaAssetRepository.h"
#include "repositories/ZoneRepository.h"
#include "utils/ArtifactCode.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

const char *ZONE_NOT_FOUND = "Khu trưng bày không tồn tại";

drogon::Task<Artifact> loadDetail(drogon::orm::DbClientPtr db, long id,
                                  bool internal) {
  std::optional<Artifact> artifact =
      co_await ArtifactRepository::findById(db, id, internal);
  if (!artifact) throw ArtifactError("NOT_FOUND", "Không tìm thấy hồ sơ hiện vật");
  artifact->media =
      co_await MediaAssetRepository::findByArtifact(db, id, internal);
  co_return *artifact;
}

}  // namespace

drogon::Task<ArtifactPage> ArtifactService::search(ArtifactQuery query,
                                                   Role viewer) {
  co_return co_await ArtifactRepository::findPage(
      drogon::app().getDbClient(), query, seesInternal(viewer));
}

drogon::Task<Artifact> ArtifactService::detail(long id, Role viewer) {
  co_return co_await loadDetail(drogon::app().getDbClient(), id,
                                seesInternal(viewer));
}

drogon::Task<Artifact> ArtifactService::create(ArtifactRequest request,
                                               long createdBy) {
  // Cấp số và lưu hồ sơ trong một giao dịch: dòng khu bị khóa nên hai
  // người tạo cùng lúc không nhận trùng mã.
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const auto sequence = co_await ZoneRepository::takeSequence(tx, request.zoneId);
  if (!sequence) throw ArtifactError("ZONE_NOT_FOUND", ZONE_NOT_FOUND);
  if (sequence->second > 9999) {
    tx->rollback();
    throw ArtifactError("ZONE_FULL", "Khu đã dùng hết 9999 mã hiện vật");
  }
  const std::string code = formatArtifactCode(sequence->first, sequence->second);
  const long id =
      co_await ArtifactRepository::insert(tx, code, request, createdBy);
  Artifact created = co_await loadDetail(tx, id, true);
  co_await commit(std::move(tx));
  co_return created;
}

drogon::Task<Artifact> ArtifactService::update(long id,
                                               ArtifactRequest request) {
  const auto db = drogon::app().getDbClient();
  bool updated = false;
  try {
    updated = co_await ArtifactRepository::update(db, id, request);
  } catch (const drogon::orm::DrogonDbException &e) {
    if (sqlState(e) != SQL_FOREIGN_KEY_VIOLATION) throw;
    throw ArtifactError("ZONE_NOT_FOUND", ZONE_NOT_FOUND);
  }
  if (!updated) {
    // Câu UPDATE bỏ qua hồ sơ Chờ duyệt: còn hồ sơ nghĩa là đang bị khóa.
    if (co_await ArtifactRepository::exists(db, id)) {
      throw ArtifactError("CONTENT_LOCKED",
                          "Hiện vật đang chờ duyệt, chưa sửa được hồ sơ, ảnh và video");
    }
    throw ArtifactError("NOT_FOUND", "Không tìm thấy hồ sơ hiện vật");
  }
  co_return co_await loadDetail(db, id, true);
}

drogon::Task<> ArtifactService::remove(long id) {
  const auto db = drogon::app().getDbClient();
  const auto keys = co_await ArtifactRepository::removeDraft(db, id);
  if (!keys) {
    const bool found = co_await ArtifactRepository::exists(db, id);
    if (!found) throw ArtifactError("NOT_FOUND", "Không tìm thấy hồ sơ hiện vật");
    throw ArtifactError("ARTIFACT_NOT_DRAFT",
                        "Chỉ xóa được hồ sơ ở trạng thái Nháp");
  }
  for (const auto &key : *keys) MediaStorage::remove(key);
}

}  // namespace dcsv
