#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US02 – Quên mật khẩu (FR04), ai cũng gọi được.
class PasswordResetController
    : public drogon::HttpController<PasswordResetController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(PasswordResetController::forgot, "/api/v1/auth/forgot-password",
                drogon::Post);
  ADD_METHOD_TO(PasswordResetController::reset, "/api/v1/auth/reset-password",
                drogon::Post);
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> forgot(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> reset(drogon::HttpRequestPtr req);
};
