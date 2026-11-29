#include "models/Content.h"

#include <stdexcept>

#include "models/Artifact.h"
#include "models/JsonFields.h"
#include "utils/AccountRules.h"
#include "utils/ContentRules.h"

namespace dcsv {

bool isContentType(const std::string &type) {
  return type == "artifact" || type == "exhibition";
}

void Content::submitForReview(const std::string &nowIso) {
  if (status != "DRAFT") {
    throw std::logic_error("Chỉ gửi duyệt được nội dung ở trạng thái Nháp");
  }
  std::string reason;
  if (!readyForReview(&reason)) {
    throw std::logic_error(reason.empty() ? "Nội dung chưa đủ điều kiện gửi duyệt"
                                          : reason);
  }
  status = "PENDING";
  submittedAt = nowIso;
  rejectReason = std::nullopt;
}

void Content::approve(const std::string &nowIso) {
  if (status != "PENDING") {
    throw std::logic_error("Nội dung không ở trạng thái Chờ duyệt");
  }
  status = "PUBLISHED";
  publishedAt = nowIso;
  rejectReason = std::nullopt;
}

void Content::reject(const std::string &reason) {
  if (status != "PENDING") {
    throw std::logic_error("Nội dung không ở trạng thái Chờ duyệt");
  }
  const std::string trimmed = trim(reason);
  if (trimmed.empty()) {
    throw std::logic_error("Cần nhập lý do từ chối");
  }
  status = "DRAFT";
  rejectReason = trimmed;
}

void Content::unpublish() {
  if (status != "PUBLISHED") {
    throw std::logic_error("Chỉ gỡ được nội dung Đã xuất bản");
  }
  status = "UNPUBLISHED";
}

void Content::edit() {
  if (status == "PENDING") {
    throw std::logic_error("Nội dung đang chờ duyệt, chưa sửa được");
  }
  if (status == "PUBLISHED" || status == "UNPUBLISHED") {
    status = "DRAFT";
  }
}

ContentItem Content::toContentItem() const {
  ContentItem item;
  item.type = contentType();
  item.id = id;
  item.title = displayTitle();
  item.code = displayCode();
  item.status = status;
  item.summary = summary;
  item.rejectReason = rejectReason;
  item.editorName = editorName;
  item.submittedAt = submittedAt;
  item.updatedAt = updatedAt;
  return item;
}

bool Content::checkRequiredReviewFields(
    const std::vector<std::pair<bool, const char *>> &checks,
    std::string *reason) {
  std::vector<const char *> missing;
  for (const auto &[present, label] : checks) {
    if (!present) missing.push_back(label);
  }
  if (missing.empty()) return true;
  if (reason) {
    std::string text = "Cần có ";
    for (std::size_t i = 0; i < missing.size(); ++i) {
      if (i > 0) text += (i + 1 == missing.size()) ? " và " : ", ";
      text += missing[i];
    }
    text += " trước khi gửi duyệt";
    *reason = std::move(text);
  }
  return false;
}

Json::Value ContentItem::toJson() const {
  Json::Value json;
  json["type"] = type;
  json["id"] = static_cast<Json::Int64>(id);
  json["title"] = title;
  json["code"] = code;
  json["status"] = status;
  json["summary"] = summary;
  json["rejectReason"] = optionalText(rejectReason);
  json["editorName"] = optionalText(editorName);
  json["submittedAt"] = optionalText(submittedAt);
  json["updatedAt"] = updatedAt;
  return json;
}

std::optional<ContentQuery> ContentQuery::fromParams(
    const std::map<std::string, std::string> &params, std::string *error) {
  ContentQuery query;
  const auto status = params.find("status");
  if (status != params.end() && !status->second.empty()) {
    if (!isArtifactStatus(status->second)) {
      *error = "Trạng thái phải là DRAFT, PENDING, PUBLISHED hoặc UNPUBLISHED";
      return std::nullopt;
    }
    query.status = status->second;
  }
  return query;
}

std::optional<PublicDescriptionRequest> PublicDescriptionRequest::fromJson(
    const Json::Value &body, std::string *error) {
  PublicDescriptionRequest request;
  // PUT thay cả hai trường, nên thiếu trường là lỗi chứ không phải xóa bài.
  if (!body.isObject() || !body["summary"].isString() ||
      !body["publicDescription"].isString()) {
    *error = "Cần gửi tóm tắt và bài giới thiệu dạng chuỗi";
    return std::nullopt;
  }
  readText(body, "summary", false, &request.summary);
  readText(body, "publicDescription", false, &request.publicDescription);
  if (countCodePoints(request.summary) > MAX_SUMMARY_CHARS) {
    *error = "Tóm tắt tối đa 200 ký tự";
    return std::nullopt;
  }
  if (countCodePoints(request.publicDescription) > MAX_PUBLIC_DESCRIPTION_CHARS) {
    *error = "Bài giới thiệu tối đa 20000 ký tự";
    return std::nullopt;
  }
  request.mediaIds = embeddedMediaIds(request.publicDescription);
  return request;
}

std::optional<RejectRequest> RejectRequest::fromJson(const Json::Value &body,
                                                     std::string *error) {
  RejectRequest request;
  if (!readText(body, "reason", true, &request.reason)) {
    *error = "Cần nhập lý do từ chối";
    return std::nullopt;
  }
  return request;
}

}  // namespace dcsv
