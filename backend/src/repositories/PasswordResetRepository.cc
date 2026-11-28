#include "repositories/PasswordResetRepository.h"

namespace dcsv {

drogon::Task<bool> PasswordResetRepository::insert(drogon::orm::DbClientPtr db,
                                                   std::string tokenHash,
                                                   long accountId, int minutes) {
  const auto result = co_await db->execSqlCoro(
      "INSERT INTO password_resets (token_hash, account_id, expires_at) "
      "SELECT $1, $2, now() + make_interval(mins => $3) WHERE NOT EXISTS ("
      "SELECT 1 FROM password_resets WHERE account_id = $2 "
      "AND created_at > now() - interval '1 minute')",
      tokenHash, accountId, minutes);
  co_return result.affectedRows() > 0;
}

drogon::Task<std::optional<long>> PasswordResetRepository::consume(
    drogon::orm::DbClientPtr db, std::string tokenHash) {
  const auto rows = co_await db->execSqlCoro(
      "UPDATE password_resets SET used_at = now() WHERE token_hash = $1 "
      "AND used_at IS NULL AND expires_at > now() RETURNING account_id",
      tokenHash);
  if (rows.empty()) co_return std::nullopt;
  co_return rows[0]["account_id"].as<long>();
}

drogon::Task<> PasswordResetRepository::setPassword(drogon::orm::DbClientPtr db,
                                                    long accountId,
                                                    std::string passwordHash) {
  co_await db->execSqlCoro(
      "UPDATE accounts SET password_hash = $1, "
      "session_version = session_version + 1 WHERE id = $2",
      passwordHash, accountId);
  co_await db->execSqlCoro(
      "UPDATE password_resets SET used_at = now() "
      "WHERE account_id = $1 AND used_at IS NULL",
      accountId);
}

}  // namespace dcsv
