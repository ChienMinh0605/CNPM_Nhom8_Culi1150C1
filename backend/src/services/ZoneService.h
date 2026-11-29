#pragma once

#include <drogon/MultiPart.h>
#include <drogon/utils/coroutine.h>

#include <string>
#include <utility>
#include <vector>

#include "models/Zone.h"

namespace dcsv {

// US07 – Quản lý khu trưng bày (FR16). Lỗi ném ArtifactError.
class ZoneService {
 public:
  static drogon::Task<std::vector<Zone>> list();

  static drogon::Task<Zone> update(long id, ZoneRequest request);

  // Khu còn hiện vật: ZONE_HAS_ARTIFACTS. Xóa luôn ảnh bìa.
  static drogon::Task<> remove(long id);

  // Cùng quy tắc ảnh như ảnh hiện vật; ảnh bìa cũ bị xóa.
  static drogon::Task<Zone> setCover(long id, drogon::HttpFile file);

  // { khóa file, Content-Type } của ảnh bìa.
  static drogon::Task<std::pair<std::string, std::string>> cover(long id);
};

}  // namespace dcsv
