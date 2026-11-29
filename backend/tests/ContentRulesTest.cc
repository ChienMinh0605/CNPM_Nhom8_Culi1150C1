#include <gtest/gtest.h>

#include <string>

#include "utils/ContentRules.h"

using namespace dcsv;

TEST(ContentRules, CountsCodePointsNotBytes) {
  EXPECT_EQ(countCodePoints(""), 0u);
  EXPECT_EQ(countCodePoints("abc"), 3u);
  const std::string vietnamese = "Trống đồng";  // ố, đ là 2–3 byte
  EXPECT_GT(vietnamese.size(), 10u);
  EXPECT_EQ(countCodePoints(vietnamese), 10u);
  EXPECT_EQ(countCodePoints("\xF0\x9F\x8F\xBA"), 1u);  // 🏺, 4 byte
}

TEST(ContentRules, FindsEmbeddedMediaIds) {
  const auto ids = embeddedMediaIds(
      "# Tiêu đề\n![Mặt trống](media:12) và ![](media:3)\n"
      "![lại](media:12) media: media:x ![](media:7)");
  EXPECT_EQ(ids, (std::set<long>{3, 7, 12}));
  EXPECT_TRUE(embeddedMediaIds("Không có ảnh").empty());
  EXPECT_EQ(embeddedMediaIds("media:1234567890123456789"), (std::set<long>{0}));
}
