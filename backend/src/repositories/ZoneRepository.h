#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "models/Zone.h"

namespace dcsv {

// Bảng zones (FR16).
class ZoneRepository {
 public:
  // Theo sort_order, kèm số hiện vật mỗi khu.
  static drogon::Task<std::vector<Zone>> findAll();
  static drogon::Task<std::optional<Zone>> findById(long id);
  static drogon::Task<std::optional<Zone>> update(long id, ZoneRequest request);

  // Trả khóa ảnh bìa ("" nếu không có) để xóa file; nullopt nếu không có
  // khu. Ném lỗi khóa ngoại nếu khu còn hiện vật.
  static drogon::Task<std::optional<std::string>> remove(long id);

  // Đặt ảnh bìa mới, trả khóa ảnh bìa cũ ("" nếu chưa có); nullopt nếu không
  // có khu.
  static drogon::Task<std::optional<std::string>> setCover(
      long id, std::string fileKey, std::string contentType);

  // { khóa file, Content-Type } của ảnh bìa; nullopt nếu không có.
  static drogon::Task<std::optional<std::pair<std::string, std::string>>>
  findCover(long id);

  // Cấp số thứ tự mã hiện vật tiếp theo của khu (FR10), khóa dòng khu tới hết
  // giao dịch db. Trả { mã khu, số thứ tự }; nullopt nếu không có khu.
  static drogon::Task<std::optional<std::pair<std::string, int>>> takeSequence(
      drogon::orm::DbClientPtr db, long id);
};

}  // namespace dcsv
