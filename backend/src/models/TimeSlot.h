#pragma once

#include <json/json.h>

#include <optional>
#include <string>
#include <vector>

namespace dcsv {

// Khung giờ tham quan, áp dụng cho mọi ngày mở cửa (FR36; Hình 10).
struct TimeSlot {
  long id = 0;
  std::string startTime;  // HH:MM
  std::string endTime;    // HH:MM
  int capacity = 0;

  // { id, startTime, endTime, capacity }
  Json::Value toJson() const;

  // Giờ dạng HH:MM, bắt đầu trước kết thúc, sức chứa > 0. nullopt nếu sai.
  // Chồng khung giờ khác thì CSDL chặn (ràng buộc EXCLUDE).
  static std::optional<TimeSlot> fromJson(const Json::Value &body);
};

// Ngày đóng cửa, không bán vé (FR37; Hình 10).
struct ClosedDay {
  std::string date;  // YYYY-MM-DD
  std::string reason;

  // { date, reason }
  Json::Value toJson() const;

  // date bắt buộc, đúng dạng; reason không bắt buộc. nullopt nếu sai.
  static std::optional<ClosedDay> fromJson(const Json::Value &body);
};

// Khung giờ kèm số chỗ còn lại của một ngày, cho trang mua vé (FR38).
struct SlotAvailability {
  TimeSlot slot;
  int remaining = 0;

  // { id, startTime, endTime, capacity, remaining }
  Json::Value toJson() const;
};

// Một ngày có bán vé được không: trong 30 ngày tới (inRange) và không đóng
// cửa (FR37, FR38).
struct DayStatus {
  bool inRange = false;
  bool closed = false;
  std::string reason;  // lý do đóng cửa
};

// Kết quả xem chỗ trống của một ngày. Ngày đóng cửa thì slots rỗng.
struct DayAvailability {
  std::string date;
  bool closed = false;
  std::string reason;
  std::vector<SlotAvailability> slots;

  // { date, closed, reason, slots: [...] }
  Json::Value toJson() const;
};

}  // namespace dcsv
