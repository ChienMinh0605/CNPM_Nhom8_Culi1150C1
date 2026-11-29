#include "controllers/ExhibitionController.h"

#include <map>

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "filters/AuthFilters.h"
#include "integrations/MediaStorage.h"
#include "services/ExhibitionService.h"

using dcsv::ArtifactError;
using dcsv::Exhibition;
using dcsv::ExhibitionService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

Json::Value bodyOf(const HttpRequestPtr &req) {
  const auto body = req->getJsonObject();
  return body ? *body : Json::Value();
}

HttpResponsePtr detailResponse(const Exhibition &exhibition,
                               drogon::HttpStatusCode status = drogon::k200OK) {
  auto resp = HttpResponse::newHttpJsonResponse(exhibition.toDetailJson());
  resp->setStatusCode(status);
  return resp;
}

}  // namespace

Task<HttpResponsePtr> ExhibitionController::list(HttpRequestPtr req) {
  const auto &params = req->getParameters();
  std::string error;
  auto query = dcsv::ContentQuery::fromParams(
      std::map<std::string, std::string>(params.begin(), params.end()), &error);
  if (!query) co_return dcsv::invalidInput(error);
  const auto items =
      co_await ExhibitionService::list(dcsv::currentAccount(req), std::move(*query));
  co_return dcsv::listResponse(items);
}

Task<HttpResponsePtr> ExhibitionController::create(HttpRequestPtr req) {
  std::string error;
  auto request = dcsv::ExhibitionRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  Exhibition created;
  try {
    created = co_await ExhibitionService::create(std::move(*request),
                                                 dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(created, drogon::k201Created);
}

Task<HttpResponsePtr> ExhibitionController::detail(HttpRequestPtr req, long id) {
  Exhibition exhibition;
  try {
    exhibition = co_await ExhibitionService::detail(id, dcsv::currentAccount(req));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(exhibition);
}

Task<HttpResponsePtr> ExhibitionController::update(HttpRequestPtr req, long id) {
  std::string error;
  auto request = dcsv::ExhibitionRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  Exhibition saved;
  try {
    saved = co_await ExhibitionService::update(id, std::move(*request),
                                               dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(saved);
}

Task<HttpResponsePtr> ExhibitionController::remove(HttpRequestPtr req, long id) {
  try {
    co_await ExhibitionService::remove(id, dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}

Task<HttpResponsePtr> ExhibitionController::setCover(HttpRequestPtr req, long id) {
  auto files = dcsv::uploadedFiles(req, "file");
  if (!files || files->size() != 1) {
    co_return dcsv::makeError(drogon::k400BadRequest, "INVALID_FILE",
                              "Cần gửi đúng một ảnh dạng multipart/form-data, "
                              "trường file");
  }
  Exhibition saved;
  try {
    saved = co_await ExhibitionService::setCover(id, (*files)[0],
                                                 dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(saved);
}

Task<HttpResponsePtr> ExhibitionController::cover(HttpRequestPtr req, long id) {
  std::pair<std::string, std::string> file;
  try {
    file = co_await ExhibitionService::cover(id, dcsv::currentAccount(req));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::MediaStorage::response(file.first, file.second);
}
