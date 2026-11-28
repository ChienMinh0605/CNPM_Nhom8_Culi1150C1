#include "models/TicketOrder.h"

#include "utils/QrPng.h"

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
  json["createdAt"] = createdAt;
  json["expiresAt"] = expiresAt;
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toJson());
  return json;
}

Json::Value MyOrders::toJson() const {
  Json::Value json;
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &order : items) json["items"].append(order.toJson());
  json["total"] = static_cast<Json::UInt64>(items.size());
  return json;
}

namespace {

// 120000 -> "120.000 ₫" (NFR10).
std::string vnd(int amount) {
  std::string digits = std::to_string(amount);
  for (int i = static_cast<int>(digits.size()) - 3; i > 0; i -= 3) {
    digits.insert(static_cast<std::size_t>(i), ".");
  }
  return digits + " ₫";
}

// "2026-11-21" -> "21/11/2026" (NFR10).
std::string vnDate(const std::string &iso) {
  if (iso.size() != 10) return iso;
  return iso.substr(8, 2) + "/" + iso.substr(5, 2) + "/" + iso.substr(0, 4);
}

}  // namespace

MailContent ticketMail(const TicketOrder &order, const std::string &toAddress,
                       const std::string &toName, const std::string &ticketsUrl) {
  const std::string when = vnDate(order.visitDate) + ", khung giờ " +
                           order.startTime + " – " + order.endTime;
  std::string textLines;
  std::string htmlLines;
  for (const auto &item : order.items) {
    const std::string line = item.ticketTypeName + " × " +
                             std::to_string(item.quantity) + " (" +
                             vnd(item.unitPrice) + "/vé)";
    textLines += "- " + line + "\n";
    htmlLines += "<li>" + htmlEscape(line) + "</li>";
  }
  MailContent mail;
  mail.toAddress = toAddress;
  mail.toName = toName;
  mail.subject = "Vé tham quan " + order.code + " – Bảo tàng Dòng chảy Sử Việt";
  mail.text = "Xin chào " + toName + ",\n\nCảm ơn bạn đã mua vé. Đơn " +
              order.code + " đã thanh toán " + vnd(order.totalAmount) +
              ".\n\nNgày tham quan: " + when + "\n" + textLines +
              "\nKhi đến bảo tàng, đưa mã QR trong thư này (hoặc mã đơn " +
              order.code + ") cho nhân viên soát vé. Mỗi đơn soát một lần cho "
              "cả đoàn, chỉ dùng được đúng ngày tham quan.\n\nXem lại vé: " +
              ticketsUrl + "\n";
  mail.html = "<p>Xin chào " + htmlEscape(toName) +
              ",</p><p>Cảm ơn bạn đã mua vé. Đơn <b>" + htmlEscape(order.code) +
              "</b> đã thanh toán <b>" + vnd(order.totalAmount) +
              "</b>.</p><p>Ngày tham quan: <b>" + htmlEscape(when) +
              "</b></p><ul>" + htmlLines +
              "</ul><p><img src=\"cid:qr\" width=\"240\" height=\"240\" "
              "alt=\"Mã QR của đơn " + htmlEscape(order.code) +
              "\"></p><p>Mã đơn: <b>" + htmlEscape(order.code) +
              "</b></p><p>Khi đến bảo tàng, đưa mã QR này cho nhân viên soát "
              "vé. Mỗi đơn soát một lần cho cả đoàn, chỉ dùng được đúng ngày "
              "tham quan.</p><p><a href=\"" + htmlEscape(ticketsUrl) +
              "\">Xem lại vé của tôi</a></p>";
  mail.images.push_back({"qr", "image/png", qrPng(order.code)});
  return mail;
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
