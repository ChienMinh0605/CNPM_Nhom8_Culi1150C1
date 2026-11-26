#include "controllers/TimeSlotController.h"

#include "repositories/TimeSlotRepository.h"
#include "utils/ApiResponse.h"
#include "utils/DateTime.h"
#include "utils/DbError.h"

using dcsv::ClosedDay;
using dcsv::makeError;
using dcsv::TimeSlot;
using dcsv::TimeSlotRepository;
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

HttpResponsePtr overlap() {
  return makeError(drogon::k409Conflict, "TIME_SLOT_OVERLAP",
                   "Khung giờ chồng với khung giờ đã có");
}

HttpResponsePtr notFound(const char *what) {
  return makeError(drogon::k404NotFound, "NOT_FOUND",
                   std::string("Không tìm thấy ") + what);
}

HttpResponsePtr noContent() {
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  return resp;
}

}  // namespace

Task<HttpResponsePtr> TimeSlotController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TimeSlotRepository::findAll());
}

Task<HttpResponsePtr> TimeSlotController::create(HttpRequestPtr req) {
  const auto input = TimeSlot::fromJson(bodyOf(req));
  if (!input) co_return badSlot();
  TimeSlot created;
  try {
    created = co_await TimeSlotRepository::insert(*input);
  } catch (const drogon::orm::DrogonDbException &e) {
    if (dcsv::sqlState(e) != dcsv::SQL_EXCLUSION_VIOLATION) throw;
    co_return overlap();
  }
  co_return dcsv::modelResponse(created, drogon::k201Created);
}

Task<HttpResponsePtr> TimeSlotController::update(HttpRequestPtr req, long id) {
  const auto input = TimeSlot::fromJson(bodyOf(req));
  if (!input) co_return badSlot();
  std::optional<TimeSlot> updated;
  try {
    updated = co_await TimeSlotRepository::update(id, *input);
  } catch (const drogon::orm::DrogonDbException &e) {
    if (dcsv::sqlState(e) != dcsv::SQL_EXCLUSION_VIOLATION) throw;
    co_return overlap();
  }
  if (!updated) co_return notFound("khung giờ");
  co_return dcsv::modelResponse(*updated);
}

Task<HttpResponsePtr> TimeSlotController::remove(HttpRequestPtr, long id) {
  bool removed = false;
  try {
    removed = co_await TimeSlotRepository::remove(id);
  } catch (const drogon::orm::DrogonDbException &e) {
    // Bảng đơn vé (Sprint 2) tham chiếu khung giờ nên CSDL tự chặn.
    if (dcsv::sqlState(e) != dcsv::SQL_FOREIGN_KEY_VIOLATION) throw;
    co_return makeError(drogon::k409Conflict, "TIME_SLOT_IN_USE",
                        "Khung giờ đã có đơn vé, không xóa được");
  }
  co_return removed ? noContent() : notFound("khung giờ");
}

Task<HttpResponsePtr> TimeSlotController::listClosedDays(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TimeSlotRepository::findClosedDays());
}

Task<HttpResponsePtr> TimeSlotController::saveClosedDay(HttpRequestPtr req) {
  const auto input = ClosedDay::fromJson(bodyOf(req));
  if (!input) co_return badDate();
  const ClosedDay saved = co_await TimeSlotRepository::saveClosedDay(*input);
  co_return dcsv::modelResponse(saved, drogon::k201Created);
}

Task<HttpResponsePtr> TimeSlotController::removeClosedDay(HttpRequestPtr,
                                                          std::string date) {
  if (!dcsv::isValidDate(date)) co_return badDate();
  // Không đặt co_await trong toán tử ?: — bản GCC trong image sinh mã làm sập
  // máy chủ.
  const bool removed = co_await TimeSlotRepository::removeClosedDay(date);
  co_return removed ? noContent() : notFound("ngày đóng cửa");
}
