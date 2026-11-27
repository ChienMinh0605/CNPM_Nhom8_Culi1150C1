#include "controllers/ContentController.h"

#include <map>

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "filters/AuthFilters.h"
#include "services/ContentService.h"

using dcsv::ArtifactError;
using dcsv::ContentItem;
using dcsv::ContentService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

Json::Value bodyOf(const HttpRequestPtr &req) {
  const auto body = req->getJsonObject();
  return body ? *body : Json::Value();
}

}  // namespace

Task<HttpResponsePtr> ContentController::saveDescription(HttpRequestPtr req,
                                                         long id) {
  std::string error;
  auto request = dcsv::PublicDescriptionRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  dcsv::Artifact artifact;
  try {
    artifact = co_await ContentService::saveArtifactDescription(
        id, std::move(*request), dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return HttpResponse::newHttpJsonResponse(artifact.toDetailJson());
}

Task<HttpResponsePtr> ContentController::mine(HttpRequestPtr req) {
  const auto &params = req->getParameters();
  std::string error;
  auto query = dcsv::ContentQuery::fromParams(
      std::map<std::string, std::string>(params.begin(), params.end()), &error);
  if (!query) co_return dcsv::invalidInput(error);
  const auto items =
      co_await ContentService::mine(dcsv::currentAccount(req).id, std::move(*query));
  co_return dcsv::listResponse(items);
}

Task<HttpResponsePtr> ContentController::pending(HttpRequestPtr) {
  const auto items = co_await ContentService::pending();
  co_return dcsv::listResponse(items);
}

Task<HttpResponsePtr> ContentController::submit(HttpRequestPtr req,
                                                std::string type, long id) {
  ContentItem item;
  try {
    item = co_await ContentService::submit(type, id, dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(item);
}

Task<HttpResponsePtr> ContentController::approve(HttpRequestPtr,
                                                 std::string type, long id) {
  ContentItem item;
  try {
    item = co_await ContentService::approve(type, id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(item);
}

Task<HttpResponsePtr> ContentController::reject(HttpRequestPtr req,
                                                std::string type, long id) {
  std::string error;
  auto request = dcsv::RejectRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  ContentItem item;
  try {
    item = co_await ContentService::reject(type, id, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(item);
}

Task<HttpResponsePtr> ContentController::unpublish(HttpRequestPtr,
                                                   std::string type, long id) {
  ContentItem item;
  try {
    item = co_await ContentService::unpublish(type, id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(item);
}
