#include "models/Account.h"

#include "utils/AccountRules.h"
#include "utils/Password.h"

namespace dcsv {

namespace {

// Trường chuỗi của body JSON, "" nếu thiếu hoặc không phải chuỗi.
std::string stringField(const Json::Value &body, const char *name) {
  return body.isObject() && body[name].isString() ? body[name].asString() : "";
}

// Lý do họ tên hoặc email không hợp lệ; "" nếu hợp lệ.
std::string nameAndEmailProblem(const std::string &fullName,
                                const std::string &email) {
  if (fullName.empty() || fullName.size() > 100) {
    return "Họ tên không được để trống và tối đa 100 ký tự";
  }
  if (!isValidEmail(email)) return "Email không hợp lệ";
  return "";
}

const char *PASSWORD_RULE = "Mật khẩu từ 8 đến 72 ký tự, có cả chữ và số";

}  // namespace

const char *toString(Role role) {
  switch (role) {
    case Role::Admin: return "ADMIN";
    case Role::Manager: return "MANAGER";
    case Role::Curator: return "CURATOR";
    case Role::Editor: return "EDITOR";
    case Role::TicketStaff: return "TICKET_STAFF";
    case Role::Member: return "MEMBER";
  }
  return "";
}

std::optional<Role> roleFrom(const std::string &text) {
  for (const Role role : {Role::Admin, Role::Manager, Role::Curator,
                          Role::Editor, Role::TicketStaff, Role::Member}) {
    if (text == toString(role)) return role;
  }
  return std::nullopt;
}

Json::Value Account::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["fullName"] = fullName;
  json["email"] = email;
  json["phone"] = phone ? Json::Value(*phone) : Json::Value();
  json["role"] = toString(role);
  json["locked"] = locked;
  return json;
}

std::optional<LoginRequest> LoginRequest::fromJson(const Json::Value &body,
                                                   std::string *error) {
  LoginRequest request{normalizeEmail(stringField(body, "email")),
                       stringField(body, "password")};
  if (request.email.empty() || request.password.empty()) {
    *error = "Cần nhập email và mật khẩu";
    return std::nullopt;
  }
  return request;
}

std::optional<RegisterRequest> RegisterRequest::fromJson(
    const Json::Value &body, std::string *error) {
  RegisterRequest request{trim(stringField(body, "fullName")),
                          normalizeEmail(stringField(body, "email")),
                          trim(stringField(body, "phone")),
                          stringField(body, "password")};
  *error = nameAndEmailProblem(request.fullName, request.email);
  if (error->empty() && !isValidPhone(request.phone)) {
    *error = "Số điện thoại gồm 10 chữ số, bắt đầu bằng 0";
  }
  if (error->empty() && !isValidPassword(request.password)) {
    *error = PASSWORD_RULE;
  }
  if (!error->empty()) return std::nullopt;
  return request;
}

std::optional<StaffAccountRequest> StaffAccountRequest::fromJson(
    const Json::Value &body, std::string *error, bool withPassword) {
  StaffAccountRequest request;
  request.fullName = trim(stringField(body, "fullName"));
  request.email = normalizeEmail(stringField(body, "email"));
  const std::string role = stringField(body, "role");
  *error = nameAndEmailProblem(request.fullName, request.email);
  if (error->empty() && !isStaffRole(role)) {
    *error = "Vai trò phải là một trong 5 vai trò nhân viên";
  }
  if (error->empty() && withPassword) {
    request.password = stringField(body, "password");
    if (!isValidPassword(request.password)) *error = PASSWORD_RULE;
  }
  if (!error->empty()) return std::nullopt;
  request.role = *roleFrom(role);
  return request;
}

Json::Value AuthSession::toJson() const {
  Json::Value json;
  json["token"] = token;
  json["account"] = account.toJson();
  return json;
}

}  // namespace dcsv
