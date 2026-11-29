#pragma once

#include <string>

namespace dcsv {

// Bỏ khoảng trắng đầu cuối và đổi sang chữ thường, để "A@x.vn " và "a@x.vn"
// là một email.
std::string normalizeEmail(const std::string &email);

// Kiểm tra dạng thường gặp tên@miền.đuôi, không cố bắt mọi trường hợp RFC.
bool isValidEmail(const std::string &email);

// FR08: 10 chữ số, bắt đầu bằng 0.
bool isValidPhone(const std::string &phone);

// Bỏ khoảng trắng đầu cuối.
std::string trim(const std::string &text);

// Mã vai trò lưu trong CSDL. isStaffRole: 5 vai trò nội bộ (FR05).
bool isStaffRole(const std::string &role);

}  // namespace dcsv
