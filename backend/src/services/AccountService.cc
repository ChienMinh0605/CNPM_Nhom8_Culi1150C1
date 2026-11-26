#include "services/AccountService.h"

#include <drogon/orm/Exception.h>

#include "repositories/AccountRepository.h"
#include "services/AuthService.h"
#include "utils/DbError.h"

namespace dcsv {

namespace {

[[noreturn]] void rethrowEmailTaken(const drogon::orm::DrogonDbException &e) {
  if (sqlState(e) == SQL_UNIQUE_VIOLATION) {
    throw AccountError("EMAIL_TAKEN", "Email này đã được dùng");
  }
  throw;
}

Account orNotFound(std::optional<Account> account) {
  if (!account) {
    throw AccountError("NOT_FOUND", "Không tìm thấy tài khoản nhân viên");
  }
  return *account;
}

Account fromRequest(long id, const StaffAccountRequest &request) {
  Account account;
  account.id = id;
  account.fullName = request.fullName;
  account.email = request.email;
  account.role = request.role;
  return account;
}

}  // namespace

drogon::Task<std::vector<Account>> AccountService::listStaff() {
  co_return co_await AccountRepository::findStaff();
}

drogon::Task<Account> AccountService::createStaff(StaffAccountRequest request) {
  Account account = fromRequest(0, request);
  account.passwordHash = co_await AuthService::hashPassword(request.password);
  try {
    co_return co_await AccountRepository::insert(account);
  } catch (const drogon::orm::DrogonDbException &e) {
    rethrowEmailTaken(e);
  }
}

drogon::Task<Account> AccountService::updateStaff(Account actor, long id,
                                                  StaffAccountRequest request) {
  if (actor.id == id && actor.role != request.role) {
    throw AccountError("CANNOT_CHANGE_SELF",
                       "Không thể tự đổi vai trò của chính mình");
  }
  try {
    co_return orNotFound(
        co_await AccountRepository::updateStaff(fromRequest(id, request)));
  } catch (const drogon::orm::DrogonDbException &e) {
    rethrowEmailTaken(e);
  }
}

drogon::Task<Account> AccountService::setLocked(long actorId, long id,
                                                bool locked) {
  if (actorId == id) {
    throw AccountError("CANNOT_CHANGE_SELF",
                       "Không thể tự khóa tài khoản của chính mình");
  }
  co_return orNotFound(co_await AccountRepository::setStaffLocked(id, locked));
}

}  // namespace dcsv
