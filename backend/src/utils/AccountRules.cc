#include "utils/AccountRules.h"

#include <algorithm>
#include <cctype>
#include <regex>

namespace dcsv {

std::string trim(const std::string &text) {
  const auto begin = text.find_first_not_of(" \t\r\n");
  if (begin == std::string::npos) return "";
  const auto end = text.find_last_not_of(" \t\r\n");
  return text.substr(begin, end - begin + 1);
}

std::string normalizeEmail(const std::string &email) {
  std::string out = trim(email);
  std::transform(out.begin(), out.end(), out.begin(),
                 [](unsigned char c) { return std::tolower(c); });
  return out;
}

bool isValidEmail(const std::string &email) {
  static const std::regex pattern(R"(^[^@\s]+@[^@\s.]+(\.[^@\s.]+)+$)");
  return email.size() <= 254 && std::regex_match(email, pattern);
}

bool isValidPhone(const std::string &phone) {
  static const std::regex pattern(R"(^0[0-9]{9}$)");
  return std::regex_match(phone, pattern);
}

bool isStaffRole(const std::string &role) {
  return role == "ADMIN" || role == "MANAGER" || role == "CURATOR" ||
         role == "EDITOR" || role == "TICKET_STAFF";
}

}  // namespace dcsv
