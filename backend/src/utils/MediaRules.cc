#include "utils/MediaRules.h"

#include <algorithm>
#include <regex>

#include "utils/AccountRules.h"

namespace dcsv {

std::optional<std::string> detectImageType(std::string_view data) {
  auto startsWith = [&](std::size_t at, std::string_view magic) {
    return data.size() >= at + magic.size() && data.substr(at, magic.size()) == magic;
  };
  if (startsWith(0, "\xFF\xD8\xFF")) return "image/jpeg";
  if (startsWith(0, "\x89PNG\r\n\x1A\n")) return "image/png";
  if (startsWith(0, "RIFF") && startsWith(8, "WEBP")) return "image/webp";
  return std::nullopt;
}

std::string imageProblem(std::string_view data) {
  if (data.size() > MAX_IMAGE_BYTES) return "ảnh lớn hơn 10 MB";
  if (!detectImageType(data)) return "chỉ nhận ảnh JPEG, PNG hoặc WEBP";
  return "";
}

std::string audioProblem(std::string_view data) {
  if (data.size() > MAX_IMAGE_BYTES) return "file lớn hơn 10 MB";
  // Thẻ ID3 ở đầu, hoặc vào thẳng khung MPEG Layer III.
  const bool mp3 =
      data.substr(0, 3) == "ID3" ||
      (data.size() > 1 && static_cast<unsigned char>(data[0]) == 0xFF &&
       (static_cast<unsigned char>(data[1]) & 0xE6) == 0xE2);
  return mp3 ? "" : "chỉ nhận file MP3";
}

std::optional<std::pair<std::size_t, std::size_t>> byteRange(
    const std::string &header, std::size_t size) {
  static const std::regex pattern(R"(bytes=(\d{0,15})-(\d{0,15}))");
  std::smatch match;
  if (size == 0 || !std::regex_match(header, match, pattern)) return std::nullopt;
  const std::string first = match[1], last = match[2];
  if (first.empty()) {  // "-n": n byte cuối
    if (last.empty() || std::stoull(last) == 0) return std::nullopt;
    const std::size_t length = std::min<std::size_t>(std::stoull(last), size);
    return std::make_pair(size - length, length);
  }
  const std::size_t from = std::stoull(first);
  const std::size_t to =
      last.empty() ? size - 1 : std::min<std::size_t>(std::stoull(last), size - 1);
  if (from > to) return std::nullopt;
  return std::make_pair(from, to - from + 1);
}

std::optional<std::string> youtubeIdFrom(const std::string &url) {
  static const std::regex pattern(
      R"(^(?:https?://)?(?:(?:www|m)\.)?)"
      R"((?:youtube\.com/(?:watch\?(?:[^#]*&)?v=|embed/|shorts/)|youtu\.be/))"
      R"(([A-Za-z0-9_-]{11})(?:[?&#/].*)?$)",
      std::regex::icase);
  std::smatch match;
  const std::string text = trim(url);
  if (!std::regex_match(text, match, pattern)) return std::nullopt;
  return match[1].str();
}

}  // namespace dcsv
