#pragma once

#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <vector>

#include "models/TimeSlot.h"

namespace dcsv {

// Bảng time_slots và closed_days (FR36, FR37).
class TimeSlotRepository {
 public:
  static drogon::Task<std::vector<TimeSlot>> findAll();
  // insert và update ném lỗi EXCLUDE nếu chồng khung giờ khác. insert bỏ qua
  // slot.id và trả khung giờ kèm id mới.
  static drogon::Task<TimeSlot> insert(TimeSlot slot);
  // nullopt nếu không có khung giờ này.
  static drogon::Task<std::optional<TimeSlot>> update(long id, TimeSlot slot);
  // Trả false nếu không có khung giờ này. Ném lỗi khóa ngoại nếu đã có đơn vé.
  static drogon::Task<bool> remove(long id);

  static drogon::Task<std::vector<ClosedDay>> findClosedDays();
  // Ngày đã đánh dấu rồi thì chỉ cập nhật lý do.
  static drogon::Task<ClosedDay> saveClosedDay(ClosedDay day);
  static drogon::Task<bool> removeClosedDay(std::string date);
};

}  // namespace dcsv
