#include "models/PasswordReset.h"

#include "utils/AccountRules.h"
#include "utils/Password.h"

namespace dcsv {

namespace {

std::string stringField(const Json::Value &body, const char *name) {
  return body.isObject() && body[name].isString() ? body[name].asString() : "";
}

}  // namespace

std::optional<ForgotPasswordRequest> ForgotPasswordRequest::fromJson(
    const Json::Value &body, std::string *error) {
  ForgotPasswordRequest request{normalizeEmail(stringField(body, "email"))};
  if (!isValidEmail(request.email)) {
    *error = "Email không hợp lệ";
    return std::nullopt;
  }
  return request;
}

std::optional<ResetPasswordRequest> ResetPasswordRequest::fromJson(
    const Json::Value &body, std::string *error) {
  ResetPasswordRequest request{trim(stringField(body, "token")),
                               stringField(body, "password")};
  if (request.token.empty()) {
    *error = "Liên kết đặt lại mật khẩu không hợp lệ";
    return std::nullopt;
  }
  if (!isValidPassword(request.password)) {
    *error = "Mật khẩu từ 8 đến 72 ký tự, có cả chữ và số";
    return std::nullopt;
  }
  return request;
}

MailContent passwordResetMail(const std::string &toAddress,
                              const std::string &toName,
                              const std::string &link, int minutes) {
  const std::string limit = std::to_string(minutes) + " phút";
  MailContent mail;
  mail.toAddress = toAddress;
  mail.toName = toName;
  mail.subject = "Đặt lại mật khẩu – Bảo tàng Dòng chảy Sử Việt";
  mail.text = "Xin chào " + toName +
              ",\n\nBạn (hoặc ai đó) vừa yêu cầu đặt lại mật khẩu tài khoản "
              "Bảo tàng Dòng chảy Sử Việt. Mở liên kết sau để đặt mật khẩu mới "
              "(hết hạn sau " + limit + ", dùng một lần):\n\n" + link +
              "\n\nNếu không phải bạn yêu cầu, hãy bỏ qua thư này; mật khẩu cũ "
              "vẫn giữ nguyên.\n";
  mail.html = "<p>Xin chào " + htmlEscape(toName) +
              ",</p><p>Bạn (hoặc ai đó) vừa yêu cầu đặt lại mật khẩu tài khoản "
              "Bảo tàng Dòng chảy Sử Việt.</p><p><a href=\"" + htmlEscape(link) +
              "\">Đặt mật khẩu mới</a> (hết hạn sau " + limit +
              ", dùng một lần)</p><p>Nếu không phải bạn yêu cầu, hãy bỏ qua thư "
              "này; mật khẩu cũ vẫn giữ nguyên.</p>";
  return mail;
}

}  // namespace dcsv
