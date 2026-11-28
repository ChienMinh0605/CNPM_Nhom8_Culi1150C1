#include "utils/Password.h"

#include <openssl/sha.h>

#include <crypt.h>
#include <openssl/crypto.h>

#include <cctype>
#include <memory>
#include <stdexcept>

namespace dcsv {

namespace {

// 2^12 vòng: khoảng 0,2 giây mỗi lần băm, đủ chậm để dò mật khẩu rất tốn.
constexpr unsigned long BCRYPT_COST = 12;

}  // namespace

std::string hashPassword(const std::string &password) {
  char salt[CRYPT_GENSALT_OUTPUT_SIZE];
  if (crypt_gensalt_rn("$2b$", BCRYPT_COST, nullptr, 0, salt, sizeof(salt)) ==
      nullptr) {
    throw std::runtime_error("Không tạo được muối bcrypt");
  }
  // crypt_data khoảng 32 KB nên cấp trên heap, không để trên stack.
  auto data = std::make_unique<crypt_data>();
  const char *hash =
      crypt_rn(password.c_str(), salt, data.get(), sizeof(crypt_data));
  if (hash == nullptr || hash[0] == '*') {
    throw std::runtime_error("Không băm được mật khẩu");
  }
  return hash;
}

bool verifyPassword(const std::string &password, const std::string &hash) {
  auto data = std::make_unique<crypt_data>();
  const char *result =
      crypt_rn(password.c_str(), hash.c_str(), data.get(), sizeof(crypt_data));
  if (result == nullptr || result[0] == '*') return false;
  const std::string computed = result;
  return computed.size() == hash.size() &&
         CRYPTO_memcmp(computed.data(), hash.data(), hash.size()) == 0;
}

bool isValidPassword(const std::string &password) {
  if (password.size() < 8 || password.size() > 72) return false;
  bool letter = false;
  bool digit = false;
  for (const unsigned char c : password) {
    if (std::isdigit(c)) digit = true;
    // Byte >= 0x80 là một phần chữ có dấu (UTF-8), cũng tính là chữ.
    if (std::isalpha(c) || c >= 0x80) letter = true;
  }
  return letter && digit;
}

std::string sha256Hex(const std::string &text) {
  unsigned char digest[SHA256_DIGEST_LENGTH];
  SHA256(reinterpret_cast<const unsigned char *>(text.data()), text.size(), digest);
  static const char *HEX = "0123456789abcdef";
  std::string out;
  for (const unsigned char byte : digest) {
    out.push_back(HEX[byte >> 4]);
    out.push_back(HEX[byte & 0x0F]);
  }
  return out;
}

}  // namespace dcsv
