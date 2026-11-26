#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US05 – Quản lý hồ sơ hiện vật (FR09–FR12). Xem: Quản lý, Chuyên viên sưu
// tập, Biên tập viên (Biên tập viên không thấy thông tin nội bộ); tạo, sửa,
// xóa: Chuyên viên sưu tập.
class ArtifactController : public drogon::HttpController<ArtifactController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(ArtifactController::list, "/api/v1/artifacts", drogon::Get,
                "dcsv::ContentStaff");
  ADD_METHOD_TO(ArtifactController::create, "/api/v1/artifacts", drogon::Post,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(ArtifactController::detail, "/api/v1/artifacts/{1}",
                drogon::Get, "dcsv::ContentStaff");
  ADD_METHOD_TO(ArtifactController::update, "/api/v1/artifacts/{1}",
                drogon::Put, "dcsv::CuratorOnly");
  ADD_METHOD_TO(ArtifactController::remove, "/api/v1/artifacts/{1}",
                drogon::Delete, "dcsv::CuratorOnly");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> list(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> create(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> detail(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> update(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> remove(drogon::HttpRequestPtr req,
                                               long id);
};
