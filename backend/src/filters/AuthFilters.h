#pragma once

#include <drogon/HttpFilter.h>

#include <set>

#include "models/Account.h"

// Bộ lọc kiểm tra đăng nhập và vai trò trước khi vào controller (NFR03).
// Gắn vào route bằng tên lớp, ví dụ:
//   ADD_METHOD_TO(X::create, "/api/v1/x", drogon::Post, "dcsv::ManagerOnly");
//
// Chưa đăng nhập, token hết hạn, tài khoản bị khóa hoặc đã đăng xuất: 401.
// Đăng nhập nhưng sai vai trò: 403. Qua được thì tài khoản nằm trong
// req->attributes() dưới khóa "account" (xem currentAccount).
//
// Cần thêm nhóm vai trò khác (ví dụ hiện vật cho QL, CV, BTV) thì thêm một
// lớp như dưới đây, và viết doFilter trong AuthFilters.cc: Drogon chỉ đăng
// ký được bộ lọc có thân hàm nằm trong file .cc.

namespace dcsv {

// roles rỗng: chỉ cần đăng nhập. Tham số truyền theo giá trị vì coroutine
// có thể chạy lâu hơn biến của nơi gọi.
drogon::Task<drogon::HttpResponsePtr> requireRoles(drogon::HttpRequestPtr req,
                                                   std::set<Role> roles);

// Tài khoản đã qua bộ lọc.
inline const Account &currentAccount(const drogon::HttpRequestPtr &req) {
  return req->attributes()->get<Account>("account");
}

// Mọi tài khoản đã đăng nhập.
class LoggedIn : public drogon::HttpCoroFilter<LoggedIn> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class AdminOnly : public drogon::HttpCoroFilter<AdminOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class ManagerOnly : public drogon::HttpCoroFilter<ManagerOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class CuratorOnly : public drogon::HttpCoroFilter<CuratorOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class EditorOnly : public drogon::HttpCoroFilter<EditorOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

// Quản lý, Chuyên viên sưu tập, Biên tập viên: những vai trò làm nội dung
// (xem hiện vật, khu trưng bày).
class ContentStaff : public drogon::HttpCoroFilter<ContentStaff> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

// Quản lý và Biên tập viên: xem trước triển lãm (FR22).
class ReviewStaff : public drogon::HttpCoroFilter<ReviewStaff> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class TicketStaffOnly : public drogon::HttpCoroFilter<TicketStaffOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

class MemberOnly : public drogon::HttpCoroFilter<MemberOnly> {
 public:
  drogon::Task<drogon::HttpResponsePtr> doFilter(
      const drogon::HttpRequestPtr &req) override;
};

}  // namespace dcsv
