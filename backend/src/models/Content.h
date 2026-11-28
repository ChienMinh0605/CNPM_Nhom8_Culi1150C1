#pragma once

#include <json/json.h>

#include <map>
#include <optional>
#include <set>
#include <string>

namespace dcsv {

// Loại nội dung đi qua quy trình duyệt (FR27): "artifact" (bài giới thiệu
// hiện vật) và "exhibition" (triển lãm).
bool isContentType(const std::string &type);

// Một dòng ở "Nội dung của tôi" (FR21) và danh sách chờ duyệt (FR22).
struct ContentItem {
  std::string type = "artifact";
  long id = 0;
  std::string title;  // tên hiện vật hoặc tên triển lãm
  std::string code;   // triển lãm: ""
  std::string status = "DRAFT";
  std::string summary;
  std::optional<std::string> rejectReason;
  std::optional<std::string> editorName;
  std::optional<std::string> submittedAt;
  std::string updatedAt;

  // { type, id, title, code, status, summary, rejectReason, editorName,
  //   submittedAt, updatedAt }; trường không có là null.
  Json::Value toJson() const;
};

// Trạng thái hiện tại của một nội dung, để giải thích vì sao một lần chuyển
// trạng thái không thực hiện được.
struct ContentState {
  std::string status;
  std::optional<long> editorId;
  bool hasSummary = false;
  bool hasPublicDescription = false;
  // Chỉ triển lãm cần ảnh bìa và ít nhất một hiện vật mới gửi duyệt được.
  bool hasCover = true;
  bool hasItems = true;
};

// ?status= của "Nội dung của tôi"; "" là không lọc.
struct ContentQuery {
  std::string status;

  static std::optional<ContentQuery> fromParams(
      const std::map<std::string, std::string> &params, std::string *error);
};

// Lưu tóm tắt và bài giới thiệu (FR17): { summary, publicDescription }, cả
// hai là chuỗi (được rỗng khi còn Nháp). Tóm tắt tối đa 200, bài tối đa
// 20000 ký tự Unicode. mediaIds: các ảnh chèn trong bài, service kiểm.
struct PublicDescriptionRequest {
  std::string summary;
  std::string publicDescription;
  std::set<long> mediaIds;

  static std::optional<PublicDescriptionRequest> fromJson(
      const Json::Value &body, std::string *error);
};

// Từ chối (FR23): { reason } không rỗng.
struct RejectRequest {
  std::string reason;

  static std::optional<RejectRequest> fromJson(const Json::Value &body,
                                               std::string *error);
};

}  // namespace dcsv
