#include "services/TicketTypeService.h"

#include <drogon/orm/Exception.h>

#include <optional>
#include <utility>

#include "repositories/TicketTypeRepository.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

const char *TICKET_TYPE_NOT_FOUND = "Không tìm thấy loại vé";

}  // namespace

drogon::Task<std::vector<TicketType>> TicketTypeService::listAll() {
  co_return co_await TicketTypeRepository::findAll();
}

drogon::Task<std::vector<TicketType>> TicketTypeService::listActive() {
  co_return co_await TicketTypeRepository::findActive();
}

drogon::Task<TicketType> TicketTypeService::create(TicketType type) {
  co_return co_await TicketTypeRepository::insert(std::move(type));
}

drogon::Task<TicketType> TicketTypeService::update(long id, TicketType type) {
  const auto updated =
      co_await TicketTypeRepository::update(id, std::move(type));
  if (!updated) throw OrderError("NOT_FOUND", TICKET_TYPE_NOT_FOUND);
  co_return *updated;
}

drogon::Task<> TicketTypeService::remove(long id) {
  bool removed = false;
  try {
    removed = co_await TicketTypeRepository::remove(id);
  } catch (const drogon::orm::DrogonDbException &e) {
    // Bảng dòng đơn vé (Sprint 2) tham chiếu loại vé nên CSDL tự chặn (FR35).
    if (sqlState(e) != SQL_FOREIGN_KEY_VIOLATION) throw;
    throw OrderError("TICKET_TYPE_IN_USE",
                     "Loại vé đã có người mua, chỉ có thể tắt");
  }
  if (!removed) throw OrderError("NOT_FOUND", TICKET_TYPE_NOT_FOUND);
}

}  // namespace dcsv
