#pragma once

#include <drogon/utils/coroutine.h>

#include "models/PasswordReset.h"

namespace dcsv {

// US02 – Quên mật khẩu (FR04). Liên kết gửi qua email, hết hạn sau
// LINK_MINUTES phút, dùng một lần.
class PasswordResetService {
 public:
  static constexpr int LINK_MINUTES = 30;

  // Gửi liên kết nếu email thuộc một tài khoản chưa bị khóa. Không báo cho
  // người gọi email có tài khoản hay không.
  static drogon::Task<> requestReset(ForgotPasswordRequest request);

  // Token sai, đã dùng hoặc hết hạn: AccountError INVALID_TOKEN.
  static drogon::Task<> resetPassword(ResetPasswordRequest request);
};

}  // namespace dcsv
