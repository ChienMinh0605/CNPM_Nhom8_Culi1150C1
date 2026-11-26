#include "controllers/ArtifactController.h"

#include <map>

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "filters/AuthFilters.h"

using dcsv::Artifact;
using dcsv::ArtifactError;
using dcsv::ArtifactRequest;
using dcsv::ArtifactService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

std::optional<ArtifactRequest> readArtifact(const HttpRequestPtr &req,
                                            std::string *error) {
  const auto body = req->getJsonObject();
  return ArtifactRequest::fromJson(body ? *body : Json::Value(), error);
}

HttpResponsePtr detailResponse(const Artifact &artifact,
                               drogon::HttpStatusCode status = drogon::k200OK) {
  auto resp = HttpResponse::newHttpJsonResponse(artifact.toDetailJson());
  resp->setStatusCode(status);
  return resp;
}

}  // namespace

Task<HttpResponsePtr> ArtifactController::list(HttpRequestPtr req) {
  const auto &params = req->getParameters();
  std::string error;
  auto query = dcsv::ArtifactQuery::fromParams(
      std::map<std::string, std::string>(params.begin(), params.end()), &error);
  if (!query) co_return dcsv::invalidInput(error);
  const dcsv::ArtifactPage page = co_await ArtifactService::search(
      std::move(*query), dcsv::currentAccount(req).role);
  co_return dcsv::modelResponse(page);
}

Task<HttpResponsePtr> ArtifactController::create(HttpRequestPtr req) {
  std::string error;
  auto request = readArtifact(req, &error);
  if (!request) co_return dcsv::invalidInput(error);
  Artifact artifact;
  try {
    artifact = co_await ArtifactService::create(std::move(*request),
                                                dcsv::currentAccount(req).id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(artifact, drogon::k201Created);
}

Task<HttpResponsePtr> ArtifactController::detail(HttpRequestPtr req, long id) {
  Artifact artifact;
  try {
    artifact = co_await ArtifactService::detail(id, dcsv::currentAccount(req).role);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(artifact);
}

Task<HttpResponsePtr> ArtifactController::update(HttpRequestPtr req, long id) {
  std::string error;
  auto request = readArtifact(req, &error);
  if (!request) co_return dcsv::invalidInput(error);
  Artifact artifact;
  try {
    artifact = co_await ArtifactService::update(id, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return detailResponse(artifact);
}

Task<HttpResponsePtr> ArtifactController::remove(HttpRequestPtr, long id) {
  try {
    co_await ArtifactService::remove(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}
