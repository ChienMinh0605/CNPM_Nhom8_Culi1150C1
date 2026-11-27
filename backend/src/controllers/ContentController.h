#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

#include <string>

// US08–US10 – Biên tập và duyệt nội dung (FR17–FR24). Viết bài, gửi duyệt,
// nội dung của tôi: Biên tập viên; chờ duyệt, duyệt, từ chối, gỡ: Quản lý.
// {type} hiện chỉ nhận "artifact" (giai đoạn 4 thêm "exhibition", FR27).
class ContentController : public drogon::HttpController<ContentController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(ContentController::saveDescription,
                "/api/v1/artifacts/{1}/public-description", drogon::Put,
                "dcsv::EditorOnly");
  ADD_METHOD_TO(ContentController::mine, "/api/v1/contents/mine", drogon::Get,
                "dcsv::EditorOnly");
  ADD_METHOD_TO(ContentController::pending, "/api/v1/contents/pending",
                drogon::Get, "dcsv::ManagerOnly");
  ADD_METHOD_TO(ContentController::submit, "/api/v1/contents/{1}/{2}/submit",
                drogon::Post, "dcsv::EditorOnly");
  ADD_METHOD_TO(ContentController::approve, "/api/v1/contents/{1}/{2}/approve",
                drogon::Post, "dcsv::ManagerOnly");
  ADD_METHOD_TO(ContentController::reject, "/api/v1/contents/{1}/{2}/reject",
                drogon::Post, "dcsv::ManagerOnly");
  ADD_METHOD_TO(ContentController::unpublish,
                "/api/v1/contents/{1}/{2}/unpublish", drogon::Post,
                "dcsv::ManagerOnly");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> saveDescription(
      drogon::HttpRequestPtr req, long id);
  drogon::Task<drogon::HttpResponsePtr> mine(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> pending(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> submit(drogon::HttpRequestPtr req,
                                               std::string type, long id);
  drogon::Task<drogon::HttpResponsePtr> approve(drogon::HttpRequestPtr req,
                                                std::string type, long id);
  drogon::Task<drogon::HttpResponsePtr> reject(drogon::HttpRequestPtr req,
                                               std::string type, long id);
  drogon::Task<drogon::HttpResponsePtr> unpublish(drogon::HttpRequestPtr req,
                                                  std::string type, long id);
};
