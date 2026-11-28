#pragma once

#include <json/json.h>

#include <optional>
#include <string>
#include <vector>

#include "utils/Mail.h"

namespace dcsv {

// Tối đa 10 vé mỗi đơn (FR38).
inline constexpr int MAX_TICKETS_PER_ORDER = 10;

// Vòng đời đơn vé (Hình 9): Chờ thanh toán → Đã thanh toán → Đã sử dụng;
// quá hạn giữ chỗ thì Đã hủy.
enum class OrderStatus { Pending, Paid, Used, Cancelled };

// "PENDING", "PAID", "USED", "CANCELLED": giá trị lưu trong CSDL và trả cho
// giao diện.
const char *toString(OrderStatus status);
// Ném std::invalid_argument nếu không phải 4 giá trị trên.
OrderStatus orderStatusFrom(const std::string &text);

// Một dòng vé của đơn đã lưu: loại vé, số lượng, giá lúc mua (NFR08).
struct OrderItem {
  std::string ticketTypeName;
  int quantity = 0;
  int unitPrice = 0;

  // { name, quantity, unitPrice }
  Json::Value toJson() const;
};

// Đơn vé (FR39–FR45; Hình 10). Mỗi đơn một mã QR, soát một lần cho cả đoàn.
struct TicketOrder {
  std::string code;  // mã đơn, cũng là nội dung QR
  OrderStatus status = OrderStatus::Pending;
  std::string visitDate;  // YYYY-MM-DD
  std::string startTime;  // HH:MM, khung giờ đã chọn
  std::string endTime;
  int totalAmount = 0;  // VNĐ
  // Giờ vào cổng theo giờ Việt Nam, dạng 2026-11-21T09:05:00+07:00.
  std::optional<std::string> checkedInAt;
  std::string createdAt;  // giờ Việt Nam, như checkedInAt
  std::string expiresAt;  // hạn giữ chỗ khi Chờ thanh toán (FR39)
  std::vector<OrderItem> items;

  // Tổng số khách của đơn (cộng số lượng các dòng vé).
  int guestCount() const;

  // { code, status, visitDate, startTime, endTime, totalAmount, checkedInAt,
  //   createdAt, expiresAt, items: [...] }; checkedInAt là null khi chưa soát.
  Json::Value toJson() const;
};

// Danh sách "Vé của tôi" (FR42): { items: [đơn], total }.
struct MyOrders {
  std::vector<TicketOrder> items;

  Json::Value toJson() const;
};

// Email vé gửi khi thanh toán thành công (FR40): thông tin đơn và ảnh mã QR
// (nội dung là mã đơn) nhúng trong thư; ticketsUrl là trang Vé của tôi.
MailContent ticketMail(const TicketOrder &order, const std::string &toAddress,
                       const std::string &toName, const std::string &ticketsUrl);

// Một dòng vé khách chọn khi đặt; unitPrice chỉ có sau khi lấy giá từ CSDL.
struct OrderLine {
  long ticketTypeId = 0;
  int quantity = 0;
  int unitPrice = 0;

  // [{ "ticketTypeId": 1, "quantity": 2 }, ...] để truyền vào câu SQL.
  static std::string listToJson(const std::vector<OrderLine> &lines);
};

// Yêu cầu đặt vé (FR38, FR39).
struct CreateOrderRequest {
  // Thành viên đặt vé: controller gán từ tài khoản đang đăng nhập, fromJson
  // không đọc từ body.
  long memberId = 0;
  std::string visitDate;
  long timeSlotId = 0;
  std::vector<OrderLine> lines;

  int ticketCount() const;

  // visitDate dạng YYYY-MM-DD, timeSlotId là số, items gồm 1–10 vé, mỗi loại
  // vé một dòng, số lượng dương. Sai thì trả nullopt và ghi câu báo lỗi vào
  // *error. Các trường lạ khách gửi kèm bị bỏ qua.
  static std::optional<CreateOrderRequest> fromJson(const Json::Value &body,
                                                    std::string *error);
};

// Đơn vừa tạo, kèm đường dẫn sang VNPay.
struct CreatedOrder {
  std::string code;
  std::string visitDate;
  long timeSlotId = 0;
  OrderStatus status = OrderStatus::Pending;
  int totalAmount = 0;
  std::string expiresAt;  // UTC, ISO 8601
  std::string paymentUrl;

  // { code, visitDate, timeSlotId, status, totalAmount, expiresAt, paymentUrl }
  Json::Value toJson() const;
};

}  // namespace dcsv
