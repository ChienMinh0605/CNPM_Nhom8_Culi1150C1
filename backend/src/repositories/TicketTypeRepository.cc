#include "repositories/TicketTypeRepository.h"

#include <drogon/drogon.h>

namespace dcsv {

namespace {

const char *COLUMNS = "id, name, audience, price, active";

TicketType fromRow(const drogon::orm::Row &row) {
  TicketType type;
  type.id = row["id"].as<long>();
  type.name = row["name"].as<std::string>();
  type.audience = row["audience"].as<std::string>();
  type.price = row["price"].as<int>();
  type.active = row["active"].as<bool>();
  return type;
}

std::vector<TicketType> fromRows(const drogon::orm::Result &rows) {
  std::vector<TicketType> types;
  for (const auto &row : rows) types.push_back(fromRow(row));
  return types;
}

}  // namespace

drogon::Task<std::vector<TicketType>> TicketTypeRepository::findAll() {
  co_return fromRows(co_await drogon::app().getDbClient()->execSqlCoro(
      std::string("SELECT ") + COLUMNS + " FROM ticket_types ORDER BY id"));
}

drogon::Task<std::vector<TicketType>> TicketTypeRepository::findActive() {
  co_return fromRows(co_await drogon::app().getDbClient()->execSqlCoro(
      std::string("SELECT ") + COLUMNS +
      " FROM ticket_types WHERE active ORDER BY id"));
}

drogon::Task<TicketType> TicketTypeRepository::insert(TicketType type) {
  const auto rows = co_await drogon::app().getDbClient()->execSqlCoro(
      std::string("INSERT INTO ticket_types (name, audience, price, active) "
                  "VALUES ($1, $2, $3, $4) RETURNING ") +
          COLUMNS,
      type.name, type.audience, type.price, type.active);
  co_return fromRow(rows[0]);
}

drogon::Task<std::optional<TicketType>> TicketTypeRepository::update(
    long id, TicketType type) {
  const auto rows = co_await drogon::app().getDbClient()->execSqlCoro(
      std::string("UPDATE ticket_types SET name = $1, audience = $2, "
                  "price = $3, active = $4 WHERE id = $5 RETURNING ") +
          COLUMNS,
      type.name, type.audience, type.price, type.active, id);
  if (rows.empty()) co_return std::nullopt;
  co_return fromRow(rows[0]);
}

drogon::Task<bool> TicketTypeRepository::remove(long id) {
  const auto result = co_await drogon::app().getDbClient()->execSqlCoro(
      "DELETE FROM ticket_types WHERE id = $1", id);
  co_return result.affectedRows() > 0;
}

}  // namespace dcsv
