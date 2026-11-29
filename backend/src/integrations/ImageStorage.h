#pragma once

#include <string>
#include <string_view>

namespace dcsv {

// Giao diện trừu tượng kho lưu trữ ảnh (FR13, FR16).
// Không phụ thuộc Drogon để tách khỏi hạ tầng lưu file cục bộ / đám mây.
class ImageStorage {
 public:
  virtual ~ImageStorage() = default;

  virtual std::string store(std::string_view data) const = 0;
  virtual void erase(const std::string &key) const = 0;
};

}  // namespace dcsv
