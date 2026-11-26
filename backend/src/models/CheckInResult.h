#pragma once

#include <json/json.h>

#include <optional>
#include <string>

#include "models/TicketOrder.h"

namespace dcsv {

// Kết quả soát vé (FR44; CD02): Hợp lệ hoặc Không hợp lệ kèm lý do, và đơn
// để Nhân viên quầy vé thấy số khách theo loại vé.
struct CheckInResult {
  bool valid = false;
  std::string reason;  // rỗng khi hợp lệ
  std::optional<TicketOrder> order;  // không có khi mã vé không tồn tại

  // { valid, reason, order }; order là null khi không có đơn.
  Json::Value toJson() const;
};

}  // namespace dcsv
