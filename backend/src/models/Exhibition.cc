#include "models/Exhibition.h"

#include <set>

#include "models/JsonFields.h"
#include "utils/AccountRules.h"
#include "utils/ContentRules.h"
#include "utils/DateTime.h"

namespace dcsv {

namespace {

Json::Value optionalId(const std::optional<long> &id) {
  return id ? Json::Value(static_cast<Json::Int64>(*id)) : Json::Value();
}

}  // namespace

bool isExhibitionPhase(const std::string &phase) {
  return phase == "CURRENT" || phase == "UPCOMING" || phase == "PAST";
}

std::string Exhibition::contentType() const { return "exhibition"; }

std::string Exhibition::displayTitle() const { return title; }

std::string Exhibition::displayCode() const { return ""; }

std::optional<long> Exhibition::assignedEditorId() const {
  return editorId > 0 ? std::optional<long>(editorId) : std::nullopt;
}

bool Exhibition::readyForReview(std::string *reason) const {
  return checkRequiredReviewFields(
      {{!trim(summary).empty(), "tóm tắt"},
       {!trim(description).empty(), "bài giới thiệu"},
       {hasCover, "ảnh bìa"},
       {!items.empty() || artifactCount > 0, "ít nhất một hiện vật"}},
      reason);
}

Json::Value ExhibitionItem::toPublicJson() const {
  Json::Value json;
  json["artifactId"] = static_cast<Json::Int64>(artifactId);
  json["caption"] = caption;
  json["code"] = code;
  json["name"] = name;
  json["zoneName"] = zoneName;
  json["dating"] = dating;
  json["coverMediaId"] = optionalId(coverMediaId);
  return json;
}

Json::Value ExhibitionItem::toJson() const {
  Json::Value json = toPublicJson();
  json["status"] = status;
  return json;
}

Json::Value Exhibition::toPublicJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["title"] = title;
  json["summary"] = summary;
  json["startDate"] = startDate;
  json["endDate"] = endDate;
  json["phase"] = phase;
  json["hasCover"] = hasCover;
  json["artifactCount"] = static_cast<Json::Int64>(artifactCount);
  json["artifactCoverMediaId"] = optionalId(artifactCoverMediaId);
  return json;
}

Json::Value Exhibition::toJson() const {
  Json::Value json = toPublicJson();
  json["status"] = status;
  json["editorName"] = optionalText(editorName);
  json["updatedAt"] = updatedAt;
  return json;
}

Json::Value Exhibition::toDetailJson() const {
  Json::Value json = toJson();
  json.removeMember("artifactCount");
  json["description"] = description;
  json["editorId"] = static_cast<Json::Int64>(editorId);
  json["rejectReason"] = optionalText(rejectReason);
  json["submittedAt"] = optionalText(submittedAt);
  json["publishedAt"] = optionalText(publishedAt);
  json["createdAt"] = createdAt;
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toJson());
  return json;
}

Json::Value Exhibition::toPublicDetailJson() const {
  Json::Value json = toPublicJson();
  json["description"] = description;
  json["publishedAt"] = optionalText(publishedAt);
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toPublicJson());
  return json;
}

std::optional<ExhibitionRequest> ExhibitionRequest::fromJson(
    const Json::Value &body, std::string *error) {
  ExhibitionRequest request;
  if (!readText(body, "title", true, &request.title)) {
    *error = "Cần nhập tên triển lãm";
    return std::nullopt;
  }
  if (countCodePoints(request.title) > MAX_TITLE_CHARS) {
    *error = "Tên triển lãm tối đa 200 ký tự";
    return std::nullopt;
  }
  if (!readText(body, "summary", false, &request.summary) ||
      !readText(body, "description", false, &request.description)) {
    *error = "Giới thiệu ngắn và bài giới thiệu phải là chuỗi";
    return std::nullopt;
  }
  if (countCodePoints(request.summary) > MAX_SUMMARY_CHARS) {
    *error = "Giới thiệu ngắn tối đa 200 ký tự";
    return std::nullopt;
  }
  if (countCodePoints(request.description) > MAX_PUBLIC_DESCRIPTION_CHARS) {
    *error = "Bài giới thiệu tối đa 20000 ký tự";
    return std::nullopt;
  }
  if (!readText(body, "startDate", true, &request.startDate) ||
      !readText(body, "endDate", true, &request.endDate) ||
      !isValidDate(request.startDate) || !isValidDate(request.endDate)) {
    *error = "Ngày bắt đầu và ngày kết thúc phải có dạng YYYY-MM-DD";
    return std::nullopt;
  }
  // Cùng dạng YYYY-MM-DD nên so chuỗi là so ngày.
  if (request.endDate <= request.startDate) {
    *error = "Ngày kết thúc phải sau ngày bắt đầu";
    return std::nullopt;
  }
  const Json::Value &items = body["items"];
  if (!items.isNull() && !items.isArray()) {
    *error = "Danh sách hiện vật không hợp lệ";
    return std::nullopt;
  }
  if (items.size() > MAX_ITEMS) {
    *error = "Một triển lãm tối đa 100 hiện vật";
    return std::nullopt;
  }
  std::set<long> seen;
  for (const auto &item : items) {
    Item parsed;
    if (!item.isObject() || !item["artifactId"].isIntegral() ||
        item["artifactId"].asInt64() <= 0 ||
        !readText(item, "caption", false, &parsed.caption)) {
      *error = "Mỗi hiện vật cần artifactId và lời dẫn dạng chuỗi";
      return std::nullopt;
    }
    parsed.artifactId = static_cast<long>(item["artifactId"].asInt64());
    if (!seen.insert(parsed.artifactId).second) {
      *error = "Một hiện vật chỉ được chọn một lần";
      return std::nullopt;
    }
    if (countCodePoints(parsed.caption) > MAX_CAPTION_CHARS) {
      *error = "Lời dẫn tối đa 2000 ký tự";
      return std::nullopt;
    }
    request.items.push_back(std::move(parsed));
  }
  return request;
}

std::optional<ExhibitionPhaseQuery> ExhibitionPhaseQuery::fromParams(
    const std::map<std::string, std::string> &params, std::string *error) {
  ExhibitionPhaseQuery query;
  const auto phase = params.find("phase");
  if (phase != params.end() && !phase->second.empty()) {
    if (!isExhibitionPhase(phase->second)) {
      *error = "Giai đoạn phải là CURRENT, UPCOMING hoặc PAST";
      return std::nullopt;
    }
    query.phase = phase->second;
  }
  return query;
}

}  // namespace dcsv
