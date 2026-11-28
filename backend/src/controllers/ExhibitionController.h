#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US11 – Tạo trang triển lãm (FR25–FR27). Tạo, sửa, xóa, ảnh bìa: Biên tập
// viên; xem danh sách, chi tiết và ảnh bìa: Quản lý và Biên tập viên (của
// mình). Gửi duyệt và duyệt ở ContentController với type "exhibition".
class ExhibitionController : public drogon::HttpController<ExhibitionController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(ExhibitionController::list, "/api/v1/exhibitions", drogon::Get,
                "dcsv::ReviewStaff");
  ADD_METHOD_TO(ExhibitionController::create, "/api/v1/exhibitions",
                drogon::Post, "dcsv::EditorOnly");
  ADD_METHOD_TO(ExhibitionController::detail, "/api/v1/exhibitions/{1}",
                drogon::Get, "dcsv::ReviewStaff");
  ADD_METHOD_TO(ExhibitionController::update, "/api/v1/exhibitions/{1}",
                drogon::Put, "dcsv::EditorOnly");
  ADD_METHOD_TO(ExhibitionController::remove, "/api/v1/exhibitions/{1}",
                drogon::Delete, "dcsv::EditorOnly");
  ADD_METHOD_TO(ExhibitionController::setCover, "/api/v1/exhibitions/{1}/cover",
                drogon::Put, "dcsv::EditorOnly");
  ADD_METHOD_TO(ExhibitionController::cover, "/api/v1/exhibitions/{1}/cover",
                drogon::Get, "dcsv::ReviewStaff");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> list(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> create(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> detail(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> update(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> remove(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> setCover(drogon::HttpRequestPtr req,
                                                 long id);
  drogon::Task<drogon::HttpResponsePtr> cover(drogon::HttpRequestPtr req,
                                              long id);
};
