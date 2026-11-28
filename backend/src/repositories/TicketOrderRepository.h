#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "models/TicketOrder.h"
#include "models/TimeSlot.h"

namespace dcsv {

// Bảng ticket_orders và order_items (FR38–FR41).
// Các hàm nhận db để chạy được trong cùng một giao dịch.
class TicketOrderRepository {
 public:
  // Ngày có nằm trong 30 ngày tới không (theo giờ Việt Nam) và có phải ngày
  // đóng cửa không.
  static drogon::Task<DayStatus> dayStatus(drogon::orm::DbClientPtr db,
                                           std::string date);

  // Các khung giờ còn bán được của ngày, kèm số chỗ còn lại. Khung giờ đã qua
  // của hôm nay không có trong danh sách.
  static drogon::Task<std::vector<SlotAvailability>> findSlots(
      drogon::orm::DbClientPtr db, std::string date);

  // Khóa dòng khung giờ tới hết giao dịch để hai người mua cùng lúc phải xếp
  // hàng (NFR07), rồi trả số chỗ còn lại; -1 nếu khung giờ không bán được
  // cho ngày này.
  static drogon::Task<int> lockSlotAndCountRemaining(drogon::orm::DbClientPtr db,
                                                     long slotId,
                                                     std::string date);

  // Điền giá hiện tại (unitPrice) cho các dòng vé thuộc loại vé đang bán và
  // khóa giá của chúng tới hết giao dịch. Loại vé không có hoặc đã tắt thì
  // bị bỏ khỏi kết quả.
  static drogon::Task<std::vector<OrderLine>> priceLines(
      drogon::orm::DbClientPtr db, std::vector<OrderLine> lines);

  // Lưu đơn Chờ thanh toán của Thành viên memberId, giữ chỗ holdMinutes
  // phút. paymentUrl để trống.
  static drogon::Task<CreatedOrder> insert(drogon::orm::DbClientPtr db,
                                           long memberId, std::string date,
                                           long slotId,
                                           int totalAmount,
                                           std::vector<OrderLine> lines,
                                           int holdMinutes);

  // nullopt nếu không có đơn này.
  static drogon::Task<std::optional<TicketOrder>> findByCode(
      drogon::orm::DbClientPtr db, std::string code);

  // Đơn của Thành viên memberId, ngày tham quan mới nhất trước (FR42).
  static drogon::Task<std::vector<TicketOrder>> findByMember(
      drogon::orm::DbClientPtr db, long memberId);

  // { email, họ tên } của Thành viên đặt đơn code, để gửi email vé (FR40).
  static drogon::Task<std::optional<std::pair<std::string, std::string>>>
  findMemberContact(drogon::orm::DbClientPtr db, std::string code);

  // Chuyển đơn sang Đã thanh toán nếu còn Chờ thanh toán và chưa hết giữ chỗ.
  // Trả false nếu không đổi được.
  static drogon::Task<bool> markPaid(drogon::orm::DbClientPtr db,
                                     std::string code);

  // Soát vé: chuyển đơn Đã thanh toán của hôm nay (giờ Việt Nam) sang Đã sử
  // dụng và ghi giờ vào (FR45). Trả false nếu không đổi được.
  static drogon::Task<bool> markUsed(drogon::orm::DbClientPtr db,
                                     std::string code);

  // Hủy các đơn Chờ thanh toán đã hết giữ chỗ (FR41). Trả số đơn đã hủy.
  static drogon::Task<int> cancelExpired(drogon::orm::DbClientPtr db);
};

}  // namespace dcsv
