#pragma once

#include <drogon/utils/coroutine.h>

#include <string>
#include <vector>

#include "models/TimeSlot.h"
#include "services/TicketOrderService.h"

namespace dcsv {

// US18 – Thiết lập khung giờ, sức chứa và ngày đóng cửa (FR36, FR37).
// Lỗi ném OrderError (NOT_FOUND, TIME_SLOT_OVERLAP, TIME_SLOT_IN_USE).
class TimeSlotService {
 public:
  static drogon::Task<std::vector<TimeSlot>> listAll();
  // Ném TIME_SLOT_OVERLAP nếu chồng với khung giờ đã có.
  static drogon::Task<TimeSlot> create(TimeSlot slot);
  static drogon::Task<TimeSlot> update(long id, TimeSlot slot);
  // Ném TIME_SLOT_IN_USE nếu khung giờ đã có đơn vé.
  static drogon::Task<> remove(long id);

  static drogon::Task<std::vector<ClosedDay>> listClosedDays();
  static drogon::Task<ClosedDay> saveClosedDay(ClosedDay day);
  static drogon::Task<> removeClosedDay(std::string date);
};

}  // namespace dcsv
