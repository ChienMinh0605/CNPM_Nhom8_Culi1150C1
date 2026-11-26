#pragma once

#include <drogon/MultiPart.h>
#include <drogon/utils/coroutine.h>

#include <string>
#include <vector>

#include "models/Account.h"
#include "models/MediaAsset.h"

namespace dcsv {

// US06 – Quản lý ảnh và tài nguyên số (FR13–FR15). Chỉ Chuyên viên sưu tập
// sửa; mọi thay đổi ảnh/video cũng tính là sửa hồ sơ (FR11). Lỗi ném
// ArtifactError (xem ArtifactService.h).
class MediaService {
 public:
  // Content-Type của ảnh nếu hợp lệ (JPEG, PNG, WEBP theo magic bytes, tối
  // đa 10 MB); không thì ném INVALID_FILE nêu tên file và lý do.
  static std::string checkImage(const drogon::HttpFile &file);

  // Kiểm tất cả trước, có file sai thì không lưu file nào.
  static drogon::Task<std::vector<MediaAsset>> uploadImages(
      long artifactId, std::vector<drogon::HttpFile> files);

  static drogon::Task<MediaAsset> addVideo(long artifactId,
                                           VideoRequest request);

  // Trả mọi ảnh/video của hiện vật theo thứ tự mới.
  static drogon::Task<std::vector<MediaAsset>> reorder(
      long artifactId, MediaOrderRequest request);

  static drogon::Task<MediaAsset> update(long id, MediaUpdateRequest request);

  static drogon::Task<> remove(long id);

  // Ảnh để trả file: video thì NOT_FOUND; ảnh Nội bộ với Biên tập viên thì
  // FORBIDDEN.
  static drogon::Task<MediaAsset> imageForViewer(long id, Role viewer);
};

}  // namespace dcsv
