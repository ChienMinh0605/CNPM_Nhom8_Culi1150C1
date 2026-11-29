#pragma once

#include "utils/Mail.h"

namespace dcsv {

// Giao diện trừu tượng gửi email (FR04, FR40; Hình 11).
// Không phụ thuộc Drogon để tầng nghiệp vụ và unit test tiêm mock độc lập.
class EmailSender {
 public:
  virtual ~EmailSender() = default;

  virtual void send(MailContent mail) const = 0;
};

}  // namespace dcsv
