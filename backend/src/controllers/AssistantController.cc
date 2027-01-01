#include "controllers/AssistantController.h"

#include "controllers/AccountErrors.h"
#include "services/AssistantService.h"

using dcsv::AssistantService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

Task<HttpResponsePtr> AssistantController::feedback(HttpRequestPtr req,
                                                    std::string id) {
  const auto body = req->getJsonObject();
  if (!body || !body->isObject() || !(*body)["helpful"].isBool()) {
    co_return dcsv::invalidInput("helpful phải là true hoặc false");
  }
  const bool helpful = (*body)["helpful"].asBool();
  const bool found = co_await AssistantService::rate(id, helpful);
  if (!found) {
    co_return dcsv::makeError(drogon::k404NotFound, "NOT_FOUND",
                              "Không tìm thấy câu hỏi");
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}

Task<HttpResponsePtr> AssistantController::list(HttpRequestPtr req) {
  const std::string filter = req->getParameter("filter");
  if (!filter.empty() && filter != "unanswered" && filter != "unhelpful") {
    co_return dcsv::invalidInput("filter phải là unanswered hoặc unhelpful");
  }
  co_return dcsv::listResponse(co_await AssistantService::questions(filter));
}
