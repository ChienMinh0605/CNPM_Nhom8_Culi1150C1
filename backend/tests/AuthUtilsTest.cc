#include <gtest/gtest.h>

#include "utils/AccountRules.h"
#include "utils/Jwt.h"
#include "utils/Password.h"

using namespace dcsv;

TEST(Password, HashThenVerify) {
  const std::string hash = hashPassword("matkhau123");
  EXPECT_EQ(hash.rfind("$2b$12$", 0), 0u);
  EXPECT_TRUE(verifyPassword("matkhau123", hash));
  EXPECT_FALSE(verifyPassword("matkhau124", hash));
  // Cùng mật khẩu nhưng muối khác nên mã băm khác.
  EXPECT_NE(hash, hashPassword("matkhau123"));
}

TEST(Password, BrokenHashNeverMatches) {
  EXPECT_FALSE(verifyPassword("matkhau123", ""));
  EXPECT_FALSE(verifyPassword("matkhau123", "khong-phai-bcrypt"));
}

TEST(Password, PolicyNeedsEightCharsWithLetterAndDigit) {
  EXPECT_TRUE(isValidPassword("matkhau1"));
  EXPECT_TRUE(isValidPassword("mậtkhẩu9"));
  EXPECT_FALSE(isValidPassword("mk1"));
  EXPECT_FALSE(isValidPassword("matkhaumoi"));
  EXPECT_FALSE(isValidPassword("12345678"));
  EXPECT_FALSE(isValidPassword(std::string(70, 'a') + "123"));
}

TEST(Jwt, SignThenVerify) {
  const std::string token = jwtSign(R"({"sub":7})", "bi-mat");
  EXPECT_EQ(jwtVerify(token, "bi-mat"), R"({"sub":7})");
  EXPECT_EQ(jwtVerify(token, "bi-mat-khac"), std::nullopt);
}

TEST(Jwt, RejectsTamperedOrMalformedTokens) {
  const std::string token = jwtSign(R"({"sub":7})", "bi-mat");
  const auto dot = token.find('.');
  // Đổi payload mà giữ chữ ký cũ.
  const std::string forged =
      token.substr(0, dot + 1) + "eyJzdWIiOjF9" + token.substr(token.rfind('.'));
  EXPECT_EQ(jwtVerify(forged, "bi-mat"), std::nullopt);
  // Thuật toán "none" không có chữ ký.
  EXPECT_EQ(jwtVerify("eyJhbGciOiJub25lIn0.eyJzdWIiOjd9.", "bi-mat"),
            std::nullopt);
  EXPECT_EQ(jwtVerify("abc", "bi-mat"), std::nullopt);
  EXPECT_EQ(jwtVerify(token + ".x", "bi-mat"), std::nullopt);
}

TEST(Jwt, EmptySecretSignsNothingAndAcceptsNothing) {
  EXPECT_THROW(jwtSign("{}", ""), std::invalid_argument);
  EXPECT_EQ(jwtVerify(jwtSign("{}", "x"), ""), std::nullopt);
}

TEST(AccountRules, EmailPhoneAndRoles) {
  EXPECT_EQ(normalizeEmail("  An.Nguyen@Gmail.COM "), "an.nguyen@gmail.com");
  EXPECT_TRUE(isValidEmail("an@gmail.com"));
  EXPECT_TRUE(isValidEmail("an@hcmus.edu.vn"));
  EXPECT_FALSE(isValidEmail("an@gmail"));
  EXPECT_FALSE(isValidEmail("an gmail.com"));
  EXPECT_FALSE(isValidEmail("@gmail.com"));

  EXPECT_TRUE(isValidPhone("0912345678"));
  EXPECT_FALSE(isValidPhone("912345678"));
  EXPECT_FALSE(isValidPhone("09123456789"));
  EXPECT_FALSE(isValidPhone("1912345678"));

  EXPECT_TRUE(isStaffRole("TICKET_STAFF"));
  EXPECT_FALSE(isStaffRole("MEMBER"));
  EXPECT_FALSE(isStaffRole("admin"));
}
