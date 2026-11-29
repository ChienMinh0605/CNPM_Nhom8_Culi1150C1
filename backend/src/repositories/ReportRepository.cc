#include "repositories/ReportRepository.h"

#include <drogon/drogon.h>

namespace dcsv {

namespace {

// Các dòng vé đã bán (sold) và đã vào cổng (entered) trong khoảng $1–$2.
const char *FACTS =
    "WITH sold AS (SELECT i.ticket_type_id, "
    "(o.paid_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS day, i.quantity, "
    "i.quantity * i.unit_price AS amount FROM ticket_orders o "
    "JOIN order_items i ON i.order_id = o.id "
    "WHERE o.status IN ('PAID', 'USED') "
    "AND (o.paid_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date "
    "BETWEEN $1::date AND $2::date), "
    "entered AS (SELECT i.ticket_type_id, "
    "(o.checked_in_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS day, "
    "i.quantity FROM ticket_orders o JOIN order_items i ON i.order_id = o.id "
    "WHERE o.status = 'USED' "
    "AND (o.checked_in_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date "
    "BETWEEN $1::date AND $2::date) ";

std::vector<RevenueRow> rowsFrom(const drogon::orm::Result &result) {
  std::vector<RevenueRow> rows;
  for (const auto &row : result) {
    rows.push_back({row["label"].as<std::string>(), row["revenue"].as<long>(),
                    row["tickets_sold"].as<long>(), row["visitors"].as<long>()});
  }
  return rows;
}

}  // namespace

drogon::Task<RevenueReport> ReportRepository::revenue(RevenueQuery query) {
  const auto db = drogon::app().getDbClient();
  const auto byType = co_await db->execSqlCoro(
      std::string(FACTS) +
          "SELECT t.name AS label, "
          "COALESCE((SELECT sum(amount) FROM sold WHERE sold.ticket_type_id = t.id), 0) "
          "AS revenue, COALESCE((SELECT sum(quantity) FROM sold "
          "WHERE sold.ticket_type_id = t.id), 0) AS tickets_sold, "
          "COALESCE((SELECT sum(quantity) FROM entered "
          "WHERE entered.ticket_type_id = t.id), 0) AS visitors "
          "FROM ticket_types t ORDER BY t.id",
      query.from, query.to);
  const auto byDay = co_await db->execSqlCoro(
      std::string(FACTS) +
          "SELECT to_char(d, 'YYYY-MM-DD') AS label, "
          "COALESCE((SELECT sum(amount) FROM sold WHERE sold.day = d::date), 0) "
          "AS revenue, COALESCE((SELECT sum(quantity) FROM sold "
          "WHERE sold.day = d::date), 0) AS tickets_sold, "
          "COALESCE((SELECT sum(quantity) FROM entered "
          "WHERE entered.day = d::date), 0) AS visitors "
          "FROM generate_series($1::date, $2::date, interval '1 day') d "
          "ORDER BY d",
      query.from, query.to);
  RevenueReport report;
  report.from = query.from;
  report.to = query.to;
  report.byTicketType = rowsFrom(byType);
  report.byDay = rowsFrom(byDay);
  co_return report;
}

}  // namespace dcsv
