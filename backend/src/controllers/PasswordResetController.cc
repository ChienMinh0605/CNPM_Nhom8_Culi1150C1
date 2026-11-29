#include "controllers/PasswordResetController.h"

#include "controllers/AccountErrors.h"
#include "services/PasswordResetService.h"

using dcsv::AccountError;
using dcsv::PasswordResetService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

Json::Value bodyOf(const HttpRequestPtr &req) {
  const auto body = req->getJsonObject();
  return body ? *body : Json::Value();
}

HttpResponsePtr message(const std::string &text) {
  Json::Value body;
  body["message"] = text;
  return HttpResponse::newHttpJsonResponse(body);
}

}  // namespace

Task<HttpResponsePtr> PasswordResetController::forgot(HttpRequestPtr req) {
  std::string error;
  auto request = dcsv::ForgotPasswordRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  co_await PasswordResetService::requestReset(std::move(*request));
  co_return message(
      "Nếu email này có tài khoản, chúng tôi đã gửi liên kết đặt lại mật khẩu.");
}

Task<HttpResponsePtr> PasswordResetController::reset(HttpRequestPtr req) {
  std::string error;
  auto request = dcsv::ResetPasswordRequest::fromJson(bodyOf(req), &error);
  if (!request) co_return dcsv::invalidInput(error);
  try {
    co_await PasswordResetService::resetPassword(std::move(*request));
  } catch (const AccountError &e) {
    co_return dcsv::accountErrorResponse(e);
  }
  co_return message("Đã đặt mật khẩu mới. Hãy đăng nhập lại.");
}
