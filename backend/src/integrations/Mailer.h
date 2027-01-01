#pragma once

#include "integrations/EmailSender.h"
#include "utils/Mail.h"

namespace dcsv {

// Gửi email qua SMTP bằng libcurl (FR04, FR40; hiện thực EmailSender).
// Cấu hình trong .env: SMTP_URL (ví dụ smtp://smtp.gmail.com:587; để trống thì
// không gửi thư, chỉ ghi lỗi vào log), SMTP_USER,
// SMTP_PASSWORD (có thì bắt buộc STARTTLS), MAIL_FROM_ADDRESS, MAIL_FROM_NAME.
// Đổi dịch vụ gửi thư chỉ cần sửa cặp file này.
class Mailer : public EmailSender {
 public:
  static const Mailer &defaultInstance();

  void send(MailContent mail) const override;

  // Gửi ở luồng riêng rồi trả về ngay; lỗi chỉ ghi log, vì thư là việc phụ
  // sau khi nghiệp vụ chính đã lưu xong.
  static void sendInBackground(MailContent mail);
};

using SmtpEmailSender = Mailer;

}  // namespace dcsv
