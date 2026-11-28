#pragma once

#include <string>

#include "services/AuthService.h"
#include "utils/ApiResponse.h"

namespace dcsv {

// Đổi AccountError thành mã HTTP theo docs/thiet-ke/api.md.
inline drogon::HttpResponsePtr accountErrorResponse(const AccountError &e) {
  const auto status = e.code == "INVALID_CREDENTIALS" ? drogon::k401Unauthorized
                      : e.code == "ACCOUNT_LOCKED"    ? drogon::k403Forbidden
                      : e.code == "NOT_FOUND"         ? drogon::k404NotFound
                      : e.code == "INVALID_TOKEN"     ? drogon::k400BadRequest
                                                      : drogon::k409Conflict;
  return makeError(status, e.code, e.what());
}

inline drogon::HttpResponsePtr invalidInput(const std::string &message) {
  return makeError(drogon::k400BadRequest, "INVALID_INPUT", message);
}

}  // namespace dcsv
