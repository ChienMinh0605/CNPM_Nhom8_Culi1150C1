#include "integrations/MediaStorage.h"

#include <drogon/drogon.h>

#include <filesystem>
#include <fstream>
#include <stdexcept>

#include "utils/ApiResponse.h"
#include "utils/Env.h"
#include "utils/MediaRules.h"

namespace dcsv {

namespace {

namespace fs = std::filesystem;

// Khóa chỉ gồm chữ số hệ 16 nên không thể trỏ ra ngoài thư mục kho.
bool isKey(const std::string &key) {
  return !key.empty() &&
         key.find_first_not_of("0123456789abcdef") == std::string::npos;
}

fs::path pathOf(const std::string &key) {
  return fs::path(env("MEDIA_DIR", "/data/media")) / key;
}

}  // namespace

const MediaStorage &MediaStorage::defaultInstance() {
  static const MediaStorage instance;
  return instance;
}

std::string MediaStorage::store(std::string_view data) const {
  unsigned char random[16];
  if (!drogon::utils::secureRandomBytes(random, sizeof random)) {
    throw std::runtime_error("Không tạo được khóa ngẫu nhiên cho ảnh");
  }
  const std::string key =
      drogon::utils::binaryStringToHex(random, sizeof random, true);
  const fs::path path = pathOf(key);
  fs::create_directories(path.parent_path());
  std::ofstream out(path, std::ios::binary);
  out.write(data.data(), static_cast<std::streamsize>(data.size()));
  out.close();
  if (!out) {
    std::error_code ignored;
    fs::remove(path, ignored);
    throw std::runtime_error("Không ghi được ảnh vào " + path.string());
  }
  return key;
}

void MediaStorage::erase(const std::string &key) const {
  if (!isKey(key)) return;
  std::error_code error;
  fs::remove(pathOf(key), error);
  if (error) LOG_WARN << "Không xóa được ảnh " << key << ": " << error.message();
}

std::string MediaStorage::save(std::string_view data) {
  return defaultInstance().store(data);
}

drogon::HttpResponsePtr MediaStorage::response(const std::string &key,
                                               const std::string &contentType,
                                               const std::string &range) {
  std::error_code error;
  if (!isKey(key) || !fs::is_regular_file(pathOf(key), error)) {
    return makeError(drogon::k404NotFound, "NOT_FOUND", "Không tìm thấy file");
  }
  const std::string path = pathOf(key).string();
  const auto part = byteRange(range, fs::file_size(path));
  auto resp =
      part ? drogon::HttpResponse::newFileResponse(path, part->first, part->second,
                                                   true, "", drogon::CT_CUSTOM,
                                                   contentType)
           : drogon::HttpResponse::newFileResponse(path, "", drogon::CT_CUSTOM,
                                                   contentType);
  resp->addHeader("Accept-Ranges", "bytes");
  resp->addHeader("Cache-Control", "private, no-store");
  resp->addHeader("X-Content-Type-Options", "nosniff");
  return resp;
}

void MediaStorage::remove(const std::string &key) {
  defaultInstance().erase(key);
}

}  // namespace dcsv
