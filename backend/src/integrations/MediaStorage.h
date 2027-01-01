#pragma once

#include <drogon/HttpResponse.h>

#include <string>
#include <string_view>

#include "integrations/ImageStorage.h"

namespace dcsv {

// Kho ảnh (FR13, FR16; hiện thực ImageStorage). Hiện lưu file trong thư mục
// MEDIA_DIR (mặc định /data/media, volume media_data của Docker). Muốn đổi
// sang Cloudinary thì chỉ sửa lớp này; CSDL chỉ giữ khóa do save/store trả về.
class MediaStorage : public ImageStorage {
 public:
  static const MediaStorage &defaultInstance();

  std::string store(std::string_view data) const override;
  void erase(const std::string &key) const override;

  // Lưu data dưới một khóa ngẫu nhiên khó đoán (không dùng tên file gốc) và
  // trả khóa đó. Ném std::runtime_error nếu không ghi được.
  static std::string save(std::string_view data);

  // Trả file kèm contentType, Cache-Control: private, no-store; 404 nếu không
  // còn file. range: header Range của yêu cầu, hợp lệ thì trả 206 đúng đoạn đó.
  static drogon::HttpResponsePtr response(const std::string &key,
                                          const std::string &contentType,
                                          const std::string &range = "");

  // Không còn file thì bỏ qua; lỗi chỉ ghi log vì dòng CSDL đã xóa.
  static void remove(const std::string &key);
};

using LocalMediaStorage = MediaStorage;

}  // namespace dcsv
