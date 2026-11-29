#include "models/MediaAsset.h"

#include <set>

#include "models/JsonFields.h"
#include "utils/MediaRules.h"

namespace dcsv {

namespace {

bool isPositiveId(const Json::Value &value) {
  return value.isIntegral() && value.asInt64() > 0;
}

}  // namespace

Json::Value MediaAsset::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["type"] = type;
  json["title"] = title;
  json["source"] = source;
  json["license"] = license;
  json["visibility"] = visibility;
  json["sortOrder"] = sortOrder;
  json["isCover"] = isCover;
  if (isImage()) {
    json["contentType"] = contentType;
  } else {
    json["youtubeId"] = youtubeId;
  }
  return json;
}

std::optional<MediaUpdateRequest> MediaUpdateRequest::fromJson(
    const Json::Value &body, std::string *error) {
  MediaUpdateRequest request;
  if (!readText(body, "title", false, &request.title) ||
      !readText(body, "source", false, &request.source) ||
      !readText(body, "license", false, &request.license) ||
      !readText(body, "visibility", true, &request.visibility) ||
      (request.visibility != "PUBLIC" && request.visibility != "INTERNAL")) {
    *error = "Chế độ hiển thị phải là PUBLIC hoặc INTERNAL";
    return std::nullopt;
  }
  if (request.visibility == "PUBLIC" &&
      (request.source.empty() || request.license.empty())) {
    *error = "Ảnh công khai phải ghi nguồn và giấy phép";
    return std::nullopt;
  }
  return request;
}

std::optional<VideoRequest> VideoRequest::fromJson(const Json::Value &body,
                                                   std::string *error) {
  std::string url;
  VideoRequest request;
  if (!readText(body, "title", false, &request.title)) {
    *error = "Tiêu đề video phải là chuỗi";
    return std::nullopt;
  }
  const auto id = readText(body, "url", true, &url) ? youtubeIdFrom(url)
                                                    : std::nullopt;
  if (!id) {
    *error = "Đường dẫn không phải video YouTube";
    return std::nullopt;
  }
  request.youtubeId = *id;
  return request;
}

std::optional<MediaOrderRequest> MediaOrderRequest::fromJson(
    const Json::Value &body, std::string *error) {
  *error = "Cần danh sách ids không trùng và coverId là số hoặc null";
  if (!body.isObject() || !body["ids"].isArray()) return std::nullopt;
  MediaOrderRequest request;
  std::set<long> seen;
  for (const auto &id : body["ids"]) {
    if (!isPositiveId(id) || !seen.insert(id.asInt64()).second) {
      return std::nullopt;
    }
    request.ids.push_back(id.asInt64());
  }
  const Json::Value &cover = body["coverId"];
  if (!cover.isNull()) {
    if (!isPositiveId(cover)) return std::nullopt;
    request.coverId = cover.asInt64();
  }
  error->clear();
  return request;
}

}  // namespace dcsv
