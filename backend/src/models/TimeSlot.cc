#include "models/TimeSlot.h"

#include "utils/DateTime.h"

namespace dcsv {

Json::Value TimeSlot::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["startTime"] = startTime;
  json["endTime"] = endTime;
  json["capacity"] = capacity;
  return json;
}

std::optional<TimeSlot> TimeSlot::fromJson(const Json::Value &body) {
  if (!body.isObject() || !body["startTime"].isString() ||
      !body["endTime"].isString() || !body["capacity"].isInt()) {
    return std::nullopt;
  }
  TimeSlot slot;
  slot.startTime = body["startTime"].asString();
  slot.endTime = body["endTime"].asString();
  slot.capacity = body["capacity"].asInt();
  // Giờ dạng HH:MM nên so sánh chuỗi cũng là so sánh giờ.
  if (!isValidTime(slot.startTime) || !isValidTime(slot.endTime) ||
      slot.startTime >= slot.endTime || slot.capacity <= 0) {
    return std::nullopt;
  }
  return slot;
}

Json::Value ClosedDay::toJson() const {
  Json::Value json;
  json["date"] = date;
  json["reason"] = reason;
  return json;
}

std::optional<ClosedDay> ClosedDay::fromJson(const Json::Value &body) {
  if (!body.isObject() || !body["date"].isString() ||
      !isValidDate(body["date"].asString()) ||
      (body.isMember("reason") && !body["reason"].isString())) {
    return std::nullopt;
  }
  return ClosedDay{body["date"].asString(), body.get("reason", "").asString()};
}

Json::Value SlotAvailability::toJson() const {
  Json::Value json = slot.toJson();
  json["remaining"] = remaining;
  return json;
}

Json::Value DayAvailability::toJson() const {
  Json::Value json;
  json["date"] = date;
  json["closed"] = closed;
  json["reason"] = reason;
  json["slots"] = Json::Value(Json::arrayValue);
  for (const auto &slot : slots) json["slots"].append(slot.toJson());
  return json;
}

}  // namespace dcsv
