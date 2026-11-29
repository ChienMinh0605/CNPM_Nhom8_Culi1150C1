#pragma once

#include <drogon/utils/coroutine.h>

#include <string>

#include "models/CheckInResult.h"

namespace dcsv {

// US21 – Soát vé bằng mã QR (FR44, FR45).
class CheckInService {
 public:
  // Vé hợp lệ được chuyển sang Đã sử dụng. Không hợp lệ thì kèm lý do.
  static drogon::Task<CheckInResult> checkIn(std::string code);
};

}  // namespace dcsv
