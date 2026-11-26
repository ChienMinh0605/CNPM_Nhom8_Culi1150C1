#include "models/TicketOrder.h"

#include <set>
#include <stdexcept>

#include "utils/DateTime.h"

namespace dcsv {

const char *toString(OrderStatus status) {
  switch (status) {
    case OrderStatus::Pending: return "PENDING";
    case OrderStatus::Paid: return "PAID";
    case OrderStatus::Used: return "USED";
    case OrderStatus::Cancelled: return "CANCELLED";
  }
  return "";
}

OrderStatus orderStatusFrom(const std::string &text) {
  if (text == "PENDING") return OrderStatus::Pending;
  if (text == "PAID") return OrderStatus::Paid;
  if (text == "USED") return OrderStatus::Used;
  if (text == "CANCELLED") return OrderStatus::Cancelled;
  throw std::invalid_argument("Trạng thái đơn không hợp lệ: " + text);
}

Json::Value OrderItem::toJson() const {
  Json::Value json;
  json["name"] = ticketTypeName;
  json["quantity"] = quantity;
  json["unitPrice"] = unitPrice;
  return json;
}

int TicketOrder::guestCount() const {
  int count = 0;
  for (const auto &item : items) count += item.quantity;
  return count;
}

Json::Value TicketOrder::toJson() const {
  Json::Value json;
  json["code"] = code;
  json["status"] = toString(status);
  json["visitDate"] = visitDate;
  json["startTime"] = startTime;
  json["endTime"] = endTime;
  json["totalAmount"] = totalAmount;
  json["checkedInAt"] = checkedInAt ? Json::Value(*checkedInAt) : Json::Value();
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toJson());
  return json;
}

std::string OrderLine::listToJson(const std::vector<OrderLine> &lines) {
  Json::Value json(Json::arrayValue);
  for (const auto &line : lines) {
    Json::Value item;
    item["ticketTypeId"] = static_cast<Json::Int64>(line.ticketTypeId);
    item["quantity"] = line.quantity;
    json.append(item);
  }
  return Json::FastWriter().write(json);
}

int CreateOrderRequest::ticketCount() const {
  int count = 0;
  for (const auto &line : lines) count += line.quantity;
  return count;
}

std::optional<CreateOrderRequest> CreateOrderRequest::fromJson(
    const Json::Value &body, std::string *error) {
  if (!body.isObject() || !body["visitDate"].isString() ||
      !isValidDate(body["visitDate"].asString())) {
    *error = "Ngày phải có dạng YYYY-MM-DD";
    return std::nullopt;
  }
  CreateOrderRequest request;
  request.visitDate = body["visitDate"].asString();

  const auto invalidItems = [error] {
    *error = "Cần chọn khung giờ và từ 1 đến 10 vé, mỗi loại vé một dòng";
    return std::nullopt;
  };
  const Json::Value &items = body["items"];
  if (!body["timeSlotId"].isInt64() || !items.isArray() || items.empty()) {
    return invalidItems();
  }
  std::set<long> typeIds;
  for (const auto &item : items) {
    if (!item.isObject() || !item["ticketTypeId"].isInt64() ||
        !item["quantity"].isInt() || item["quantity"].asInt() <= 0 ||
        item["quantity"].asInt() > MAX_TICKETS_PER_ORDER ||
        !typeIds.insert(item["ticketTypeId"].asInt64()).second) {
      return invalidItems();
    }
    request.lines.push_back(
        {static_cast<long>(item["ticketTypeId"].asInt64()),
         item["quantity"].asInt(), 0});
  }
  if (request.ticketCount() > MAX_TICKETS_PER_ORDER) return invalidItems();
  request.timeSlotId = static_cast<long>(body["timeSlotId"].asInt64());
  return request;
}

Json::Value CreatedOrder::toJson() const {
  Json::Value json;
  json["code"] = code;
  json["visitDate"] = visitDate;
  json["timeSlotId"] = static_cast<Json::Int64>(timeSlotId);
  json["status"] = toString(status);
  json["totalAmount"] = totalAmount;
  json["expiresAt"] = expiresAt;
  json["paymentUrl"] = paymentUrl;
  return json;
}

}  // namespace dcsv
