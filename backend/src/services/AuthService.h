#pragma once

#include <drogon/utils/coroutine.h>

#include <optional>
#include <stdexcept>
#include <string>

#include "models/Account.h"

namespace dcsv {

// Lỗi nghiệp vụ của tài khoản. code là mã lỗi trả cho giao diện:
// INVALID_CREDENTIALS, ACCOUNT_LOCKED, EMAIL_TAKEN, NOT_FOUND,
// CANNOT_CHANGE_SELF, INVALID_TOKEN.
struct AccountError : std::runtime_error {
  AccountError(std::string errorCode, const std::string &message)
      : std::runtime_error(message), code(std::move(errorCode)) {}
  std::string code;
};

// US01 – Đăng nhập, đăng xuất (FR01–FR03) và US04 – Đăng ký (FR08).
//
// Phiên đăng nhập là JWT ký bằng JWT_SECRET, hạn TOKEN_HOURS giờ, chứa id tài
// khoản và session_version. Mỗi yêu cầu đều đọc lại tài khoản từ CSDL nên đổi
// vai trò, khóa tài khoản hay đăng xuất có hiệu lực ngay.
class AuthService {
 public:
  static constexpr int TOKEN_HOURS = 8;

  // Sai email hoặc mật khẩu: INVALID_CREDENTIALS; đúng mật khẩu nhưng tài
  // khoản bị khóa: ACCOUNT_LOCKED (FR02).
  static drogon::Task<AuthSession> login(LoginRequest request);

  // Tạo Thành viên rồi đăng nhập luôn. request đã được kiểm tra
  // (RegisterRequest::fromJson). Email đã dùng: EMAIL_TAKEN.
  static drogon::Task<AuthSession> registerMember(RegisterRequest request);

  static drogon::Task<> logout(long accountId);

  // Tài khoản của token nếu token còn hiệu lực; nullopt nếu không.
  static drogon::Task<std::optional<Account>> authenticate(std::string token);

  // Băm mật khẩu ở luồng riêng (bcrypt tốn khoảng 0,2 giây CPU).
  static drogon::Task<std::string> hashPassword(std::string password);
};

}  // namespace dcsv
