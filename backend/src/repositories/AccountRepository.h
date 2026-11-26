#pragma once

#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <vector>

#include "models/Account.h"

namespace dcsv {

// Bảng accounts (US01, US03, US04). Account trả ra luôn có sessionVersion;
// chỉ findForLogin điền passwordHash.
class AccountRepository {
 public:
  // email đã đổi về chữ thường. nullopt nếu không có email này.
  static drogon::Task<std::optional<Account>> findForLogin(std::string email);

  static drogon::Task<std::optional<Account>> findById(long id);

  // Lưu account kèm account.passwordHash. Ném DrogonDbException mã 23505 nếu
  // email đã dùng.
  static drogon::Task<Account> insert(Account account);

  // Tài khoản nhân viên (không gồm Thành viên), theo thứ tự tạo.
  static drogon::Task<std::vector<Account>> findStaff();

  // Sửa họ tên, email, vai trò của tài khoản nhân viên account.id. nullopt
  // nếu không có tài khoản nhân viên này.
  static drogon::Task<std::optional<Account>> updateStaff(Account account);

  // Khóa hoặc mở khóa tài khoản nhân viên. Khóa thì mọi phiên đang mở của
  // tài khoản đó hết hiệu lực. nullopt nếu không có tài khoản nhân viên này.
  static drogon::Task<std::optional<Account>> setStaffLocked(long id,
                                                             bool locked);

  // Đăng xuất: mọi token đã cấp cho tài khoản này hết hiệu lực (FR03).
  static drogon::Task<> endSessions(long id);
};

}  // namespace dcsv
