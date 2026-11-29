#pragma once

#include <json/json.h>

#include <string>

#include "models/TicketOrder.h"

namespace dcsv {

// Trang kết quả sau khi VNPay chuyển khách về (FR40): đơn kèm mã phản hồi
// của VNPay ("00" là thành công).
struct PaymentResult {
  TicketOrder order;
  std::string responseCode;

  // Các trường của đơn (xem TicketOrder::toJson) cộng thêm responseCode.
  Json::Value toJson() const;
};

// Câu trả lời cho IPN của VNPay, theo quy ước của VNPay: RspCode "00" thành
// công, "01" không có đơn, "02" đã xác nhận, "04" sai số tiền, "97" sai chữ ký.
struct IpnReply {
  std::string rspCode;
  std::string message;

  // { RspCode, Message }
  Json::Value toJson() const;
};

}  // namespace dcsv
