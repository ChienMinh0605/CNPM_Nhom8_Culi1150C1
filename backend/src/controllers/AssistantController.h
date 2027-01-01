#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US26 – Đánh giá câu trả lời của trợ lý và xem lại câu hỏi của khách (FR54).
// Khách hỏi ở PublicController::ask.
class AssistantController : public drogon::HttpController<AssistantController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(AssistantController::feedback,
                "/api/v1/public/questions/{1}/feedback", drogon::Post);
  ADD_METHOD_TO(AssistantController::list, "/api/v1/assistant/questions",
                drogon::Get, "dcsv::ContentStaff");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> feedback(drogon::HttpRequestPtr req,
                                                 std::string id);
  drogon::Task<drogon::HttpResponsePtr> list(drogon::HttpRequestPtr req);
};
