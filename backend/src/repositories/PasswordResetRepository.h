#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>

namespace dcsv {

// Bảng password_resets (FR04). Chỉ lưu mã băm của token.
class PasswordResetRepository {
 public:
  // Lưu liên kết mới hạn minutes phút, trừ khi tài khoản vừa xin liên kết
  // trong 1 phút qua (chặn gửi thư dồn dập). Trả false nếu không lưu.
  static drogon::Task<bool> insert(drogon::orm::DbClientPtr db,
                                   std::string tokenHash, long accountId,
                                   int minutes);

  // Đánh dấu đã dùng nếu còn hạn và chưa dùng; trả id tài khoản, nullopt
  // nếu không dùng được.
  static drogon::Task<std::optional<long>> consume(drogon::orm::DbClientPtr db,
                                                   std::string tokenHash);

  // Đặt mật khẩu mới, kết thúc mọi phiên đăng nhập (FR03) và hủy các liên
  // kết đặt lại còn lại của tài khoản.
  static drogon::Task<> setPassword(drogon::orm::DbClientPtr db, long accountId,
                                    std::string passwordHash);
};

}  // namespace dcsv
