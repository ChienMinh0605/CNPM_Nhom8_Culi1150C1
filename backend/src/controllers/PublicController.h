#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

#include <string>

// US12–US16 – Cổng công khai (FR28–FR33), ai cũng gọi được. Chỉ trả nội
// dung Đã xuất bản; còn lại 404 (NFR04). Ảnh bìa khu ở ZoneController.
class PublicController : public drogon::HttpController<PublicController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(PublicController::home, "/api/v1/public/home", drogon::Get);
  ADD_METHOD_TO(PublicController::visitInfo, "/api/v1/public/visit-info",
                drogon::Get);
  ADD_METHOD_TO(PublicController::zones, "/api/v1/public/zones", drogon::Get);
  ADD_METHOD_TO(PublicController::artifacts, "/api/v1/public/artifacts",
                drogon::Get);
  ADD_METHOD_TO(PublicController::artifact, "/api/v1/public/artifacts/{1}",
                drogon::Get);
  // US23 – Dòng thời gian (FR47).
  ADD_METHOD_TO(PublicController::timeline, "/api/v1/public/timeline",
                drogon::Get);
  // US26 – Trợ lý hỏi đáp (FR51, FR52).
  ADD_METHOD_TO(PublicController::ask, "/api/v1/public/questions",
                drogon::Post);
  ADD_METHOD_TO(PublicController::mediaFile, "/api/v1/public/media/{1}/file",
                drogon::Get);
  ADD_METHOD_TO(PublicController::exhibitions, "/api/v1/public/exhibitions",
                drogon::Get);
  ADD_METHOD_TO(PublicController::exhibition, "/api/v1/public/exhibitions/{1}",
                drogon::Get);
  ADD_METHOD_TO(PublicController::exhibitionCover,
                "/api/v1/public/exhibitions/{1}/cover", drogon::Get);
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> home(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> visitInfo(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> zones(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> artifacts(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> artifact(drogon::HttpRequestPtr req,
                                                 std::string code);
  drogon::Task<drogon::HttpResponsePtr> timeline(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> ask(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> mediaFile(drogon::HttpRequestPtr req,
                                                  long id);
  drogon::Task<drogon::HttpResponsePtr> exhibitions(drogon::HttpRequestPtr req);
  drogon::Task<drogon::HttpResponsePtr> exhibition(drogon::HttpRequestPtr req,
                                                   long id);
  drogon::Task<drogon::HttpResponsePtr> exhibitionCover(
      drogon::HttpRequestPtr req, long id);
};
