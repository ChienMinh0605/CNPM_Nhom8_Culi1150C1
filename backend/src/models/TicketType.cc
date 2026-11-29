#include "models/TicketType.h"

namespace dcsv {

Json::Value TicketType::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["name"] = name;
  json["audience"] = audience;
  json["price"] = price;
  json["active"] = active;
  return json;
}

std::optional<TicketType> TicketType::fromJson(const Json::Value &body) {
  if (!body.isObject() || !body["name"].isString() ||
      body["name"].asString().empty() || !body["audience"].isString() ||
      !body["price"].isInt() || body["price"].asInt() < 0 ||
      (body.isMember("active") && !body["active"].isBool())) {
    return std::nullopt;
  }
  TicketType type;
  type.name = body["name"].asString();
  type.audience = body["audience"].asString();
  type.price = body["price"].asInt();
  type.active = body.get("active", true).asBool();
  return type;
}

}  // namespace dcsv
