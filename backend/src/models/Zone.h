#pragma once

#include <json/json.h>

#include <optional>
#include <string>

namespace dcsv {

// Khu trưng bày (FR16; Hình 10). code (KN, GT, RB, VN, HT) là phần giữa của
// mã hiện vật nên không sửa được.
struct Zone {
  long id = 0;
  std::string code;
  std::string name;
  std::string periodRange;  // giai đoạn lịch sử, ví dụ "Bắc thuộc (179 TCN – 938)"
  std::string description;
  int sortOrder = 0;
  bool hasCover = false;
  long artifactCount = 0;

  // { id, code, name, periodRange, description, sortOrder, hasCover,
  //   artifactCount }
  Json::Value toJson() const;
};

// Sửa khu (FR16): name và periodRange không rỗng, description tùy chọn.
struct ZoneRequest {
  std::string name;
  std::string periodRange;
  std::string description;

  static std::optional<ZoneRequest> fromJson(const Json::Value &body,
                                             std::string *error);
};

}  // namespace dcsv
