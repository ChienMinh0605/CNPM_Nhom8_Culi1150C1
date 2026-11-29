#include "services/TimeSlotService.h"

#include <drogon/orm/Exception.h>

#include <optional>
#include <utility>

#include "repositories/TimeSlotRepository.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

const char *TIME_SLOT_NOT_FOUND = "Không tìm thấy khung giờ";
const char *TIME_SLOT_OVERLAP_MSG = "Khung giờ chồng với khung giờ đã có";

}  // namespace

drogon::Task<std::vector<TimeSlot>> TimeSlotService::listAll() {
  co_return co_await TimeSlotRepository::findAll();
}

drogon::Task<TimeSlot> TimeSlotService::create(TimeSlot slot) {
  TimeSlot created;
  try {
    created = co_await TimeSlotRepository::insert(std::move(slot));
  } catch (const drogon::orm::DrogonDbException &e) {
    if (sqlState(e) != SQL_EXCLUSION_VIOLATION) throw;
    throw OrderError("TIME_SLOT_OVERLAP", TIME_SLOT_OVERLAP_MSG);
  }
  co_return created;
}

drogon::Task<TimeSlot> TimeSlotService::update(long id, TimeSlot slot) {
  std::optional<TimeSlot> updated;
  try {
    updated = co_await TimeSlotRepository::update(id, std::move(slot));
  } catch (const drogon::orm::DrogonDbException &e) {
    if (sqlState(e) != SQL_EXCLUSION_VIOLATION) throw;
    throw OrderError("TIME_SLOT_OVERLAP", TIME_SLOT_OVERLAP_MSG);
  }
  if (!updated) throw OrderError("NOT_FOUND", TIME_SLOT_NOT_FOUND);
  co_return *updated;
}

drogon::Task<> TimeSlotService::remove(long id) {
  bool removed = false;
  try {
    removed = co_await TimeSlotRepository::remove(id);
  } catch (const drogon::orm::DrogonDbException &e) {
    // Bảng đơn vé (Sprint 2) tham chiếu khung giờ nên CSDL tự chặn.
    if (sqlState(e) != SQL_FOREIGN_KEY_VIOLATION) throw;
    throw OrderError("TIME_SLOT_IN_USE",
                     "Khung giờ đã có đơn vé, không xóa được");
  }
  if (!removed) throw OrderError("NOT_FOUND", TIME_SLOT_NOT_FOUND);
}

drogon::Task<std::vector<ClosedDay>> TimeSlotService::listClosedDays() {
  co_return co_await TimeSlotRepository::findClosedDays();
}

drogon::Task<ClosedDay> TimeSlotService::saveClosedDay(ClosedDay day) {
  co_return co_await TimeSlotRepository::saveClosedDay(std::move(day));
}

drogon::Task<> TimeSlotService::removeClosedDay(std::string date) {
  const bool removed =
      co_await TimeSlotRepository::removeClosedDay(std::move(date));
  if (!removed) throw OrderError("NOT_FOUND", "Không tìm thấy ngày đóng cửa");
}

}  // namespace dcsv
