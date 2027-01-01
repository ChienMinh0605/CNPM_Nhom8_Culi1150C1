#include "controllers/PublicController.h"

#include <map>

#include "controllers/AccountErrors.h"
#include "controllers/ArtifactErrors.h"
#include "integrations/MediaStorage.h"
#include "services/AssistantService.h"
#include "services/PublicService.h"

using dcsv::ArtifactError;
using dcsv::PublicService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

std::map<std::string, std::string> paramsOf(const HttpRequestPtr &req) {
  const auto &params = req->getParameters();
  return {params.begin(), params.end()};
}

HttpResponsePtr json(const Json::Value &body) {
  return HttpResponse::newHttpJsonResponse(body);
}

// Ảnh công khai được trình duyệt giữ ngắn hạn; gỡ xuất bản thì tối đa một
// phút sau ảnh hết hiện.
HttpResponsePtr publicFile(const std::pair<std::string, std::string> &file,
                           const std::string &range = "") {
  auto resp = dcsv::MediaStorage::response(file.first, file.second, range);
  if (resp->statusCode() != drogon::k404NotFound) {
    resp->addHeader("Cache-Control", "public, max-age=60");
  }
  return resp;
}

}  // namespace

Task<HttpResponsePtr> PublicController::home(HttpRequestPtr) {
  co_return json((co_await PublicService::home()).toJson());
}

Task<HttpResponsePtr> PublicController::visitInfo(HttpRequestPtr) {
  co_return json((co_await PublicService::visitInfo()).toJson());
}

Task<HttpResponsePtr> PublicController::zones(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await PublicService::zones());
}

Task<HttpResponsePtr> PublicController::artifacts(HttpRequestPtr req) {
  std::string error;
  auto query = dcsv::ArtifactQuery::fromParams(paramsOf(req), &error);
  if (!query) co_return dcsv::invalidInput(error);
  co_return json((co_await PublicService::artifacts(std::move(*query))).toPublicJson());
}

Task<HttpResponsePtr> PublicController::artifact(HttpRequestPtr,
                                                 std::string code) {
  dcsv::Artifact artifact;
  try {
    artifact = co_await PublicService::artifact(std::move(code));
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return json(artifact.toPublicDetailJson());
}

Task<HttpResponsePtr> PublicController::timeline(HttpRequestPtr) {
  co_return json((co_await PublicService::timeline()).toPublicJson());
}

Task<HttpResponsePtr> PublicController::ask(HttpRequestPtr req) {
  const auto body = req->getJsonObject();
  std::string error;
  auto question =
      dcsv::AskRequest::fromJson(body ? *body : Json::Value(), &error);
  if (!question) co_return dcsv::invalidInput(error);
  // Khách vào qua Cloudflare Tunnel nên peerAddr là container caddy; cổng backend
  // chỉ mở trên 127.0.0.1 nên người ngoài không tự đặt được header này.
  std::string ip = req->getHeader("CF-Connecting-IP");
  if (ip.empty()) ip = req->peerAddr().toIp();
  dcsv::AssistantAnswer answer;
  try {
    answer = co_await dcsv::AssistantService::defaultInstance().ask(
        std::move(*question), std::move(ip));
  } catch (const dcsv::ChatModelError &e) {
    co_return dcsv::makeError(e.code == "TOO_MANY_QUESTIONS"
                                  ? drogon::k429TooManyRequests
                                  : drogon::k503ServiceUnavailable,
                              e.code, e.what());
  }
  co_return dcsv::modelResponse(answer);
}

Task<HttpResponsePtr> PublicController::mediaFile(HttpRequestPtr req, long id) {
  std::pair<std::string, std::string> file;
  try {
    file = co_await PublicService::mediaFile(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return publicFile(file, req->getHeader("range"));
}

Task<HttpResponsePtr> PublicController::exhibitions(HttpRequestPtr req) {
  std::string error;
  auto query = dcsv::ExhibitionPhaseQuery::fromParams(paramsOf(req), &error);
  if (!query) co_return dcsv::invalidInput(error);
  co_return json((co_await PublicService::exhibitions(std::move(*query))).toJson());
}

Task<HttpResponsePtr> PublicController::exhibition(HttpRequestPtr, long id) {
  dcsv::Exhibition exhibition;
  try {
    exhibition = co_await PublicService::exhibition(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return json(exhibition.toPublicDetailJson());
}

Task<HttpResponsePtr> PublicController::exhibitionCover(HttpRequestPtr, long id) {
  std::pair<std::string, std::string> file;
  try {
    file = co_await PublicService::exhibitionCover(id);
  } catch (const ArtifactError &e) {
    co_return dcsv::artifactErrorResponse(e);
  }
  co_return publicFile(file);
}
