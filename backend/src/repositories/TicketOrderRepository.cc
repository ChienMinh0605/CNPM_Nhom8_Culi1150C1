#include "repositories/TicketOrderRepository.h"

namespace dcsv {

namespace {

// Giờ Việt Nam hiện tại, dùng để biết "hôm nay" và khung giờ nào đã qua.
const char *VN_NOW = "(now() AT TIME ZONE 'Asia/Ho_Chi_Minh')";

// Thời điểm theo giờ Việt Nam dạng 2026-11-21T09:05:00+07:00.
std::string vnTimestamp(const std::string &column) {
  return "to_char(" + column +
         " AT TIME ZONE 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD\"T\"HH24:MI:SS\"+07:00\"')";
}

const std::string ORDER_SELECT =
    "SELECT o.id, o.code, o.status, to_char(o.visit_date, 'YYYY-MM-DD') "
    "AS visit_date, to_char(s.start_time, 'HH24:MI') AS start_time, "
    "to_char(s.end_time, 'HH24:MI') AS end_time, o.total_amount, " +
    vnTimestamp("o.checked_in_at") + " AS checked_in_at, " +
    vnTimestamp("o.created_at") + " AS created_at, " +
    vnTimestamp("o.expires_at") +
    " AS expires_at FROM ticket_orders o "
    "JOIN time_slots s ON s.id = o.time_slot_id ";

// Đổi các dòng ORDER_SELECT thành đơn, kèm các dòng vé của từng đơn.
drogon::Task<std::vector<TicketOrder>> ordersFrom(drogon::orm::DbClientPtr db,
                                                  drogon::orm::Result rows) {
  std::vector<TicketOrder> orders;
  for (const auto &row : rows) {
    TicketOrder order;
    order.code = row["code"].as<std::string>();
    order.status = orderStatusFrom(row["status"].as<std::string>());
    order.visitDate = row["visit_date"].as<std::string>();
    order.startTime = row["start_time"].as<std::string>();
    order.endTime = row["end_time"].as<std::string>();
    order.totalAmount = row["total_amount"].as<int>();
    if (!row["checked_in_at"].isNull()) {
      order.checkedInAt = row["checked_in_at"].as<std::string>();
    }
    order.createdAt = row["created_at"].as<std::string>();
    order.expiresAt = row["expires_at"].as<std::string>();
    const auto items = co_await db->execSqlCoro(
        "SELECT t.name, i.quantity, i.unit_price FROM order_items i "
        "JOIN ticket_types t ON t.id = i.ticket_type_id "
        "WHERE i.order_id = $1 ORDER BY t.id",
        row["id"].as<long>());
    for (const auto &itemRow : items) {
      order.items.push_back({itemRow["name"].as<std::string>(),
                             itemRow["quantity"].as<int>(),
                             itemRow["unit_price"].as<int>()});
    }
    orders.push_back(std::move(order));
  }
  co_return orders;
}

// Số chỗ đang giữ của khung giờ s trong ngày $1.
const char *HELD_SEATS =
    "COALESCE((SELECT SUM(i.quantity) FROM ticket_orders o "
    "JOIN order_items i ON i.order_id = o.id "
    "WHERE o.time_slot_id = s.id AND o.visit_date = $1::date "
    "AND (o.status IN ('PAID', 'USED') "
    "OR (o.status = 'PENDING' AND o.expires_at > now()))), 0)";

std::string slotIsOver() {
  return std::string("($1::date = ") + VN_NOW + "::date AND s.end_time <= " +
         VN_NOW + "::time)";
}

const char *ITEMS =
    "jsonb_to_recordset($1::jsonb) AS r(\"ticketTypeId\" bigint, quantity int)";

}  // namespace

drogon::Task<DayStatus> TicketOrderRepository::dayStatus(
    drogon::orm::DbClientPtr db, std::string date) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT $1::date BETWEEN ") + VN_NOW + "::date AND " +
          VN_NOW +
          "::date + 30 AS in_range, "
          "(SELECT reason FROM closed_days WHERE day = $1::date) AS reason",
      date);
  DayStatus status;
  status.inRange = rows[0]["in_range"].as<bool>();
  status.closed = !rows[0]["reason"].isNull();
  if (status.closed) status.reason = rows[0]["reason"].as<std::string>();
  co_return status;
}

drogon::Task<std::vector<SlotAvailability>> TicketOrderRepository::findSlots(
    drogon::orm::DbClientPtr db, std::string date) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT s.id, to_char(s.start_time, 'HH24:MI') AS start_time, "
                  "to_char(s.end_time, 'HH24:MI') AS end_time, s.capacity, "
                  "GREATEST(s.capacity - ") +
          HELD_SEATS + ", 0) AS remaining FROM time_slots s WHERE NOT " +
          slotIsOver() + " ORDER BY s.start_time",
      date);
  std::vector<SlotAvailability> slots;
  for (const auto &row : rows) {
    SlotAvailability slot;
    slot.slot.id = row["id"].as<long>();
    slot.slot.startTime = row["start_time"].as<std::string>();
    slot.slot.endTime = row["end_time"].as<std::string>();
    slot.slot.capacity = row["capacity"].as<int>();
    slot.remaining = row["remaining"].as<int>();
    slots.push_back(slot);
  }
  co_return slots;
}

drogon::Task<int> TicketOrderRepository::lockSlotAndCountRemaining(
    drogon::orm::DbClientPtr db, long slotId, std::string date) {
  // Hai câu riêng: câu đếm phải chạy sau khi đã lấy được khóa thì mới thấy
  // đơn của người mua trước vừa lưu.
  const auto slot = co_await db->execSqlCoro(
      "SELECT s.capacity FROM time_slots s WHERE s.id = $2 AND NOT " +
          slotIsOver() + " FOR UPDATE",
      date, slotId);
  if (slot.empty()) co_return -1;
  const auto held = co_await db->execSqlCoro(
      std::string("SELECT ") + HELD_SEATS +
          " AS held FROM time_slots s WHERE s.id = $2",
      date, slotId);
  const int remaining =
      slot[0]["capacity"].as<int>() - held[0]["held"].as<int>();
  co_return remaining > 0 ? remaining : 0;
}

drogon::Task<std::vector<OrderLine>> TicketOrderRepository::priceLines(
    drogon::orm::DbClientPtr db, std::vector<OrderLine> lines) {
  const auto rows = co_await db->execSqlCoro(
      std::string("SELECT t.id, r.quantity, t.price FROM ") + ITEMS +
          " JOIN ticket_types t ON t.id = r.\"ticketTypeId\" AND t.active "
          "FOR SHARE OF t",
      OrderLine::listToJson(lines));
  std::vector<OrderLine> priced;
  for (const auto &row : rows) {
    priced.push_back({row["id"].as<long>(), row["quantity"].as<int>(),
                      row["price"].as<int>()});
  }
  co_return priced;
}

drogon::Task<CreatedOrder> TicketOrderRepository::insert(
    drogon::orm::DbClientPtr db, long memberId, std::string date, long slotId,
    int totalAmount, std::vector<OrderLine> lines, int holdMinutes) {
  const auto rows = co_await db->execSqlCoro(
      "INSERT INTO ticket_orders "
      "(member_id, visit_date, time_slot_id, total_amount, expires_at) "
      "VALUES ($1, $2::date, $3, $4, now() + make_interval(mins => $5)) "
      "RETURNING id, code, status, to_char(expires_at AT TIME ZONE 'UTC', "
      "'YYYY-MM-DD\"T\"HH24:MI:SS\"Z\"') AS expires_at",
      memberId, date, slotId, totalAmount, holdMinutes);
  co_await db->execSqlCoro(
      std::string("INSERT INTO order_items "
                  "(order_id, ticket_type_id, quantity, unit_price) "
                  "SELECT $2, t.id, r.quantity, t.price FROM ") +
          ITEMS + " JOIN ticket_types t ON t.id = r.\"ticketTypeId\"",
      OrderLine::listToJson(lines), rows[0]["id"].as<long>());
  CreatedOrder order;
  order.code = rows[0]["code"].as<std::string>();
  order.visitDate = date;
  order.timeSlotId = slotId;
  order.status = orderStatusFrom(rows[0]["status"].as<std::string>());
  order.totalAmount = totalAmount;
  order.expiresAt = rows[0]["expires_at"].as<std::string>();
  co_return order;
}

drogon::Task<std::optional<TicketOrder>> TicketOrderRepository::findByCode(
    drogon::orm::DbClientPtr db, std::string code) {
  const auto rows =
      co_await db->execSqlCoro(ORDER_SELECT + "WHERE o.code = $1", code);
  auto orders = co_await ordersFrom(db, rows);
  if (orders.empty()) co_return std::nullopt;
  co_return orders.front();
}

drogon::Task<std::vector<TicketOrder>> TicketOrderRepository::findByMember(
    drogon::orm::DbClientPtr db, long memberId) {
  const auto rows = co_await db->execSqlCoro(
      ORDER_SELECT +
          "WHERE o.member_id = $1 "
          "ORDER BY o.visit_date DESC, s.start_time DESC, o.id DESC",
      memberId);
  co_return co_await ordersFrom(db, rows);
}

drogon::Task<std::optional<std::pair<std::string, std::string>>>
TicketOrderRepository::findMemberContact(drogon::orm::DbClientPtr db,
                                         std::string code) {
  const auto rows = co_await db->execSqlCoro(
      "SELECT a.email, a.full_name FROM ticket_orders o "
      "JOIN accounts a ON a.id = o.member_id WHERE o.code = $1",
      code);
  if (rows.empty()) co_return std::nullopt;
  co_return std::make_pair(rows[0]["email"].as<std::string>(),
                           rows[0]["full_name"].as<std::string>());
}

drogon::Task<bool> TicketOrderRepository::markPaid(drogon::orm::DbClientPtr db,
                                                   std::string code) {
  // Hết giữ chỗ thì chỗ đã được trả lại, có thể đã bán cho người khác (NFR07).
  const auto result = co_await db->execSqlCoro(
      "UPDATE ticket_orders SET status = 'PAID', paid_at = now() "
      "WHERE code = $1 AND status = 'PENDING' AND expires_at > now()",
      code);
  co_return result.affectedRows() > 0;
}

drogon::Task<bool> TicketOrderRepository::markUsed(drogon::orm::DbClientPtr db,
                                                   std::string code) {
  // Một câu UPDATE có điều kiện nên hai cổng quét cùng một vé thì chỉ một
  // cổng thành công.
  const auto result = co_await db->execSqlCoro(
      std::string("UPDATE ticket_orders SET status = 'USED', "
                  "checked_in_at = now() WHERE code = $1 AND status = 'PAID' "
                  "AND visit_date = ") +
          VN_NOW + "::date",
      code);
  co_return result.affectedRows() > 0;
}

drogon::Task<int> TicketOrderRepository::cancelExpired(
    drogon::orm::DbClientPtr db) {
  const auto result = co_await db->execSqlCoro(
      "UPDATE ticket_orders SET status = 'CANCELLED' "
      "WHERE status = 'PENDING' AND expires_at <= now()");
  co_return static_cast<int>(result.affectedRows());
}

}  // namespace dcsv
