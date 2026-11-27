#include "utils/ContentRules.h"

#include <string>

namespace dcsv {

std::size_t countCodePoints(std::string_view text) {
  std::size_t count = 0;
  // Byte tiếp nối của UTF-8 có dạng 10xxxxxx; mỗi byte còn lại mở đầu một ký tự.
  for (const unsigned char c : text) {
    if ((c & 0xC0) != 0x80) ++count;
  }
  return count;
}

std::set<long> embeddedMediaIds(std::string_view markdown) {
  static constexpr std::string_view PREFIX = "media:";
  std::set<long> ids;
  for (auto pos = markdown.find(PREFIX); pos != std::string_view::npos;
       pos = markdown.find(PREFIX, pos + 1)) {
    auto end = pos + PREFIX.size();
    const auto start = end;
    while (end < markdown.size() && markdown[end] >= '0' && markdown[end] <= '9') ++end;
    if (end == start) continue;
    const auto digits = markdown.substr(start, end - start);
    ids.insert(digits.size() > 18 ? 0 : std::stol(std::string(digits)));
  }
  return ids;
}

}  // namespace dcsv
