#include "models/PaymentResult.h"

namespace dcsv {

Json::Value PaymentResult::toJson() const {
  Json::Value json = order.toJson();
  json["responseCode"] = responseCode;
  return json;
}

Json::Value IpnReply::toJson() const {
  Json::Value json;
  json["RspCode"] = rspCode;
  json["Message"] = message;
  return json;
}

}  // namespace dcsv
