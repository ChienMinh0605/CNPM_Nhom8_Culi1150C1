#include "controllers/ZoneController.h"

#include <utility>

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "integrations/MediaStorage.h"
#include "services/ZoneService.h"

using dcsv::ArtifactError;
using dcsv::Zone;
using dcsv::ZoneService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

Task<HttpResponsePtr> ZoneController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await ZoneService::list());
}

Task<HttpResponsePtr> ZoneController::update(HttpRequestPtr req, long id) {
  const auto body = req->getJsonObject();
  std::string error;
  auto request =
      dcsv::ZoneRequest::fromJson(body ? *body : Json::Value(), &error);
  if (!request) co_return dcsv::invalidInput(error);
  Zone zone;
  try {
    zone = co_await ZoneService::update(id, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(zone);
}

Task<HttpResponsePtr> ZoneController::remove(HttpRequestPtr, long id) {
  try {
    co_await ZoneService::remove(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}

Task<HttpResponsePtr> ZoneController::setCover(HttpRequestPtr req, long id) {
  auto files = dcsv::uploadedFiles(req, "file");
  if (!files || files->size() != 1) {
    co_return dcsv::makeError(drogon::k400BadRequest, "INVALID_FILE",
                              "Cần gửi đúng một ảnh dạng multipart/form-data, "
                              "trường file");
  }
  Zone zone;
  try {
    zone = co_await ZoneService::setCover(id, (*files)[0]);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(zone);
}

Task<HttpResponsePtr> ZoneController::cover(HttpRequestPtr, long id) {
  std::pair<std::string, std::string> file;
  try {
    file = co_await ZoneService::cover(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::MediaStorage::response(file.first, file.second);
}
