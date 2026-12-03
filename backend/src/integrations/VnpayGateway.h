#pragma once

#include <string>

#include "integrations/PaymentGateway.h"
#include "utils/VnpaySignature.h"

namespace dcsv {

// Cổng thanh toán VNPay Sandbox (hiện thực PaymentGateway).
// Cấu hình lấy từ biến môi trường VNPAY_*.
class VnpayGateway : public PaymentGateway {
 public:
  static const VnpayGateway &defaultInstance();

  std::string createUrl(const std::string &orderCode, int amount,
                        const std::string &clientIp,
                        int holdMinutes) const override;

  bool verifySignature(const VnpayParams &params) const override;

  // Đường dẫn chuyển khách sang VNPay để trả amount VNĐ cho đơn orderCode.
  // VNPay đóng giao dịch sớm hơn hạn giữ chỗ holdMinutes 2 phút, để IPN về
  // kịp trước khi đơn bị hủy.
  static std::string createPaymentUrl(const std::string &orderCode, int amount,
                                      const std::string &clientIp,
                                      int holdMinutes);

  // Chữ ký VNPay gửi về (IPN, trang kết quả) có khớp khóa của mình không.
  static bool verify(const VnpayParams &params);
};

}  // namespace dcsv
