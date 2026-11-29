#pragma once

#include <drogon/utils/coroutine.h>

#include "integrations/EmailSender.h"
#include "models/PasswordReset.h"

namespace dcsv {

// US02 – Quên mật khẩu (FR04). Liên kết gửi qua email, hết hạn sau
// LINK_MINUTES phút, dùng một lần. Tiêm EmailSender theo quan hệ Tập hợp.
class PasswordResetService {
 public:
  static constexpr int LINK_MINUTES = 30;

  explicit PasswordResetService(const EmailSender &emailSender)
      : emailSender_(emailSender) {}

  static const PasswordResetService &defaultInstance();

  drogon::Task<> requestResetCoro(ForgotPasswordRequest request) const;
  drogon::Task<> resetPasswordCoro(ResetPasswordRequest request) const;

  // Gửi liên kết nếu email thuộc một tài khoản chưa bị khóa. Không báo cho
  // người gọi email có tài khoản hay không.
  static drogon::Task<> requestReset(ForgotPasswordRequest request);

  // Token sai, đã dùng hoặc hết hạn: AccountError INVALID_TOKEN.
  static drogon::Task<> resetPassword(ResetPasswordRequest request);

 private:
  const EmailSender &emailSender_;
};

}  // namespace dcsv
