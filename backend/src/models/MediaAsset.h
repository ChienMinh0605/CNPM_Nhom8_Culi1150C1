#pragma once

#include <json/json.h>

#include <optional>
#include <string>
#include <vector>

namespace dcsv {

// Ảnh hoặc video YouTube của hiện vật (FR13–FR15; Hình 10). Ảnh mới tải lên
// là Nội bộ; chỉ ảnh Công khai mới hiện ở cổng công khai và với Biên tập viên.
struct MediaAsset {
  long id = 0;
  long artifactId = 0;
  std::string type = "IMAGE";  // IMAGE hoặc VIDEO
  std::string fileKey;         // ảnh: khóa trong kho ảnh, không trả cho giao diện
  std::string contentType;     // ảnh
  std::string youtubeId;       // video
  std::string title;
  std::string source;
  std::string license;
  std::string visibility = "INTERNAL";  // PUBLIC hoặc INTERNAL
  int sortOrder = 0;
  bool isCover = false;

  bool isImage() const { return type == "IMAGE"; }
  bool isPublic() const { return visibility == "PUBLIC"; }

  // { id, type, title, source, license, visibility, sortOrder, isCover },
  // thêm contentType với ảnh, youtubeId với video.
  Json::Value toJson() const;
};

// Sửa thông tin ảnh/video: { title, source, license, visibility }. Công khai
// thì phải có nguồn và giấy phép (NFR13).
struct MediaUpdateRequest {
  std::string title;
  std::string source;
  std::string license;
  std::string visibility;

  static std::optional<MediaUpdateRequest> fromJson(const Json::Value &body,
                                                    std::string *error);
};

// Thêm video: { url, title? }; youtubeId tách từ url.
struct VideoRequest {
  std::string youtubeId;
  std::string title;

  static std::optional<VideoRequest> fromJson(const Json::Value &body,
                                              std::string *error);
};

// Sắp thứ tự: { ids: [...], coverId }; coverId null là bỏ ảnh đại diện.
// Việc ids có đúng bằng tập ảnh/video của hiện vật không do service kiểm.
struct MediaOrderRequest {
  std::vector<long> ids;
  std::optional<long> coverId;

  static std::optional<MediaOrderRequest> fromJson(const Json::Value &body,
                                                   std::string *error);
};

}  // namespace dcsv
