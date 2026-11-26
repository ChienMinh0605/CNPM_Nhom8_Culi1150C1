#include "controllers/AuthController.h"

#include "controllers/AccountErrors.h"
#include "filters/AuthFilters.h"

using dcsv::AccountError;
using dcsv::AuthService;
using dcsv::AuthSession;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

Task<HttpResponsePtr> AuthController::login(HttpRequestPtr req) {
  const auto body = req->getJsonObject();
  std::string error;
  auto request =
      dcsv::LoginRequest::fromJson(body ? *body : Json::Value(), &error);
  if (!request) co_return dcsv::invalidInput(error);
  AuthSession session;
  try {
    session = co_await AuthService::login(std::move(*request));
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(session);
}

Task<HttpResponsePtr> AuthController::registerMember(HttpRequestPtr req) {
  const auto body = req->getJsonObject();
  std::string error;
  auto request =
      dcsv::RegisterRequest::fromJson(body ? *body : Json::Value(), &error);
  if (!request) co_return dcsv::invalidInput(error);
  AuthSession session;
  try {
    session = co_await AuthService::registerMember(std::move(*request));
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(session, drogon::k201Created);
}

Task<HttpResponsePtr> AuthController::logout(HttpRequestPtr req) {
  co_await AuthService::logout(dcsv::currentAccount(req).id);
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}

Task<HttpResponsePtr> AuthController::me(HttpRequestPtr req) {
  co_return dcsv::modelResponse(dcsv::currentAccount(req));
}
