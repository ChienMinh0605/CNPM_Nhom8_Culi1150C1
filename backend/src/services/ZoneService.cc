#include "services/ZoneService.h"

#include <drogon/orm/Exception.h>

#include "integrations/MediaStorage.h"
#include "repositories/ZoneRepository.h"
#include "services/ArtifactService.h"
#include "services/MediaService.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

const char *ZONE_NOT_FOUND = "Không tìm thấy khu trưng bày";

}  // namespace

drogon::Task<> ZoneService::remove(long id) {
  std::optional<std::string> coverKey;
  try {
    coverKey = co_await ZoneRepository::remove(id);
  } catch (const drogon::orm::DrogonDbException &e) {
    // artifacts.zone_id là RESTRICT nên CSDL tự chặn.
    if (sqlState(e) != SQL_FOREIGN_KEY_VIOLATION) throw;
    throw ArtifactError("ZONE_HAS_ARTIFACTS", "Khu còn hiện vật, không xóa được");
  }
  if (!coverKey) throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  if (!coverKey->empty()) MediaStorage::remove(*coverKey);
}

drogon::Task<Zone> ZoneService::setCover(long id, drogon::HttpFile file) {
  const std::string contentType = MediaService::checkImage(file);
  const std::string key = MediaStorage::save(file.fileContent());
  std::optional<std::string> oldKey;
  try {
    oldKey = co_await ZoneRepository::setCover(id, key, contentType);
  } catch (...) {
    MediaStorage::remove(key);
    throw;
  }
  if (!oldKey) {
    MediaStorage::remove(key);
    throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  }
  if (!oldKey->empty()) MediaStorage::remove(*oldKey);
  std::optional<Zone> zone = co_await ZoneRepository::findById(id);
  if (!zone) throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  co_return *zone;
}

}  // namespace dcsv
