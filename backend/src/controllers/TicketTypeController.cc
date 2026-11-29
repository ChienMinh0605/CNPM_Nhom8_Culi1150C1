#include "controllers/TicketTypeController.h"

#include "services/TicketOrderService.h"
#include "services/TicketTypeService.h"
#include "utils/ApiResponse.h"

using dcsv::makeError;
using dcsv::OrderError;
using dcsv::TicketType;
using dcsv::TicketTypeService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

// Body sai dạng JSON thì coi như rỗng để Model báo không hợp lệ.
std::optional<TicketType> readType(const HttpRequestPtr &req) {
  const auto body = req->getJsonObject();
  return TicketType::fromJson(body ? *body : Json::Value());
}

HttpResponsePtr badRequest() {
  return makeError(drogon::k400BadRequest, "INVALID_INPUT",
                   "Cần có tên, đối tượng áp dụng và giá vé là số nguyên "
                   "không âm");
}

HttpResponsePtr ticketTypeError(const OrderError &e) {
  const auto status = e.code == "TICKET_TYPE_IN_USE" ? drogon::k409Conflict
                      : e.code == "NOT_FOUND"        ? drogon::k404NotFound
                                                     : drogon::k400BadRequest;
  return makeError(status, e.code, e.what());
}

}  // namespace

Task<HttpResponsePtr> TicketTypeController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TicketTypeService::listAll());
}

Task<HttpResponsePtr> TicketTypeController::create(HttpRequestPtr req) {
  const auto input = readType(req);
  if (!input) co_return badRequest();
  const TicketType created = co_await TicketTypeService::create(*input);
  co_return dcsv::modelResponse(created, drogon::k201Created);
}

Task<HttpResponsePtr> TicketTypeController::update(HttpRequestPtr req, long id) {
  const auto input = readType(req);
  if (!input) co_return badRequest();
  TicketType updated;
  try {
    updated = co_await TicketTypeService::update(id, *input);
  } catch (const OrderError &e) {
    co_return ticketTypeError(e);
  }
  co_return dcsv::modelResponse(updated);
}

Task<HttpResponsePtr> TicketTypeController::remove(HttpRequestPtr, long id) {
  try {
    co_await TicketTypeService::remove(id);
  } catch (const OrderError &e) {
    co_return ticketTypeError(e);
  }
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}
