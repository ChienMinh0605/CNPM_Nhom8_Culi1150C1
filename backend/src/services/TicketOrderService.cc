#include "services/TicketOrderService.h"
#include "utils/DbCommit.h"

#include <drogon/drogon.h>

#include "integrations/Mailer.h"
#include "integrations/VnpayGateway.h"
#include "repositories/TicketOrderRepository.h"
#include "utils/Env.h"

namespace dcsv {

namespace {

// Ném lỗi nếu ngày không bán vé; trả trạng thái ngày nếu bán được hoặc đóng
// cửa (để trang mua vé hiện lý do).
drogon::Task<DayStatus> checkDay(drogon::orm::DbClientPtr db, std::string date) {
  const DayStatus day = co_await TicketOrderRepository::dayStatus(db, date);
  if (!day.inRange) {
    throw OrderError("DATE_OUT_OF_RANGE",
                     "Chỉ bán vé cho hôm nay và 30 ngày tới");
  }
  co_return day;
}

}  // namespace

const TicketOrderService &TicketOrderService::defaultInstance() {
  static const TicketOrderService instance(VnpayGateway::defaultInstance(),
                                           Mailer::defaultInstance());
  return instance;
}

drogon::Task<DayAvailability> TicketOrderService::availabilityCoro(
    std::string date) const {
  const auto db = drogon::app().getDbClient();
  const DayStatus day = co_await checkDay(db, date);
  DayAvailability result{date, day.closed, day.reason, {}};
  if (!day.closed) {
    result.slots = co_await TicketOrderRepository::findSlots(db, date);
  }
  co_return result;
}

drogon::Task<DayAvailability> TicketOrderService::availability(
    std::string date) {
  co_return co_await defaultInstance().availabilityCoro(std::move(date));
}

drogon::Task<CreatedOrder> TicketOrderService::createOrderCoro(
    CreateOrderRequest request, std::string clientIp) const {
  const std::string &date = request.visitDate;
  const long slotId = request.timeSlotId;

  // Mọi lỗi nghiệp vụ bên dưới ném ra trước khi ghi gì vào CSDL, nên giao
  // dịch kết thúc mà không để lại dữ liệu.
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const DayStatus day = co_await checkDay(tx, date);
  if (day.closed) {
    throw OrderError("CLOSED_DAY", "Bảo tàng đóng cửa ngày này");
  }
  const int remaining =
      co_await TicketOrderRepository::lockSlotAndCountRemaining(tx, slotId,
                                                                date);
  if (remaining < 0) {
    throw OrderError("SLOT_UNAVAILABLE",
                     "Khung giờ không tồn tại hoặc đã qua");
  }
  if (request.ticketCount() > remaining) {
    throw OrderError("SOLD_OUT", "Khung giờ này chỉ còn " +
                                     std::to_string(remaining) + " chỗ");
  }
  const std::vector<OrderLine> priced =
      co_await TicketOrderRepository::priceLines(tx, request.lines);
  if (priced.size() != request.lines.size()) {
    throw OrderError("TICKET_TYPE_UNAVAILABLE",
                     "Có loại vé không tồn tại hoặc đã ngừng bán");
  }
  int total = 0;
  for (const auto &line : priced) total += line.unitPrice * line.quantity;

  CreatedOrder order = co_await TicketOrderRepository::insert(
      tx, request.memberId, date, slotId, total, request.lines, HOLD_MINUTES);
  order.paymentUrl =
      paymentGateway_.createUrl(order.code, total, clientIp, HOLD_MINUTES);
  co_await commit(std::move(tx));
  co_return order;
}

drogon::Task<CreatedOrder> TicketOrderService::createOrder(
    CreateOrderRequest request, std::string clientIp) {
  co_return co_await defaultInstance().createOrderCoro(std::move(request),
                                                       std::move(clientIp));
}

namespace {

// FR40: email vé kèm ảnh mã QR cho Thành viên đặt đơn.
drogon::Task<> sendTicketMail(drogon::orm::DbClientPtr db, std::string code,
                              const EmailSender &emailSender) {
  const auto order = co_await TicketOrderRepository::findByCode(db, code);
  const auto contact = co_await TicketOrderRepository::findMemberContact(db, code);
  if (!order || !contact) co_return;
  emailSender.send(
      ticketMail(*order, contact->first, contact->second,
                 env("FRONTEND_URL", "http://localhost:5180") + "/#/ve-cua-toi"));
}

}  // namespace

drogon::Task<IpnReply> TicketOrderService::confirmPaymentCoro(
    VnpayParams params) const {
  if (!paymentGateway_.verifySignature(params)) {
    co_return IpnReply{"97", "Invalid signature"};
  }
  const auto db = drogon::app().getDbClient();
  const std::string code = params["vnp_TxnRef"];
  const std::optional<TicketOrder> order =
      co_await TicketOrderRepository::findByCode(db, code);
  if (!order) co_return IpnReply{"01", "Order not found"};
  // VNPay tính theo đơn vị nhỏ hơn đồng 100 lần.
  if (params["vnp_Amount"] !=
      std::to_string(static_cast<long long>(order->totalAmount) * 100)) {
    co_return IpnReply{"04", "Invalid amount"};
  }
  // Đơn đã thanh toán: VNPay gửi lại IPN, không làm gì thêm.
  if (order->status == OrderStatus::Paid ||
      order->status == OrderStatus::Used) {
    co_return IpnReply{"02", "Order already confirmed"};
  }
  // Thanh toán thất bại thì đơn vẫn Chờ thanh toán tới khi hết giữ chỗ.
  if (params["vnp_ResponseCode"] != "00" ||
      params["vnp_TransactionStatus"] != "00") {
    co_return IpnReply{"00", "Confirm Success"};
  }
  const bool paid = co_await TicketOrderRepository::markPaid(db, code);
  if (!paid) {
    // shortcut: khách đã bị trừ tiền nhưng đơn đã hết giữ chỗ hoặc đã hủy thì
    // chỉ ghi log để hoàn tiền tay; VNPay đóng giao dịch trước hạn giữ chỗ 2
    // phút (vnp_ExpireDate) nên chỉ xảy ra khi IPN trễ hơn 2 phút.
    LOG_ERROR << "Cần hoàn tiền: đơn " << code << " đã trả "
              << order->totalAmount << " đồng (giao dịch VNPay "
              << params["vnp_TransactionNo"] << ") nhưng đã hết giữ chỗ";
    co_return IpnReply{"02", "Order already confirmed"};
  }
  // Chỉ lần IPN chuyển đơn sang Đã thanh toán mới gửi thư, nên VNPay gửi lại
  // IPN cũng không gửi trùng. Lỗi gửi thư không làm hỏng xác nhận thanh toán.
  try {
    co_await sendTicketMail(db, code, emailSender_);
  } catch (const std::exception &e) {
    LOG_ERROR << "Không gửi được email vé của đơn " << code << ": " << e.what();
  }
  co_return IpnReply{"00", "Confirm Success"};
}

drogon::Task<IpnReply> TicketOrderService::confirmPayment(VnpayParams params) {
  co_return co_await defaultInstance().confirmPaymentCoro(std::move(params));
}

drogon::Task<MyOrders> TicketOrderService::myOrdersCoro(long memberId) const {
  MyOrders orders;
  orders.items = co_await TicketOrderRepository::findByMember(
      drogon::app().getDbClient(), memberId);
  co_return orders;
}

drogon::Task<MyOrders> TicketOrderService::myOrders(long memberId) {
  co_return co_await defaultInstance().myOrdersCoro(memberId);
}

drogon::Task<PaymentResult> TicketOrderService::paymentResultCoro(
    VnpayParams params) const {
  if (!paymentGateway_.verifySignature(params)) {
    throw OrderError("INVALID_SIGNATURE", "Kết quả thanh toán không hợp lệ");
  }
  const auto db = drogon::app().getDbClient();
  const std::string code = params["vnp_TxnRef"];
  std::optional<TicketOrder> order =
      co_await TicketOrderRepository::findByCode(db, code);
  if (!order) throw OrderError("NOT_FOUND", "Không tìm thấy đơn vé");
  // Môi trường devreg Sandbox mới không cấp trang cấu hình IPN URL; khi bật
  // VNPAY_CONFIRM_ON_RETURN=true, xác nhận luôn từ chữ ký HMAC-SHA512 hợp lệ
  // do VNPay trả về (mỗi đơn vẫn chỉ được xác nhận một lần như /api/v1/payment/ipn).
  if (order->status == OrderStatus::Pending &&
      env("VNPAY_CONFIRM_ON_RETURN") == "true" &&
      params["vnp_ResponseCode"] == "00" &&
      (params["vnp_TransactionStatus"].empty() ||
       params["vnp_TransactionStatus"] == "00")) {
    VnpayParams ipnParams = params;
    if (ipnParams["vnp_TransactionStatus"].empty()) {
      ipnParams["vnp_TransactionStatus"] = "00";
    }
    co_await confirmPaymentCoro(std::move(ipnParams));
    order = co_await TicketOrderRepository::findByCode(db, code);
    if (!order) throw OrderError("NOT_FOUND", "Không tìm thấy đơn vé");
  }
  co_return PaymentResult{*order, params["vnp_ResponseCode"]};
}

drogon::Task<PaymentResult> TicketOrderService::paymentResult(
    VnpayParams params) {
  co_return co_await defaultInstance().paymentResultCoro(std::move(params));
}

drogon::Task<int> TicketOrderService::cancelExpiredOrdersCoro() const {
  co_return co_await TicketOrderRepository::cancelExpired(
      drogon::app().getDbClient());
}

drogon::Task<int> TicketOrderService::cancelExpiredOrders() {
  co_return co_await defaultInstance().cancelExpiredOrdersCoro();
}

}  // namespace dcsv
