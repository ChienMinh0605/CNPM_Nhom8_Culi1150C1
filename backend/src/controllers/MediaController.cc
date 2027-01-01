#include "controllers/MediaController.h"

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "filters/AuthFilters.h"
#include "integrations/MediaStorage.h"
#include "services/MediaService.h"

using dcsv::ArtifactError;
using dcsv::MediaAsset;
using dcsv::MediaService;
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

Task<HttpResponsePtr> MediaController::upload(HttpRequestPtr req,
                                              long artifactId) {
  auto files = dcsv::uploadedFiles(req, "files");
  if (!files) {
    co_return dcsv::makeError(drogon::k400BadRequest, "INVALID_FILE",
                              "Cần gửi ảnh dạng multipart/form-data, trường files");
  }
  std::vector<MediaAsset> created;
  try {
    created = co_await MediaService::uploadImages(artifactId, std::move(*files));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  auto resp = dcsv::listResponse(created);
  resp->setStatusCode(drogon::k201Created);
  co_return resp;
}

Task<HttpResponsePtr> MediaController::addVideo(HttpRequestPtr req,
                                                long artifactId) {
  std::string error;
  auto request = dcsv::VideoRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  MediaAsset media;
  try {
    media = co_await MediaService::addVideo(artifactId, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(media, drogon::k201Created);
}

Task<HttpResponsePtr> MediaController::setNarration(HttpRequestPtr req,
                                                    long artifactId) {
  auto files = dcsv::uploadedFiles(req, "file");
  if (!files || files->size() != 1) {
    co_return dcsv::makeError(drogon::k400BadRequest, "INVALID_FILE",
                              "Cần gửi đúng một file MP3 dạng multipart/form-data, "
                              "trường file");
  }
  MediaAsset media;
  try {
    media = co_await MediaService::setNarration(artifactId, (*files)[0]);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(media, drogon::k201Created);
}

Task<HttpResponsePtr> MediaController::reorder(HttpRequestPtr req,
                                               long artifactId) {
  std::string error;
  auto request = dcsv::MediaOrderRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  std::vector<MediaAsset> media;
  try {
    media = co_await MediaService::reorder(artifactId, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::listResponse(media);
}

Task<HttpResponsePtr> MediaController::update(HttpRequestPtr req, long id) {
  std::string error;
  auto request = dcsv::MediaUpdateRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  MediaAsset media;
  try {
    media = co_await MediaService::update(id, std::move(*request));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::modelResponse(media);
}

Task<HttpResponsePtr> MediaController::remove(HttpRequestPtr, long id) {
  try {
    co_await MediaService::remove(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}

Task<HttpResponsePtr> MediaController::file(HttpRequestPtr req, long id) {
  MediaAsset media;
  try {
    media = co_await MediaService::fileForViewer(id, dcsv::currentAccount(req).role);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return dcsv::MediaStorage::response(media.fileKey, media.contentType);
}
