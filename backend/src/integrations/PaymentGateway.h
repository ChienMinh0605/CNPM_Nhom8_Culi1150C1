#pragma once

#include <string>

#include "integrations/EmailSender.h"
#include "models/TicketOrder.h"
#include "utils/VnpaySignature.h"

namespace dcsv {

// Giao diện trừu tượng cổng thanh toán (FR39, FR40; Hình 11).
// Không phụ thuộc Drogon để cho phép tiêm phụ thuộc (Aggregation) và mock.
class PaymentGateway {
 public:
  virtual ~PaymentGateway() = default;

  virtual std::string createUrl(const std::string &orderCode, int amount,
                                const std::string &clientIp,
                                int holdMinutes) const = 0;

  virtual bool verifySignature(const VnpayParams &params) const = 0;
};

// Điều phối tạo liên kết thanh toán và xác thực kết quả kèm gửi email vé
// bằng Dependency Injection (quan hệ Tập hợp / Aggregation: chỉ giữ tham chiếu,
// không sở hữu vòng đời của PaymentGateway và EmailSender).
class OrderPaymentNotifier {
 public:
  OrderPaymentNotifier(const PaymentGateway &paymentGateway,
                       const EmailSender &emailSender)
      : paymentGateway_(paymentGateway), emailSender_(emailSender) {}

  std::string buildPaymentUrl(const TicketOrder &order,
                              const std::string &clientIp,
                              int holdMinutes) const {
    return paymentGateway_.createUrl(order.code, order.totalAmount, clientIp,
                                     holdMinutes);
  }

  // Kiểm tra chữ ký, mã đơn, số tiền và mã giao dịch thành công ("00").
  // Nếu hợp lệ và đơn đang PENDING thì chuyển sang PAID và phát email vé.
  bool verifyAndNotifyTicket(const VnpayParams &params, TicketOrder &order,
                             const std::string &toAddress,
                             const std::string &toName,
                             const std::string &ticketsUrl) const {
    if (!paymentGateway_.verifySignature(params)) return false;
    const auto codeIt = params.find("vnp_TxnRef");
    if (codeIt == params.end() || codeIt->second != order.code) return false;
    const auto amountIt = params.find("vnp_Amount");
    const std::string expectedAmount =
        std::to_string(static_cast<long long>(order.totalAmount) * 100);
    if (amountIt == params.end() || amountIt->second != expectedAmount) {
      return false;
    }
    const auto responseIt = params.find("vnp_ResponseCode");
    const auto statusIt = params.find("vnp_TransactionStatus");
    if (responseIt == params.end() || responseIt->second != "00" ||
        statusIt == params.end() || statusIt->second != "00") {
      return false;
    }
    if (order.status != OrderStatus::Pending) return false;
    order.status = OrderStatus::Paid;
    emailSender_.send(ticketMail(order, toAddress, toName, ticketsUrl));
    return true;
  }

 private:
  const PaymentGateway &paymentGateway_;
  const EmailSender &emailSender_;
};

}  // namespace dcsv
