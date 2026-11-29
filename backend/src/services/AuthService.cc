#include "services/AuthService.h"

#include <drogon/drogon.h>
#include <trantor/net/EventLoopThreadPool.h>

#include <chrono>

#include "repositories/AccountRepository.h"
#include "utils/DbError.h"
#include "utils/Env.h"
#include "utils/Jwt.h"
#include "utils/Password.h"

namespace dcsv {

namespace {

// Luồng riêng cho bcrypt để không chặn luồng nhận yêu cầu.
trantor::EventLoop *bcryptLoop() {
  static auto *pool = [] {
    auto *p = new trantor::EventLoopThreadPool(2, "bcrypt");
    p->start();
    return p;
  }();
  return pool->getNextLoop();
}

// hash rỗng: so với một mã băm giả, để email không có tài khoản cũng trả lời
// mất cùng thời gian và không lộ email nào đã đăng ký.
drogon::Task<bool> verifyPasswordAsync(std::string password, std::string hash) {
  co_await drogon::switchThreadCoro(bcryptLoop());
  static const std::string dummy = dcsv::hashPassword("khong-co-tai-khoan-1");
  co_return verifyPassword(password, hash.empty() ? dummy : hash) &&
            !hash.empty();
}

long long nowSeconds() {
  return std::chrono::duration_cast<std::chrono::seconds>(
             std::chrono::system_clock::now().time_since_epoch())
      .count();
}

AuthSession session(Account account) {
  Json::Value claims;
  claims["sub"] = static_cast<Json::Int64>(account.id);
  claims["ver"] = account.sessionVersion;
  claims["exp"] =
      static_cast<Json::Int64>(nowSeconds() + AuthService::TOKEN_HOURS * 3600);
  return {jwtSign(Json::FastWriter().write(claims), env("JWT_SECRET")),
          std::move(account)};
}

}  // namespace

drogon::Task<std::string> AuthService::hashPassword(std::string password) {
  co_await drogon::switchThreadCoro(bcryptLoop());
  co_return dcsv::hashPassword(password);
}

drogon::Task<AuthSession> AuthService::login(LoginRequest request) {
  const std::optional<Account> account =
      co_await AccountRepository::findForLogin(request.email);
  // Không viết co_await chung với ?: : GCC 11 hủy biến tạm hai lần (double free).
  std::string hash;
  if (account) hash = account->passwordHash;
  const bool matched = co_await verifyPasswordAsync(request.password, hash);
  if (!matched) {
    throw AccountError("INVALID_CREDENTIALS", "Email hoặc mật khẩu không đúng");
  }
  if (account->locked) {
    throw AccountError("ACCOUNT_LOCKED", "Tài khoản đã bị khóa");
  }
  co_return session(*account);
}

drogon::Task<AuthSession> AuthService::registerMember(RegisterRequest request) {
  Account account;
  account.fullName = request.fullName;
  account.email = request.email;
  account.phone = request.phone;
  account.role = Role::Member;
  account.passwordHash = co_await hashPassword(request.password);
  Account saved;
  try {
    saved = co_await AccountRepository::insert(account);
  } catch (const drogon::orm::DrogonDbException &e) {
    if (sqlState(e) == SQL_UNIQUE_VIOLATION) {
      throw AccountError("EMAIL_TAKEN", "Email này đã được dùng");
    }
    throw;
  }
  co_return session(saved);
}

drogon::Task<> AuthService::logout(long accountId) {
  co_await AccountRepository::endSessions(accountId);
}

drogon::Task<std::optional<Account>> AuthService::authenticate(
    std::string token) {
  const auto payload = jwtVerify(token, env("JWT_SECRET"));
  if (!payload) co_return std::nullopt;
  Json::Value claims;
  if (!Json::Reader().parse(*payload, claims) || !claims.isObject() ||
      !claims["sub"].isInt64() || !claims["ver"].isInt() ||
      !claims["exp"].isInt64() || claims["exp"].asInt64() <= nowSeconds()) {
    co_return std::nullopt;
  }
  const std::optional<Account> account =
      co_await AccountRepository::findById(claims["sub"].asInt64());
  if (!account || account->locked ||
      account->sessionVersion != claims["ver"].asInt()) {
    co_return std::nullopt;
  }
  co_return account;
}

}  // namespace dcsv
