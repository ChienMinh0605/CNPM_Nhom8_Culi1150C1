#include "filters/AuthFilters.h"

#include "services/AuthService.h"
#include "utils/ApiResponse.h"

namespace dcsv {

drogon::Task<drogon::HttpResponsePtr> requireRoles(drogon::HttpRequestPtr req,
                                                   std::set<Role> roles) {
  const std::string &header = req->getHeader("Authorization");
  const std::string prefix = "Bearer ";
  // Không viết co_await chung với ?: : GCC 11 hủy biến tạm hai lần (double free).
  std::optional<Account> account;
  if (header.rfind(prefix, 0) == 0) {
    const std::string token = header.substr(prefix.size());
    account = co_await AuthService::authenticate(token);
  }
  if (!account) {
    co_return makeError(drogon::k401Unauthorized, "UNAUTHENTICATED",
                        "Bạn cần đăng nhập, hoặc phiên đăng nhập đã hết hạn");
  }
  if (!roles.empty() && roles.count(account->role) == 0) {
    co_return makeError(drogon::k403Forbidden, "FORBIDDEN",
                        "Bạn không có quyền thực hiện thao tác này");
  }
  req->attributes()->insert("account", *account);
  co_return nullptr;
}

// Trả thẳng Task, không co_await: GCC 11 trong image Drogon lỗi biên dịch
// khi co_await kèm danh sách {...}.
drogon::Task<drogon::HttpResponsePtr> LoggedIn::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {});
}

drogon::Task<drogon::HttpResponsePtr> AdminOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Admin});
}

drogon::Task<drogon::HttpResponsePtr> ManagerOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Manager});
}

drogon::Task<drogon::HttpResponsePtr> CuratorOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Curator});
}

drogon::Task<drogon::HttpResponsePtr> EditorOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Editor});
}

drogon::Task<drogon::HttpResponsePtr> ContentStaff::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Manager, Role::Curator, Role::Editor});
}

drogon::Task<drogon::HttpResponsePtr> ReviewStaff::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Manager, Role::Editor});
}

drogon::Task<drogon::HttpResponsePtr> TicketStaffOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::TicketStaff});
}

drogon::Task<drogon::HttpResponsePtr> MemberOnly::doFilter(
    const drogon::HttpRequestPtr &req) {
  return requireRoles(req, {Role::Member});
}

}  // namespace dcsv
