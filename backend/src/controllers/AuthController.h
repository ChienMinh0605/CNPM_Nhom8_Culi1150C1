#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US01 – Đăng nhập và đăng xuất (FR01–FR03), US04 – Đăng ký Thành viên (FR08).
class AuthController : public drogon::HttpController<AuthController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(AuthController::login, "/api/v1/auth/login", drogon::Post);
  ADD_METHOD_TO(AuthController::registerMember, "/api/v1/auth/register",
                drogon::Post);
  ADD_METHOD_TO(AuthController::logout, "/api/v1/auth/logout", drogon::Post,
                "dcsv::LoggedIn");
  // Giao diện gọi khi mở lại trang để biết token đã lưu còn dùng được không.
  ADD_METHOD_TO(AuthController::me, "/api/v1/auth/me", drogon::Get,
                "dcsv::LoggedIn");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> login(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> registerMember(
      drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> logout(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> me(drogon::HttpRequestPtr req);
};
