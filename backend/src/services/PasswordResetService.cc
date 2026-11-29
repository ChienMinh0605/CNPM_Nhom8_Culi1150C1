#include "services/PasswordResetService.h"

#include <drogon/drogon.h>

#include "integrations/Mailer.h"
#include "repositories/AccountRepository.h"
#include "repositories/PasswordResetRepository.h"
#include "services/AuthService.h"
#include "utils/DbCommit.h"
#include "utils/Env.h"
#include "utils/Password.h"

namespace dcsv {

const PasswordResetService &PasswordResetService::defaultInstance() {
  static const PasswordResetService instance(Mailer::defaultInstance());
  return instance;
}

drogon::Task<> PasswordResetService::requestResetCoro(
    ForgotPasswordRequest request) const {
  const std::optional<Account> account =
      co_await AccountRepository::findForLogin(request.email);
  if (!account || account->locked) co_return;
  unsigned char random[32];
  if (!drogon::utils::secureRandomBytes(random, sizeof random)) {
    throw std::runtime_error("Không tạo được token đặt lại mật khẩu");
  }
  const std::string token =
      drogon::utils::binaryStringToHex(random, sizeof random, true);
  const bool saved = co_await PasswordResetRepository::insert(
      drogon::app().getDbClient(), sha256Hex(token), account->id, LINK_MINUTES);
  if (!saved) co_return;
  const std::string link = env("FRONTEND_URL", "http://localhost:5180") +
                           "/#/dat-lai-mat-khau?token=" + token;
  emailSender_.send(
      passwordResetMail(account->email, account->fullName, link, LINK_MINUTES));
}

drogon::Task<> PasswordResetService::requestReset(ForgotPasswordRequest request) {
  co_await defaultInstance().requestResetCoro(std::move(request));
}

drogon::Task<> PasswordResetService::resetPasswordCoro(
    ResetPasswordRequest request) const {
  // Băm trước, ngoài giao dịch: bcrypt chạy ở luồng riêng khoảng 0,2 giây.
  const std::string hash = co_await AuthService::hashPassword(request.password);
  auto tx = co_await drogon::app().getDbClient()->newTransactionCoro();
  const std::optional<long> accountId =
      co_await PasswordResetRepository::consume(tx, sha256Hex(request.token));
  if (!accountId) {
    tx->rollback();
    throw AccountError("INVALID_TOKEN",
                       "Liên kết đặt lại mật khẩu không đúng, đã dùng hoặc đã "
                       "hết hạn. Hãy yêu cầu liên kết mới.");
  }
  co_await PasswordResetRepository::setPassword(tx, *accountId, hash);
  co_await commit(std::move(tx));
}

drogon::Task<> PasswordResetService::resetPassword(ResetPasswordRequest request) {
  co_await defaultInstance().resetPasswordCoro(std::move(request));
}

}  // namespace dcsv
