#pragma once

#include <json/json.h>

#include <optional>
#include <string>

#include "utils/AccountRules.h"

namespace dcsv {

// Đọc trường chuỗi name của body vào *out (đã bỏ khoảng trắng đầu cuối).
// Trả false nếu trường có mà không phải chuỗi, hoặc required mà thiếu/rỗng.
inline bool readText(const Json::Value &body, const char *name, bool required,
                     std::string *out) {
  if (!body.isObject()) return false;
  const Json::Value &value = body[name];
  if (value.isNull()) {
    *out = "";
    return !required;
  }
  if (!value.isString()) return false;
  *out = trim(value.asString());
  return !required || !out->empty();
}

// Chuỗi tùy chọn ra JSON: null nếu không có.
inline Json::Value optionalText(const std::optional<std::string> &value) {
  return value ? Json::Value(*value) : Json::Value();
}

}  // namespace dcsv
