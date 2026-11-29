#include "utils/MediaRules.h"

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
