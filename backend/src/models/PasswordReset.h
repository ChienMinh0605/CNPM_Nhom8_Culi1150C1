#pragma once

#include <json/json.h>

#include <optional>
#include <string>

#include "utils/Mail.h"

namespace dcsv {

// US02 – Quên mật khẩu (FR04): { email }, email đúng dạng, đã đổi về chữ
// thường.
struct ForgotPasswordRequest {
  std::string email;

  static std::optional<ForgotPasswordRequest> fromJson(const Json::Value &body,
                                                       std::string *error);
};

// Đặt mật khẩu mới: { token, password }, token không rỗng, mật khẩu theo
// NFR02.
struct ResetPasswordRequest {
  std::string token;
  std::string password;

  static std::optional<ResetPasswordRequest> fromJson(const Json::Value &body,
                                                      std::string *error);
};

// Thư gửi liên kết đặt lại mật khẩu, hạn minutes phút.
MailContent passwordResetMail(const std::string &toAddress,
                              const std::string &toName,
                              const std::string &link, int minutes);

}  // namespace dcsv
