#include "controllers/AccountController.h"

#include "controllers/AccountErrors.h"
#include "filters/AuthFilters.h"
#include "services/AccountService.h"

using dcsv::Account;
using dcsv::AccountError;
using dcsv::AccountService;
using dcsv::StaffAccountRequest;
using drogon::HttpRequestPtr;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

std::optional<StaffAccountRequest> readStaff(const HttpRequestPtr &req,
                                             std::string *error,
                                             bool withPassword) {
  const auto body = req->getJsonObject();
  return StaffAccountRequest::fromJson(body ? *body : Json::Value(), error,
                                       withPassword);
}

}  // namespace

Task<HttpResponsePtr> AccountController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await AccountService::listStaff());
}

Task<HttpResponsePtr> AccountController::create(HttpRequestPtr req) {
  std::string error;
  auto request = readStaff(req, &error, true);
  if (!request) co_return dcsv::invalidInput(error);
  Account account;
  try {
    account = co_await AccountService::createStaff(std::move(*request));
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(account, drogon::k201Created);
}

Task<HttpResponsePtr> AccountController::update(HttpRequestPtr req, long id) {
  std::string error;
  auto request = readStaff(req, &error, false);
  if (!request) co_return dcsv::invalidInput(error);
  Account account;
  try {
    account = co_await AccountService::updateStaff(dcsv::currentAccount(req),
                                                   id, std::move(*request));
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(account);
}

Task<HttpResponsePtr> AccountController::lock(HttpRequestPtr req, long id) {
  Account account;
  try {
    account = co_await AccountService::setLocked(dcsv::currentAccount(req).id,
                                                 id, true);
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(account);
}

Task<HttpResponsePtr> AccountController::unlock(HttpRequestPtr req, long id) {
  Account account;
  try {
    account = co_await AccountService::setLocked(dcsv::currentAccount(req).id,
                                                 id, false);
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return dcsv::modelResponse(account);
}
