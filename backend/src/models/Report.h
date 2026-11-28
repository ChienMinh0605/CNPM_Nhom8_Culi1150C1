#pragma once

#include <json/json.h>

#include <map>
#include <optional>
#include <string>
#include <vector>

namespace dcsv {

// US22 – Báo cáo doanh thu (FR46): ?from=&to= dạng YYYY-MM-DD, from ≤ to,
// tối đa MAX_DAYS ngày.
struct RevenueQuery {
  static constexpr int MAX_DAYS = 366;

  std::string from;
  std::string to;

  static std::optional<RevenueQuery> fromParams(
      const std::map<std::string, std::string> &params, std::string *error);
};

// Số liệu của một loại vé hoặc một ngày.
struct RevenueRow {
  std::string label;  // tên loại vé hoặc ngày YYYY-MM-DD
  long revenue = 0;   // VNĐ, theo giá lúc mua (NFR08)
  long ticketsSold = 0;
  long visitors = 0;
};

// { from, to, revenue, ticketsSold, visitors, byTicketType: [{ name, revenue,
//   ticketsSold, visitors }], byDay: [{ date, revenue, ticketsSold, visitors }] };
// tổng là cộng của byTicketType.
struct RevenueReport {
  std::string from;
  std::string to;
  std::vector<RevenueRow> byTicketType;
  std::vector<RevenueRow> byDay;

  Json::Value toJson() const;
};

}  // namespace dcsv
