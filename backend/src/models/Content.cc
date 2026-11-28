#include "models/Content.h"

#include "models/Artifact.h"
#include "models/JsonFields.h"
#include "utils/ContentRules.h"

namespace dcsv {

bool isContentType(const std::string &type) {
  return type == "artifact" || type == "exhibition";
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
