#pragma once

#include <drogon/MultiPart.h>
#include <drogon/utils/coroutine.h>

#include <string>
#include <vector>

#include "integrations/ImageStorage.h"
#include "models/Account.h"
#include "models/MediaAsset.h"

namespace dcsv {

// US06 – Quản lý ảnh và tài nguyên số (FR13–FR15). Chỉ Chuyên viên sưu tập
// sửa; mọi thay đổi ảnh/video cũng tính là sửa hồ sơ (FR11). Lỗi ném
// ArtifactError (xem ArtifactService.h). Tiêm ImageStorage theo quan hệ Tập hợp.
class MediaService {
 public:
  explicit MediaService(const ImageStorage &imageStorage)
      : imageStorage_(imageStorage) {}

  static const MediaService &defaultInstance();

  // Content-Type của ảnh nếu hợp lệ (JPEG, PNG, WEBP theo magic bytes, tối
  // đa 10 MB); không thì ném INVALID_FILE nêu tên file và lý do.
  static std::string checkImage(const drogon::HttpFile &file);

  drogon::Task<std::vector<MediaAsset>> uploadImagesCoro(
      long artifactId, std::vector<drogon::HttpFile> files) const;
  drogon::Task<MediaAsset> addVideoCoro(long artifactId,
                                        VideoRequest request) const;
  drogon::Task<MediaAsset> setNarrationCoro(long artifactId,
                                            drogon::HttpFile file) const;
  drogon::Task<std::vector<MediaAsset>> reorderCoro(
      long artifactId, MediaOrderRequest request) const;
  drogon::Task<MediaAsset> updateCoro(long id,
                                      MediaUpdateRequest request) const;
  drogon::Task<> removeCoro(long id) const;
  drogon::Task<MediaAsset> fileForViewerCoro(long id, Role viewer) const;

  // Kiểm tất cả trước, có file sai thì không lưu file nào.
  static drogon::Task<std::vector<MediaAsset>> uploadImages(
      long artifactId, std::vector<drogon::HttpFile> files);

  static drogon::Task<MediaAsset> addVideo(long artifactId,
                                           VideoRequest request);

  // US25 – Bản thuyết minh MP3 (FR49), thay bản cũ nếu có.
  static drogon::Task<MediaAsset> setNarration(long artifactId,
                                               drogon::HttpFile file);

  // Trả mọi ảnh/video của hiện vật theo thứ tự mới.
  static drogon::Task<std::vector<MediaAsset>> reorder(
      long artifactId, MediaOrderRequest request);

  static drogon::Task<MediaAsset> update(long id, MediaUpdateRequest request);

  static drogon::Task<> remove(long id);

  // Ảnh hoặc thuyết minh để trả file: video thì NOT_FOUND; bản Nội bộ với Biên tập viên thì
  // FORBIDDEN.
  static drogon::Task<MediaAsset> fileForViewer(long id, Role viewer);

 private:
  const ImageStorage &imageStorage_;
};

}  // namespace dcsv
