#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US03 – Quản lý tài khoản nhân viên và vai trò (FR05, FR06). Chỉ Quản trị
// viên. Quản lý tài khoản Thành viên thuộc phần Phát triển sau (ma trận phân
// quyền, mục 4.3), nên các API này chỉ đụng tới tài khoản nhân viên.
class AccountController : public drogon::HttpController<AccountController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(AccountController::list, "/api/v1/accounts", drogon::Get,
                "dcsv::AdminOnly");
  ADD_METHOD_TO(AccountController::create, "/api/v1/accounts", drogon::Post,
                "dcsv::AdminOnly");
  ADD_METHOD_TO(AccountController::update, "/api/v1/accounts/{1}", drogon::Put,
                "dcsv::AdminOnly");
  ADD_METHOD_TO(AccountController::lock, "/api/v1/accounts/{1}/lock",
                drogon::Post, "dcsv::AdminOnly");
  ADD_METHOD_TO(AccountController::unlock, "/api/v1/accounts/{1}/unlock",
                drogon::Post, "dcsv::AdminOnly");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> list(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> create(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> update(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> lock(drogon::HttpRequestPtr req,
                                             long id);
  drogon::Task<drogon::HttpResponsePtr> unlock(drogon::HttpRequestPtr req,
                                               long id);
};
