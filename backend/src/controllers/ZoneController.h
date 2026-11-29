#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US07 – Quản lý khu trưng bày (FR16). Xem: Quản lý, Chuyên viên sưu tập,
// Biên tập viên; sửa, xóa, đổi ảnh bìa: Chuyên viên sưu tập. Ảnh bìa xem
// công khai.
class ZoneController : public drogon::HttpController<ZoneController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(ZoneController::list, "/api/v1/zones", drogon::Get,
                "dcsv::ContentStaff");
  ADD_METHOD_TO(ZoneController::update, "/api/v1/zones/{1}", drogon::Put,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(ZoneController::remove, "/api/v1/zones/{1}", drogon::Delete,
                "dcsv::CuratorOnly");
  ADD_METHOD_TO(ZoneController::setCover, "/api/v1/zones/{1}/cover",
                drogon::Put, "dcsv::CuratorOnly");
  ADD_METHOD_TO(ZoneController::cover, "/api/v1/public/zones/{1}/cover",
                drogon::Get);
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> list(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> update(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> remove(drogon::HttpRequestPtr req,
                                               long id);
  drogon::Task<drogon::HttpResponsePtr> setCover(drogon::HttpRequestPtr req,
                                                 long id);
  drogon::Task<drogon::HttpResponsePtr> cover(drogon::HttpRequestPtr req,
                                              long id);
};
