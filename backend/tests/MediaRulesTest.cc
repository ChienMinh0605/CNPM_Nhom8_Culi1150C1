#include <gtest/gtest.h>

#include <string>

#include "utils/MediaRules.h"

using namespace dcsv;

namespace {

const std::string JPEG("\xFF\xD8\xFF\xE0\x00\x10JFIF", 10);
const std::string PNG("\x89PNG\r\n\x1A\n\x00\x00", 10);
const std::string WEBP("RIFF\x24\x00\x00\x00WEBPVP8 ", 16);

}  // namespace

TEST(MediaRules, DetectsImageByMagicBytes) {
  EXPECT_EQ(detectImageType(JPEG), "image/jpeg");
  EXPECT_EQ(detectImageType(PNG), "image/png");
  EXPECT_EQ(detectImageType(WEBP), "image/webp");
}

TEST(MediaRules, RejectsOtherFormatsAndShortData) {
  EXPECT_FALSE(detectImageType(""));
  EXPECT_FALSE(detectImageType("GIF89a......"));
  EXPECT_FALSE(detectImageType("%PDF-1.7"));
  EXPECT_FALSE(detectImageType("RIFF\x24\x00\x00\x00WAVE"));  // âm thanh WAV
  EXPECT_FALSE(detectImageType(std::string("\xFF\xD8", 2)));
}

TEST(MediaRules, ImageProblemChecksSizeLimit) {
  EXPECT_EQ(imageProblem(PNG), "");
  std::string big = PNG;
  big.resize(MAX_IMAGE_BYTES, '\0');
  EXPECT_EQ(imageProblem(big), "");  // đúng 10 MB vẫn nhận
  big.push_back('\0');
  EXPECT_NE(imageProblem(big), "");
  EXPECT_NE(imageProblem("không phải ảnh"), "");
}

TEST(MediaRules, ReadsYoutubeIdFromCommonUrls) {
  const std::string id = "dQw4w9WgXcQ";
  for (const std::string url : {
           "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
           "https://youtube.com/watch?v=dQw4w9WgXcQ&t=42s",
           "https://m.youtube.com/watch?feature=share&v=dQw4w9WgXcQ",
           "http://youtu.be/dQw4w9WgXcQ",
           "https://youtu.be/dQw4w9WgXcQ?si=abc",
           "https://www.youtube.com/embed/dQw4w9WgXcQ",
           "https://youtube.com/shorts/dQw4w9WgXcQ",
           "youtube.com/watch?v=dQw4w9WgXcQ",
           "  https://www.youtube.com/watch?v=dQw4w9WgXcQ  ",
       }) {
    EXPECT_EQ(youtubeIdFrom(url), id) << url;
  }
  EXPECT_EQ(youtubeIdFrom("https://youtu.be/a-b_c1234XY"), "a-b_c1234XY");
}

TEST(MediaRules, RejectsNonYoutubeOrBadId) {
  for (const std::string url : {
           "",
           "https://vimeo.com/123456789",
           "https://www.youtube.com/watch?v=short",
           "https://www.youtube.com/watch?v=dQw4w9WgXcQextra",
           "https://www.youtube.com/watch?vv=dQw4w9WgXcQ",
           "https://www.youtube.com/channel/UC1234567890",
           "https://youtube.com.evil.vn/watch?v=dQw4w9WgXcQ",
           "https://evil.vn/youtu.be/dQw4w9WgXcQ",
       }) {
    EXPECT_FALSE(youtubeIdFrom(url)) << url;
  }
}
