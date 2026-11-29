#pragma once

#include <drogon/utils/coroutine.h>

#include <stdexcept>
#include <string>

#include "integrations/EmailSender.h"
#include "integrations/PaymentGateway.h"
#include "models/PaymentResult.h"
#include "models/TicketOrder.h"
#include "models/TimeSlot.h"
#include "utils/VnpaySignature.h"

namespace dcsv {

// Lý do không xem được chỗ hoặc không tạo được đơn. code là mã lỗi trả cho
// giao diện: DATE_OUT_OF_RANGE, CLOSED_DAY, SLOT_UNAVAILABLE,
// TICKET_TYPE_UNAVAILABLE, SOLD_OUT, INVALID_SIGNATURE, NOT_FOUND.
struct OrderError : std::runtime_error {
  OrderError(std::string errorCode, const std::string &message)
      : std::runtime_error(message), code(std::move(errorCode)) {}
  std::string code;
};

// US19 – Mua vé online: quy tắc chọn ngày, giữ chỗ và tính tiền (FR38, FR39).
// Tiêm PaymentGateway và EmailSender theo quan hệ Tập hợp (Aggregation).
class TicketOrderService {
 public:
  static constexpr int HOLD_MINUTES = 15;

  TicketOrderService(const PaymentGateway &paymentGateway,
                     const EmailSender &emailSender)
      : paymentGateway_(paymentGateway), emailSender_(emailSender) {}

  static const TicketOrderService &defaultInstance();

  drogon::Task<DayAvailability> availabilityCoro(std::string date) const;
  drogon::Task<CreatedOrder> createOrderCoro(CreateOrderRequest request,
                                             std::string clientIp) const;
  drogon::Task<IpnReply> confirmPaymentCoro(VnpayParams params) const;
  drogon::Task<PaymentResult> paymentResultCoro(VnpayParams params) const;
  drogon::Task<MyOrders> myOrdersCoro(long memberId) const;
  drogon::Task<int> cancelExpiredOrdersCoro() const;

  // Ngày đóng cửa thì không có khung giờ nào.
  static drogon::Task<DayAvailability> availability(std::string date);

  // request đã được kiểm tra dạng (CreateOrderRequest::fromJson) và có
  // memberId của Thành viên đang đăng nhập. Trả đơn
  // Chờ thanh toán kèm paymentUrl để chuyển sang VNPay.
  static drogon::Task<CreatedOrder> createOrder(CreateOrderRequest request,
                                                std::string clientIp);

  // Xử lý IPN của VNPay (FR40, NFR06). Trả lời theo quy ước của VNPay.
  static drogon::Task<IpnReply> confirmPayment(VnpayParams params);

  // Trang kết quả sau khi VNPay chuyển khách về: kiểm chữ ký rồi trả đơn kèm
  // responseCode của VNPay. Không đổi trạng thái đơn, việc đó chỉ IPN làm.
  static drogon::Task<PaymentResult> paymentResult(VnpayParams params);

  // FR42 – Vé của tôi: chỉ đơn của Thành viên memberId.
  static drogon::Task<MyOrders> myOrders(long memberId);

  // Chạy định kỳ: hủy đơn quá 15 phút chưa thanh toán (FR41).
  static drogon::Task<int> cancelExpiredOrders();

 private:
  const PaymentGateway &paymentGateway_;
  const EmailSender &emailSender_;
};

}  // namespace dcsv
