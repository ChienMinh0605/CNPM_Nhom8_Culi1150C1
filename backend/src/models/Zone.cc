#include "models/Zone.h"

#include "models/JsonFields.h"

namespace dcsv {

Json::Value Zone::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["code"] = code;
  json["name"] = name;
  json["periodRange"] = periodRange;
  json["description"] = description;
  json["sortOrder"] = sortOrder;
  json["hasCover"] = hasCover;
  json["artifactCount"] = static_cast<Json::Int64>(artifactCount);
  return json;
}

std::optional<ZoneRequest> ZoneRequest::fromJson(const Json::Value &body,
                                                 std::string *error) {
  ZoneRequest request;
  if (!readText(body, "name", true, &request.name) ||
      !readText(body, "periodRange", true, &request.periodRange) ||
      !readText(body, "description", false, &request.description)) {
    *error = "Cần có tên khu và giai đoạn lịch sử";
    return std::nullopt;
  }
  return request;
}

}  // namespace dcsv
