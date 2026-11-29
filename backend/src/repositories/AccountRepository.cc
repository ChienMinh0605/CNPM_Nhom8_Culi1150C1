#include "repositories/AccountRepository.h"

#include <drogon/drogon.h>

namespace dcsv {

namespace {

const char *COLUMNS = "id, full_name, email, phone, role, locked, session_version";

Account fromRow(const drogon::orm::Row &row) {
  Account account;
  account.id = row["id"].as<long>();
  account.fullName = row["full_name"].as<std::string>();
  account.email = row["email"].as<std::string>();
  if (!row["phone"].isNull()) account.phone = row["phone"].as<std::string>();
  account.role = roleFrom(row["role"].as<std::string>()).value();
  account.locked = row["locked"].as<bool>();
  account.sessionVersion = row["session_version"].as<int>();
  return account;
}

std::optional<Account> firstRow(const drogon::orm::Result &rows) {
  if (rows.empty()) return std::nullopt;
  return fromRow(rows[0]);
}

drogon::orm::DbClientPtr db() { return drogon::app().getDbClient(); }

}  // namespace

drogon::Task<std::optional<Account>> AccountRepository::findForLogin(
    std::string email) {
  const auto rows = co_await db()->execSqlCoro(
      std::string("SELECT ") + COLUMNS +
          ", password_hash FROM accounts WHERE lower(email) = $1",
      email);
  std::optional<Account> account = firstRow(rows);
  if (account) account->passwordHash = rows[0]["password_hash"].as<std::string>();
  co_return account;
}

drogon::Task<std::optional<Account>> AccountRepository::findById(long id) {
  co_return firstRow(co_await db()->execSqlCoro(
      std::string("SELECT ") + COLUMNS + " FROM accounts WHERE id = $1", id));
}

drogon::Task<Account> AccountRepository::insert(Account account) {
  const auto rows = co_await db()->execSqlCoro(
      std::string("INSERT INTO accounts "
                  "(full_name, email, phone, password_hash, role) "
                  "VALUES ($1, $2, NULLIF($3, ''), $4, $5) RETURNING ") +
          COLUMNS,
      account.fullName, account.email, account.phone.value_or(""),
      account.passwordHash, std::string(toString(account.role)));
  co_return fromRow(rows[0]);
}

drogon::Task<std::vector<Account>> AccountRepository::findStaff() {
  const auto rows = co_await db()->execSqlCoro(
      std::string("SELECT ") + COLUMNS +
      " FROM accounts WHERE role <> 'MEMBER' ORDER BY id");
  std::vector<Account> accounts;
  for (const auto &row : rows) accounts.push_back(fromRow(row));
  co_return accounts;
}

drogon::Task<std::optional<Account>> AccountRepository::updateStaff(
    Account account) {
  co_return firstRow(co_await db()->execSqlCoro(
      std::string("UPDATE accounts SET full_name = $1, email = $2, role = $3 "
                  "WHERE id = $4 AND role <> 'MEMBER' RETURNING ") +
          COLUMNS,
      account.fullName, account.email, std::string(toString(account.role)),
      account.id));
}

drogon::Task<std::optional<Account>> AccountRepository::setStaffLocked(
    long id, bool locked) {
  co_return firstRow(co_await db()->execSqlCoro(
      std::string("UPDATE accounts SET locked = $1, session_version = "
                  "session_version + CASE WHEN $1 THEN 1 ELSE 0 END "
                  "WHERE id = $2 AND role <> 'MEMBER' RETURNING ") +
          COLUMNS,
      locked, id));
}

drogon::Task<> AccountRepository::endSessions(long id) {
  co_await db()->execSqlCoro(
      "UPDATE accounts SET session_version = session_version + 1 "
      "WHERE id = $1",
      id);
}

}  // namespace dcsv
