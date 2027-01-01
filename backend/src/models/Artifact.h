#pragma once

#include <json/json.h>

#include <map>
#include <optional>
#include <string>
#include <vector>

#include "models/Content.h"
#include "models/MediaAsset.h"

namespace dcsv {

// Vòng đời hồ sơ (Hình 8): DRAFT, PENDING, PUBLISHED, UNPUBLISHED.
bool isArtifactStatus(const std::string &status);

// Hồ sơ hiện vật (FR09–FR12; Hình 10). Kế thừa vòng đời nội dung từ Content.
// conservationStatus, storageLocation là thông tin nội bộ: nullopt khi người
// xem là Biên tập viên, và khi đó toDetailJson bỏ hẳn hai khóa này.
struct Artifact : public Content {
  std::string code;  // DCSV-[mã khu]-[4 chữ số], cấp một lần (FR10)
  long zoneId = 0;
  std::string zoneName;
  std::string name;
  std::string dating;  // niên đại
  // Khoảng năm để xếp dòng thời gian (FR48), số âm là trước Công nguyên. Có
  // đủ cả hai hoặc không có; không có thì không lên dòng thời gian.
  std::optional<int> yearFrom;
  std::optional<int> yearTo;
  std::string material;
  std::string dimensions;
  std::string discoveryPlace;
  std::optional<std::string> conservationStatus;
  std::optional<std::string> storageLocation;
  std::string expertDescription;
  std::optional<long> coverMediaId;  // ảnh đại diện mà người xem được thấy
  // Composition: Artifact sở hữu vòng đời trực tiếp của các MediaAsset.
  std::vector<MediaAsset> media;  // chỉ có ở chi tiết
  // Phần công chúng và quy trình duyệt (E03, FR17–FR24), chỉ có ở chi tiết.
  std::string publicDescription;  // Markdown
  std::optional<long> editorId;   // Biên tập viên phụ trách

  std::string contentType() const override;
  std::string displayTitle() const override;
  std::string displayCode() const override;
  std::optional<long> assignedEditorId() const override;
  bool readyForReview(std::string *reason = nullptr) const override;

  // Dòng danh sách: { id, code, zoneId, zoneName, name, dating, material,
  // status, coverMediaId, updatedAt }.
  Json::Value toJson() const;
  // Chi tiết: toJson() thêm yearFrom, yearTo, dimensions, discoveryPlace, conservationStatus,
  // storageLocation, expertDescription, createdAt, media, và summary,
  // publicDescription, editorId, editorName, rejectReason, submittedAt,
  // publishedAt (null nếu chưa có).
  Json::Value toDetailJson() const;
  // Thẻ trên cổng công khai (E04): { id, code, zoneId, zoneName, name,
  // dating, yearFrom, yearTo, material, summary, coverMediaId }.
  Json::Value toPublicJson() const;
  // Chi tiết công khai (FR32): thẻ thêm dimensions, discoveryPlace,
  // publicDescription, publishedAt, media. Không có thông tin nội bộ và
  // người viết; media phải là ảnh/video Công khai (repository lọc).
  Json::Value toPublicDetailJson() const;
};

// Một trang kết quả tra cứu: { items, total } với total là tổng số khớp.
struct ArtifactPage {
  std::vector<Artifact> items;
  long total = 0;

  Json::Value toJson() const;
  // Như toJson với items dạng Artifact::toPublicJson.
  Json::Value toPublicJson() const;
};

// Điều kiện tra cứu (FR12) từ tham số ?q=&zoneId=&status=&page=&pageSize=.
// q tìm trong mã hoặc tên; zoneId 0 và status "" là không lọc.
struct ArtifactQuery {
  static constexpr int DEFAULT_PAGE_SIZE = 20;
  static constexpr int MAX_PAGE_SIZE = 100;

  std::string q;
  long zoneId = 0;
  std::string status;
  int page = 1;  // từ 1
  int pageSize = DEFAULT_PAGE_SIZE;

  // pageSize lớn hơn 100 thì lấy 100. nullopt nếu số sai hoặc status không
  // thuộc vòng đời.
  static std::optional<ArtifactQuery> fromParams(
      const std::map<std::string, std::string> &params, std::string *error);
};

// Tạo hoặc sửa hồ sơ (FR09, FR11): zoneId, name, dating, material bắt buộc;
// các trường còn lại tùy chọn, mặc định "". yearFrom, yearTo là số nguyên khác
// 0, phải có cả hai (yearFrom <= yearTo) hoặc bỏ cả hai.
struct ArtifactRequest {
  long zoneId = 0;
  std::string name;
  std::string dating;
  std::optional<int> yearFrom;
  std::optional<int> yearTo;
  std::string material;
  std::string dimensions;
  std::string discoveryPlace;
  std::string conservationStatus;
  std::string storageLocation;
  std::string expertDescription;

  static std::optional<ArtifactRequest> fromJson(const Json::Value &body,
                                                 std::string *error);
};

}  // namespace dcsv
