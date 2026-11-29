#include "services/ZoneService.h"

#include <drogon/orm/Exception.h>

#include <utility>

#include "integrations/ImageStorage.h"
#include "integrations/MediaStorage.h"
#include "repositories/ZoneRepository.h"
#include "services/ArtifactService.h"
#include "services/MediaService.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

const char *ZONE_NOT_FOUND = "Không tìm thấy khu trưng bày";

}  // namespace

drogon::Task<std::vector<Zone>> ZoneService::list() {
  co_return co_await ZoneRepository::findAll();
}

drogon::Task<Zone> ZoneService::update(long id, ZoneRequest request) {
  const auto zone = co_await ZoneRepository::update(id, std::move(request));
  if (!zone) throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  co_return *zone;
}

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
  const ImageStorage &storage = MediaStorage::defaultInstance();
  if (!coverKey->empty()) storage.erase(*coverKey);
}

drogon::Task<Zone> ZoneService::setCover(long id, drogon::HttpFile file) {
  const std::string contentType = MediaService::checkImage(file);
  const ImageStorage &storage = MediaStorage::defaultInstance();
  const std::string key = storage.store(file.fileContent());
  std::optional<std::string> oldKey;
  try {
    oldKey = co_await ZoneRepository::setCover(id, key, contentType);
  } catch (...) {
    storage.erase(key);
    throw;
  }
  if (!oldKey) {
    storage.erase(key);
    throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  }
  if (!oldKey->empty()) storage.erase(*oldKey);
  std::optional<Zone> zone = co_await ZoneRepository::findById(id);
  if (!zone) throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  co_return *zone;
}

drogon::Task<std::pair<std::string, std::string>> ZoneService::cover(long id) {
  const auto file = co_await ZoneRepository::findCover(id);
  if (!file) throw ArtifactError("NOT_FOUND", ZONE_NOT_FOUND);
  co_return *file;
}

}  // namespace dcsv
