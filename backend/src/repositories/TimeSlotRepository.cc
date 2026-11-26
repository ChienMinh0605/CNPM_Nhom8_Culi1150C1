#include "repositories/TimeSlotRepository.h"

#include <drogon/drogon.h>

namespace dcsv {

namespace {

const char *SLOT_COLUMNS =
    "id, to_char(start_time, 'HH24:MI') AS start_time, "
    "to_char(end_time, 'HH24:MI') AS end_time, capacity";
const char *DAY_COLUMNS = "to_char(day, 'YYYY-MM-DD') AS day, reason";

TimeSlot slotFromRow(const drogon::orm::Row &row) {
  TimeSlot slot;
  slot.id = row["id"].as<long>();
  slot.startTime = row["start_time"].as<std::string>();
  slot.endTime = row["end_time"].as<std::string>();
  slot.capacity = row["capacity"].as<int>();
  return slot;
}

ClosedDay dayFromRow(const drogon::orm::Row &row) {
  return ClosedDay{row["day"].as<std::string>(),
                   row["reason"].as<std::string>()};
}

drogon::orm::DbClientPtr db() { return drogon::app().getDbClient(); }

}  // namespace

drogon::Task<std::vector<TimeSlot>> TimeSlotRepository::findAll() {
  const auto rows = co_await db()->execSqlCoro(
      std::string("SELECT ") + SLOT_COLUMNS +
      " FROM time_slots ORDER BY time_slots.start_time");
  std::vector<TimeSlot> slots;
  for (const auto &row : rows) slots.push_back(slotFromRow(row));
  co_return slots;
}

drogon::Task<TimeSlot> TimeSlotRepository::insert(TimeSlot slot) {
  const auto rows = co_await db()->execSqlCoro(
      std::string("INSERT INTO time_slots (start_time, end_time, capacity) "
                  "VALUES ($1::time, $2::time, $3) RETURNING ") +
          SLOT_COLUMNS,
      slot.startTime, slot.endTime, slot.capacity);
  co_return slotFromRow(rows[0]);
}

drogon::Task<std::optional<TimeSlot>> TimeSlotRepository::update(
    long id, TimeSlot slot) {
  const auto rows = co_await db()->execSqlCoro(
      std::string("UPDATE time_slots SET start_time = $1::time, "
                  "end_time = $2::time, capacity = $3 WHERE id = $4 "
                  "RETURNING ") +
          SLOT_COLUMNS,
      slot.startTime, slot.endTime, slot.capacity, id);
  if (rows.empty()) co_return std::nullopt;
  co_return slotFromRow(rows[0]);
}

drogon::Task<bool> TimeSlotRepository::remove(long id) {
  const auto result =
      co_await db()->execSqlCoro("DELETE FROM time_slots WHERE id = $1", id);
  co_return result.affectedRows() > 0;
}

drogon::Task<std::vector<ClosedDay>> TimeSlotRepository::findClosedDays() {
  const auto rows = co_await db()->execSqlCoro(
      std::string("SELECT ") + DAY_COLUMNS +
      " FROM closed_days ORDER BY closed_days.day");
  std::vector<ClosedDay> days;
  for (const auto &row : rows) days.push_back(dayFromRow(row));
  co_return days;
}

drogon::Task<ClosedDay> TimeSlotRepository::saveClosedDay(ClosedDay day) {
  const auto rows = co_await db()->execSqlCoro(
      std::string("INSERT INTO closed_days (day, reason) "
                  "VALUES ($1::date, $2) ON CONFLICT (day) "
                  "DO UPDATE SET reason = EXCLUDED.reason RETURNING ") +
          DAY_COLUMNS,
      day.date, day.reason);
  co_return dayFromRow(rows[0]);
}

drogon::Task<bool> TimeSlotRepository::removeClosedDay(std::string date) {
  const auto result = co_await db()->execSqlCoro(
      "DELETE FROM closed_days WHERE day = $1::date", date);
  co_return result.affectedRows() > 0;
}

}  // namespace dcsv
