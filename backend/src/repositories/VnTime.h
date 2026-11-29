#pragma once

#include <string>

namespace dcsv {

// Biểu thức SQL đổi cột thời điểm ra giờ Việt Nam dạng
// 2026-11-21T09:05:00+07:00 (NULL giữ NULL).
inline std::string vnTime(const std::string &column) {
  return "to_char(" + column +
         " AT TIME ZONE 'Asia/Ho_Chi_Minh', "
         "'YYYY-MM-DD\"T\"HH24:MI:SS\"+07:00\"')";
}

}  // namespace dcsv
