#include "controllers/TimeSlotController.h"

#include "services/TicketOrderService.h"
#include "services/TimeSlotService.h"
#include "utils/ApiResponse.h"
#include "utils/DateTime.h"

using dcsv::ClosedDay;
using dcsv::makeError;
using dcsv::OrderError;
using dcsv::TimeSlot;
using dcsv::TimeSlotService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

// Body sai dạng JSON thì coi như rỗng để Model báo không hợp lệ.
Json::Value bodyOf(const HttpRequestPtr &req) {
  const auto body = req->getJsonObject();
  return body ? *body : Json::Value();
}

HttpResponsePtr badSlot() {
  return makeError(drogon::k400BadRequest, "INVALID_INPUT",
                   "Giờ dạng HH:MM, giờ bắt đầu phải trước giờ kết thúc và "
                   "sức chứa phải lớn hơn 0");
}

HttpResponsePtr badDate() {
  return makeError(drogon::k400BadRequest, "INVALID_INPUT",
                   "Ngày phải có dạng YYYY-MM-DD");
}

HttpResponsePtr timeSlotError(const OrderError &e) {
  const auto status =
      (e.code == "TIME_SLOT_OVERLAP" || e.code == "TIME_SLOT_IN_USE")
          ? drogon::k409Conflict
      : e.code == "NOT_FOUND" ? drogon::k404NotFound
                              : drogon::k400BadRequest;
  return makeError(status, e.code, e.what());
}

HttpResponsePtr noContent() {
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  return resp;
}

}  // namespace

Task<HttpResponsePtr> TimeSlotController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TimeSlotService::listAll());
}

Task<HttpResponsePtr> TimeSlotController::create(HttpRequestPtr req) {
  const auto input = TimeSlot::fromJson(bodyOf(req));
  if (!input) co_return badSlot();
  TimeSlot created;
  try {
    created = co_await TimeSlotService::create(*input);
  } catch (const OrderError &e) {
    co_return timeSlotError(e);
  }
  co_return dcsv::modelResponse(created, drogon::k201Created);
}

Task<HttpResponsePtr> TimeSlotController::update(HttpRequestPtr req, long id) {
  const auto input = TimeSlot::fromJson(bodyOf(req));
  if (!input) co_return badSlot();
  TimeSlot updated;
  try {
    updated = co_await TimeSlotService::update(id, *input);
  } catch (const OrderError &e) {
    co_return timeSlotError(e);
  }
  co_return dcsv::modelResponse(updated);
}

Task<HttpResponsePtr> TimeSlotController::remove(HttpRequestPtr, long id) {
  try {
    co_await TimeSlotService::remove(id);
  } catch (const OrderError &e) {
    co_return timeSlotError(e);
  }
  co_return noContent();
}

Task<HttpResponsePtr> TimeSlotController::listClosedDays(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TimeSlotService::listClosedDays());
}

Task<HttpResponsePtr> TimeSlotController::saveClosedDay(HttpRequestPtr req) {
  const auto input = ClosedDay::fromJson(bodyOf(req));
  if (!input) co_return badDate();
  const ClosedDay saved = co_await TimeSlotService::saveClosedDay(*input);
  co_return dcsv::modelResponse(saved, drogon::k201Created);
}

Task<HttpResponsePtr> TimeSlotController::removeClosedDay(HttpRequestPtr,
                                                          std::string date) {
  if (!dcsv::isValidDate(date)) co_return badDate();
  try {
    co_await TimeSlotService::removeClosedDay(std::move(date));
  } catch (const OrderError &e) {
    co_return timeSlotError(e);
  }
  co_return noContent();
}
