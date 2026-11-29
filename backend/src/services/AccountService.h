#pragma once

#include <drogon/utils/coroutine.h>

#include <vector>

#include "models/Account.h"

namespace dcsv {

// US03 – Quản lý tài khoản nhân viên và vai trò (FR05, FR06). Chỉ Quản trị
// viên gọi (bộ lọc AdminOnly). request đã được kiểm tra
// (StaffAccountRequest::fromJson); lỗi ném AccountError (xem AuthService.h).
class AccountService {
 public:
  static drogon::Task<std::vector<Account>> listStaff();

  // shortcut: Quản trị viên đặt mật khẩu đầu tiên cho nhân viên; khi có
  // US02 thì đổi sang gửi email để nhân viên tự đặt mật khẩu.
  static drogon::Task<Account> createStaff(StaffAccountRequest request);

  // actor, actorId: người đang thao tác. Không ai tự đổi vai trò hay tự khóa
  // mình, để hệ thống không bị mất Quản trị viên cuối cùng.
  static drogon::Task<Account> updateStaff(Account actor, long id,
                                           StaffAccountRequest request);

  static drogon::Task<Account> setLocked(long actorId, long id, bool locked);
};

}  // namespace dcsv
