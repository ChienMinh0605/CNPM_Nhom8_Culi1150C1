#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <vector>

#include "models/MediaAsset.h"

namespace dcsv {

// Bảng media_assets (FR13–FR15). Các hàm nhận db để chạy được trong cùng
// một giao dịch với ArtifactRepository::markEdited.
class MediaAssetRepository {
 public:
  // Theo thứ tự hiển thị. internal = false: chỉ ảnh/video Công khai.
  static drogon::Task<std::vector<MediaAsset>> findByArtifact(
      drogon::orm::DbClientPtr db, long artifactId, bool internal);

  static drogon::Task<std::optional<MediaAsset>> findById(
      drogon::orm::DbClientPtr db, long id);

  // Ảnh Nội bộ nối cuối thứ tự; thành ảnh đại diện nếu hiện vật chưa có.
  static drogon::Task<MediaAsset> insertImage(drogon::orm::DbClientPtr db,
                                              long artifactId,
                                              std::string fileKey,
                                              std::string contentType);

  // Video Nội bộ nối cuối thứ tự.
  static drogon::Task<MediaAsset> insertVideo(drogon::orm::DbClientPtr db,
                                              long artifactId,
                                              std::string youtubeId,
                                              std::string title);

  // Bản thuyết minh Nội bộ, thay bản cũ nếu có (mỗi hiện vật một bản).
  static drogon::Task<MediaAsset> replaceAudio(drogon::orm::DbClientPtr db,
                                               long artifactId,
                                               std::string fileKey,
                                               std::string contentType);

  static drogon::Task<MediaAsset> update(drogon::orm::DbClientPtr db, long id,
                                         MediaUpdateRequest request);

  // Xóa media; nếu là ảnh đại diện thì ảnh còn lại đầu tiên thay vào.
  static drogon::Task<> remove(drogon::orm::DbClientPtr db, MediaAsset media);

  // ids: mọi media của hiện vật theo thứ tự mới; coverId: ảnh đại diện mới
  // hoặc nullopt để bỏ.
  static drogon::Task<> reorder(drogon::orm::DbClientPtr db, long artifactId,
                                std::vector<long> ids,
                                std::optional<long> coverId);
};

}  // namespace dcsv
