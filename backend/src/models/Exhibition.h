#pragma once

#include <json/json.h>

#include <map>
#include <optional>
#include <string>
#include <vector>

#include "models/Content.h"

namespace dcsv {

// Giai đoạn của triển lãm theo ngày giờ Việt Nam (FR33): CURRENT (đang diễn
// ra, kể cả ngày kết thúc), UPCOMING (sắp diễn ra), PAST (đã kết thúc).
bool isExhibitionPhase(const std::string &phase);

// Một hiện vật trong triển lãm, theo thứ tự trưng bày, kèm lời dẫn (FR26).
struct ExhibitionItem {
  long artifactId = 0;
  std::string caption;  // lời dẫn
  std::string code;
  std::string name;
  std::string zoneName;
  std::string dating;
  std::string status;                // trạng thái hiện vật, chỉ cho nhân viên
  std::optional<long> coverMediaId;  // ảnh đại diện mà người xem được thấy

  // { artifactId, caption, code, name, zoneName, dating, status, coverMediaId }
  Json::Value toJson() const;
  // Như toJson, bỏ status.
  Json::Value toPublicJson() const;
};

// Trang triển lãm (FR25–FR27). Kế thừa vòng đời nội dung từ Content.
// Dùng chung cho nhân viên và cổng công khai; toPublic* bỏ các trường nội bộ
// của quy trình duyệt.
struct Exhibition : public Content {
  std::string title;
  std::string description;  // bài giới thiệu, Markdown
  std::string startDate;    // YYYY-MM-DD
  std::string endDate;
  std::string phase;  // CURRENT, UPCOMING, PAST
  bool hasCover = false;
  long artifactCount = 0;
  // Ảnh đại diện Công khai của hiện vật Đã xuất bản đầu tiên, để giao diện
  // dùng khi triển lãm chưa có ảnh bìa.
  std::optional<long> artifactCoverMediaId;
  long editorId = 0;
  // Composition: Exhibition sở hữu vòng đời trực tiếp của các ExhibitionItem.
  std::vector<ExhibitionItem> items;  // chỉ có ở chi tiết

  std::string contentType() const override;
  std::string displayTitle() const override;
  std::string displayCode() const override;
  std::optional<long> assignedEditorId() const override;
  bool readyForReview(std::string *reason = nullptr) const override;

  // Dòng danh sách của nhân viên: { id, title, summary, startDate, endDate,
  // phase, status, hasCover, artifactCount, editorName, updatedAt }.
  Json::Value toJson() const;
  // Chi tiết cho nhân viên: thêm description, editorId, rejectReason,
  // submittedAt, publishedAt, createdAt, items (bỏ artifactCount).
  Json::Value toDetailJson() const;
  // Thẻ công khai: { id, title, summary, startDate, endDate, phase, hasCover,
  // artifactCount, artifactCoverMediaId }.
  Json::Value toPublicJson() const;
  // Chi tiết công khai: thẻ thêm description, publishedAt, items.
  Json::Value toPublicDetailJson() const;
};

// Tạo hoặc sửa triển lãm (FR25, FR26): { title, summary, description,
// startDate, endDate, items: [{ artifactId, caption }] }. Việc hiện vật có Đã
// xuất bản không do service kiểm.
struct ExhibitionRequest {
  static constexpr std::size_t MAX_TITLE_CHARS = 200;
  static constexpr std::size_t MAX_CAPTION_CHARS = 2000;
  static constexpr std::size_t MAX_ITEMS = 100;

  struct Item {
    long artifactId = 0;
    std::string caption;
  };

  std::string title;
  std::string summary;
  std::string description;
  std::string startDate;
  std::string endDate;
  std::vector<Item> items;

  static std::optional<ExhibitionRequest> fromJson(const Json::Value &body,
                                                   std::string *error);
};

// ?phase= của danh sách triển lãm công khai; "" là mọi giai đoạn.
struct ExhibitionPhaseQuery {
  std::string phase;

  static std::optional<ExhibitionPhaseQuery> fromParams(
      const std::map<std::string, std::string> &params, std::string *error);
};

}  // namespace dcsv
