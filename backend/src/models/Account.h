#pragma once

#include <json/json.h>

#include <optional>
#include <string>

namespace dcsv {

// Mỗi tài khoản một vai trò: 5 vai trò nhân viên (FR05) và Thành viên (FR08).
enum class Role { Admin, Manager, Curator, Editor, TicketStaff, Member };

// "ADMIN", "MANAGER", "CURATOR", "EDITOR", "TICKET_STAFF", "MEMBER": giá trị
// lưu trong CSDL và trả cho giao diện.
const char *toString(Role role);
// nullopt nếu không phải 6 giá trị trên.
std::optional<Role> roleFrom(const std::string &text);

// Tài khoản (Hình 10).
struct Account {
  long id = 0;
  std::string fullName;
  std::string email;  // chữ thường
  std::optional<std::string> phone;  // Thành viên bắt buộc có
  Role role = Role::Member;
  bool locked = false;  // FR02
  // Chỉ repository điền khi cần (đăng nhập, kiểm token); không bao giờ có
  // trong toJson.
  std::string passwordHash;
  int sessionVersion = 0;

  // { id, fullName, email, phone, role, locked }; phone là null nếu không có.
  Json::Value toJson() const;
};

// Đăng nhập (FR01). email đã đổi về chữ thường.
struct LoginRequest {
  std::string email;
  std::string password;

  static std::optional<LoginRequest> fromJson(const Json::Value &body,
                                              std::string *error);
};

// Đăng ký Thành viên (FR08): họ tên, email, số điện thoại 10 số bắt đầu bằng
// 0, mật khẩu đúng quy tắc NFR02.
struct RegisterRequest {
  std::string fullName;
  std::string email;
  std::string phone;
  std::string password;

  static std::optional<RegisterRequest> fromJson(const Json::Value &body,
                                                 std::string *error);
};

// Tạo hoặc sửa tài khoản nhân viên (FR05, FR06). role chỉ là 5 vai trò nhân
// viên, không tạo Thành viên ở đây.
struct StaffAccountRequest {
  std::string fullName;
  std::string email;
  Role role = Role::Editor;
  std::string password;  // chỉ có khi tạo mới

  // withPassword: bắt buộc và kiểm tra mật khẩu (tạo mới); khi sửa thì bỏ
  // qua trường password.
  static std::optional<StaffAccountRequest> fromJson(const Json::Value &body,
                                                     std::string *error,
                                                     bool withPassword);
};

// Kết quả đăng nhập hoặc đăng ký: { token, account }.
struct AuthSession {
  std::string token;
  Account account;

  Json::Value toJson() const;
};

}  // namespace dcsv
