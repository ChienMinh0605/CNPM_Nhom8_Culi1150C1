#pragma once

#include <optional>
#include <string>

namespace dcsv {

// JWT HS256 tối giản: chỉ ký và kiểm chữ ký. payload là chuỗi JSON; kiểm tra
// hạn (exp) và nội dung là việc của AuthService.

// Ném std::invalid_argument nếu secret rỗng.
std::string jwtSign(const std::string &payloadJson, const std::string &secret);

// Trả payload nếu token đúng dạng, đúng thuật toán HS256 và đúng chữ ký.
// secret rỗng thì luôn trả nullopt, để không ai tự ký được token.
std::optional<std::string> jwtVerify(const std::string &token,
                                     const std::string &secret);

}  // namespace dcsv
