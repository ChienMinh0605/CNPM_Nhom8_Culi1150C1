#include "models/Report.h"

#include "utils/DateTime.h"

namespace dcsv {

namespace {

// Số ngày kể từ 1970-01-01 của ngày YYYY-MM-DD đúng dạng (thuật toán
// days_from_civil của Howard Hinnant).
long dayNumber(const std::string &date) {
  long y = std::stol(date.substr(0, 4));
  const long m = std::stol(date.substr(5, 2));
  const long d = std::stol(date.substr(8, 2));
  y -= m <= 2;
  const long era = (y >= 0 ? y : y - 399) / 400;
  const long yoe = y - era * 400;
  const long doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1;
  const long doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return era * 146097 + doe - 719468;
}

std::string param(const std::map<std::string, std::string> &params,
                  const char *name) {
  const auto it = params.find(name);
  return it == params.end() ? "" : it->second;
}

Json::Value rowJson(const RevenueRow &row, const char *labelKey) {
  Json::Value json;
  json[labelKey] = row.label;
  json["revenue"] = static_cast<Json::Int64>(row.revenue);
  json["ticketsSold"] = static_cast<Json::Int64>(row.ticketsSold);
  json["visitors"] = static_cast<Json::Int64>(row.visitors);
  return json;
}

}  // namespace

std::optional<RevenueQuery> RevenueQuery::fromParams(
    const std::map<std::string, std::string> &params, std::string *error) {
  RevenueQuery query{param(params, "from"), param(params, "to")};
  if (!isValidDate(query.from) || !isValidDate(query.to)) {
    *error = "Từ ngày và đến ngày phải có dạng YYYY-MM-DD";
    return std::nullopt;
  }
  const long days = dayNumber(query.to) - dayNumber(query.from) + 1;
  if (days < 1) {
    *error = "Từ ngày phải trước hoặc bằng đến ngày";
    return std::nullopt;
  }
  if (days > MAX_DAYS) {
    *error = "Mỗi lần xem tối đa 366 ngày";
    return std::nullopt;
  }
  return query;
}

Json::Value RevenueReport::toJson() const {
  Json::Value json;
  json["from"] = from;
  json["to"] = to;
  RevenueRow total;
  json["byTicketType"] = Json::Value(Json::arrayValue);
  for (const auto &row : byTicketType) {
    total.revenue += row.revenue;
    total.ticketsSold += row.ticketsSold;
    total.visitors += row.visitors;
    json["byTicketType"].append(rowJson(row, "name"));
  }
  json["revenue"] = static_cast<Json::Int64>(total.revenue);
  json["ticketsSold"] = static_cast<Json::Int64>(total.ticketsSold);
  json["visitors"] = static_cast<Json::Int64>(total.visitors);
  json["byDay"] = Json::Value(Json::arrayValue);
  for (const auto &row : byDay) json["byDay"].append(rowJson(row, "date"));
  return json;
}

}  // namespace dcsv
