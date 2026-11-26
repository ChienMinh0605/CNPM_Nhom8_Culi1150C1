#pragma once

#include <drogon/MultiPart.h>
#include <drogon/utils/coroutine.h>

#include "models/Zone.h"

namespace dcsv {

// US07 – Quản lý khu trưng bày (FR16): phần có đụng tới kho ảnh. Xem và sửa
// tên khu thì controller gọi thẳng ZoneRepository. Lỗi ném ArtifactError.
class ZoneService {
 public:
  // Khu còn hiện vật: ZONE_HAS_ARTIFACTS. Xóa luôn ảnh bìa.
  static drogon::Task<> remove(long id);

  // Cùng quy tắc ảnh như ảnh hiện vật; ảnh bìa cũ bị xóa.
  static drogon::Task<Zone> setCover(long id, drogon::HttpFile file);
};

}  // namespace dcsv
