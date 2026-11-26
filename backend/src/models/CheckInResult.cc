#include "models/CheckInResult.h"

namespace dcsv {

Json::Value CheckInResult::toJson() const {
  Json::Value json;
  json["valid"] = valid;
  json["reason"] = reason;
  json["order"] = order ? order->toJson() : Json::Value();
  return json;
}

}  // namespace dcsv
