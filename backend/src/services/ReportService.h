#pragma once

#include <drogon/utils/coroutine.h>

#include "models/Report.h"

namespace dcsv {

// US22 – Báo cáo doanh thu, vé bán và khách vào cổng (FR46).
class ReportService {
 public:
  static drogon::Task<RevenueReport> revenue(RevenueQuery query);
};

}  // namespace dcsv
