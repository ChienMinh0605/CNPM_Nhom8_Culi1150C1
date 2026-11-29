#include "utils/Jwt.h"

#include <openssl/crypto.h>
#include <openssl/evp.h>
#include <openssl/hmac.h>

#include <stdexcept>

namespace dcsv {

namespace {

const char *ALPHABET =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";

// Base64 dạng URL, không có dấu '=' ở cuối (RFC 7515).
std::string base64Url(const std::string &data) {
  std::string out;
  unsigned int buffer = 0;
  int bits = 0;
  for (const unsigned char c : data) {
    buffer = (buffer << 8) | c;
    bits += 8;
    while (bits >= 6) {
      bits -= 6;
      out += ALPHABET[(buffer >> bits) & 0x3F];
    }
  }
  if (bits > 0) out += ALPHABET[(buffer << (6 - bits)) & 0x3F];
  return out;
}

std::optional<std::string> fromBase64Url(const std::string &text) {
  std::string out;
  unsigned int buffer = 0;
  int bits = 0;
  for (const char c : text) {
    const char *pos = std::char_traits<char>::find(ALPHABET, 64, c);
    if (pos == nullptr) return std::nullopt;
    buffer = (buffer << 6) | static_cast<unsigned int>(pos - ALPHABET);
    bits += 6;
    if (bits >= 8) {
      bits -= 8;
      out += static_cast<char>((buffer >> bits) & 0xFF);
    }
  }
  return out;
}

std::string hmacSha256(const std::string &data, const std::string &secret) {
  unsigned char digest[EVP_MAX_MD_SIZE];
  unsigned int length = 0;
  HMAC(EVP_sha256(), secret.data(), static_cast<int>(secret.size()),
       reinterpret_cast<const unsigned char *>(data.data()), data.size(), digest,
       &length);
  return std::string(reinterpret_cast<char *>(digest), length);
}

// Chỉ nhận đúng phần đầu này, để không ai đổi được thuật toán (ví dụ "none").
const std::string HEADER = base64Url(R"({"alg":"HS256","typ":"JWT"})");

}  // namespace

std::string jwtSign(const std::string &payloadJson, const std::string &secret) {
  if (secret.empty()) throw std::invalid_argument("Chưa đặt JWT_SECRET");
  const std::string signingInput = HEADER + '.' + base64Url(payloadJson);
  return signingInput + '.' + base64Url(hmacSha256(signingInput, secret));
}

std::optional<std::string> jwtVerify(const std::string &token,
                                     const std::string &secret) {
  if (secret.empty()) return std::nullopt;
  const auto first = token.find('.');
  const auto second = token.find('.', first + 1);
  if (first == std::string::npos || second == std::string::npos ||
      token.find('.', second + 1) != std::string::npos) {
    return std::nullopt;
  }
  if (token.compare(0, first, HEADER) != 0 || first != HEADER.size()) {
    return std::nullopt;
  }
  const std::string signingInput = token.substr(0, second);
  const std::string expected = base64Url(hmacSha256(signingInput, secret));
  const std::string received = token.substr(second + 1);
  // So sánh thời gian cố định để không lộ chữ ký qua thời gian phản hồi.
  if (received.size() != expected.size() ||
      CRYPTO_memcmp(received.data(), expected.data(), expected.size()) != 0) {
    return std::nullopt;
  }
  return fromBase64Url(token.substr(first + 1, second - first - 1));
}

}  // namespace dcsv
