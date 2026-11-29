#pragma once

#include <drogon/utils/coroutine.h>

#include "models/Report.h"

namespace dcsv {

// US22 – Báo cáo doanh thu, vé bán và khách vào cổng (FR46). Chỉ đọc số
// liệu tổng, không đọc thông tin cá nhân hay mã đơn.
class ReportRepository {
 public:
  // Vé bán và doanh thu theo ngày thanh toán (đơn PAID, USED); khách vào cổng
  // theo ngày soát (đơn USED); ngày theo giờ Việt Nam. byTicketType có mọi
  // loại vé, byDay có mọi ngày trong khoảng.
  static drogon::Task<RevenueReport> revenue(RevenueQuery query);
};

}  // namespace dcsv
