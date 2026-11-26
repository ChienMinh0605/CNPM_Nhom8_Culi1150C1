#include "controllers/TicketTypeController.h"

#include "repositories/TicketTypeRepository.h"
#include "utils/ApiResponse.h"
#include "utils/DbError.h"

using dcsv::makeError;
using dcsv::TicketType;
using dcsv::TicketTypeRepository;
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

HttpResponsePtr notFound() {
  return makeError(drogon::k404NotFound, "NOT_FOUND",
                   "Không tìm thấy loại vé");
}

}  // namespace

Task<HttpResponsePtr> TicketTypeController::list(HttpRequestPtr) {
  co_return dcsv::listResponse(co_await TicketTypeRepository::findAll());
}

Task<HttpResponsePtr> TicketTypeController::create(HttpRequestPtr req) {
  const auto input = readType(req);
  if (!input) co_return badRequest();
  const TicketType created = co_await TicketTypeRepository::insert(*input);
  co_return dcsv::modelResponse(created, drogon::k201Created);
}

Task<HttpResponsePtr> TicketTypeController::update(HttpRequestPtr req, long id) {
  const auto input = readType(req);
  if (!input) co_return badRequest();
  const auto updated = co_await TicketTypeRepository::update(id, *input);
  if (!updated) co_return notFound();
  co_return dcsv::modelResponse(*updated);
}

Task<HttpResponsePtr> TicketTypeController::remove(HttpRequestPtr, long id) {
  bool removed = false;
  try {
    removed = co_await TicketTypeRepository::remove(id);
  } catch (const drogon::orm::DrogonDbException &e) {
    // Bảng dòng đơn vé (Sprint 2) tham chiếu loại vé nên CSDL tự chặn (FR35).
    if (dcsv::sqlState(e) != dcsv::SQL_FOREIGN_KEY_VIOLATION) throw;
    co_return makeError(drogon::k409Conflict, "TICKET_TYPE_IN_USE",
                        "Loại vé đã có người mua, chỉ có thể tắt");
  }
  if (!removed) co_return notFound();
  auto resp = HttpResponse::newHttpResponse();
  resp->setStatusCode(drogon::k204NoContent);
  co_return resp;
}
