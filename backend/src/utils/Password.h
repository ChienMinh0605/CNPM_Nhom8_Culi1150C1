#pragma once

#include <string>

namespace dcsv {

// Mật khẩu lưu dạng băm bcrypt, không lưu bản rõ (NFR02). Dùng libcrypt có sẵn
// của hệ điều hành nên không cần thêm thư viện.
//
// Mỗi lần băm tốn khoảng 0,2 giây CPU: gọi ở luồng riêng, đừng gọi trên luồng
// nhận yêu cầu (xem AuthService).
std::string hashPassword(const std::string &password);

// So mật khẩu với mã băm đã lưu. Mã băm hỏng thì trả false.
bool verifyPassword(const std::string &password, const std::string &hash);

// NFR02: tối thiểu 8 ký tự, có chữ và số. bcrypt chỉ dùng 72 byte đầu nên
// chặn mật khẩu dài hơn để hai mật khẩu khác nhau không thành một.
bool isValidPassword(const std::string &password);

// SHA-256 dạng chữ số hệ 16. Lưu mã băm của token đặt lại mật khẩu (FR04)
// thay cho token để ai đọc được CSDL cũng không dùng được liên kết.
std::string sha256Hex(const std::string &text);

}  // namespace dcsv
