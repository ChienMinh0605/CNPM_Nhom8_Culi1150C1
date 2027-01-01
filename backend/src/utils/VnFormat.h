#pragma once

#include <string>

namespace dcsv {

// 120000 -> "120.000 ₫" (NFR10).
inline std::string vnd(int amount) {
  std::string digits = std::to_string(amount);
  for (int i = static_cast<int>(digits.size()) - 3; i > 0; i -= 3) {
    digits.insert(static_cast<std::size_t>(i), ".");
  }
  return digits + " ₫";
}

// "2026-11-21" -> "21/11/2026" (NFR10).
inline std::string vnDate(const std::string &iso) {
  if (iso.size() != 10) return iso;
  return iso.substr(8, 2) + "/" + iso.substr(5, 2) + "/" + iso.substr(0, 4);
}

}  // namespace dcsv
