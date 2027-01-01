#include "models/Artifact.h"

#include <algorithm>

#include "models/JsonFields.h"
#include "utils/AccountRules.h"

namespace dcsv {

namespace {

// Số nguyên dương viết đủ bằng chữ số; "" là chưa truyền (giữ *out).
bool readPositive(const std::map<std::string, std::string> &params,
                  const char *name, long max, long *out) {
  const auto it = params.find(name);
  if (it == params.end() || it->second.empty()) return true;
  const std::string &text = it->second;
  if (text.size() > 9 ||
      text.find_first_not_of("0123456789") != std::string::npos) {
    return false;
  }
  *out = std::min(std::stol(text), max);
  return *out > 0;
}

// Năm trên dòng thời gian: thiếu hoặc null là không có; không có năm 0.
bool readYear(const Json::Value &value, std::optional<int> *out) {
  if (value.isNull()) return true;
  if (!value.isInt() || value.asInt() == 0 || value.asInt() < -5000000 ||
      value.asInt() > 9999) {
    return false;
  }
  *out = value.asInt();
  return true;
}

Json::Value optionalYear(const std::optional<int> &year) {
  return year ? Json::Value(*year) : Json::Value();
}

}  // namespace

bool isArtifactStatus(const std::string &status) {
  return status == "DRAFT" || status == "PENDING" || status == "PUBLISHED" ||
         status == "UNPUBLISHED";
}

std::string Artifact::contentType() const { return "artifact"; }

std::string Artifact::displayTitle() const { return name; }

std::string Artifact::displayCode() const { return code; }

std::optional<long> Artifact::assignedEditorId() const { return editorId; }

bool Artifact::readyForReview(std::string *reason) const {
  return checkRequiredReviewFields(
      {{!trim(summary).empty(), "tóm tắt"},
       {!trim(publicDescription).empty(), "bài giới thiệu"}},
      reason);
}

Json::Value Artifact::toJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["code"] = code;
  json["zoneId"] = static_cast<Json::Int64>(zoneId);
  json["zoneName"] = zoneName;
  json["name"] = name;
  json["dating"] = dating;
  json["material"] = material;
  json["status"] = status;
  json["coverMediaId"] = coverMediaId
                             ? Json::Value(static_cast<Json::Int64>(*coverMediaId))
                             : Json::Value();
  json["updatedAt"] = updatedAt;
  return json;
}

Json::Value Artifact::toDetailJson() const {
  Json::Value json = toJson();
  json["yearFrom"] = optionalYear(yearFrom);
  json["yearTo"] = optionalYear(yearTo);
  json["dimensions"] = dimensions;
  json["discoveryPlace"] = discoveryPlace;
  if (conservationStatus) json["conservationStatus"] = *conservationStatus;
  if (storageLocation) json["storageLocation"] = *storageLocation;
  json["expertDescription"] = expertDescription;
  json["createdAt"] = createdAt;
  json["media"] = Json::Value(Json::arrayValue);
  for (const auto &item : media) json["media"].append(item.toJson());
  json["summary"] = summary;
  json["publicDescription"] = publicDescription;
  json["editorId"] =
      editorId ? Json::Value(static_cast<Json::Int64>(*editorId)) : Json::Value();
  json["editorName"] = optionalText(editorName);
  json["rejectReason"] = optionalText(rejectReason);
  json["submittedAt"] = optionalText(submittedAt);
  json["publishedAt"] = optionalText(publishedAt);
  return json;
}

Json::Value Artifact::toPublicJson() const {
  Json::Value json;
  json["id"] = static_cast<Json::Int64>(id);
  json["code"] = code;
  json["zoneId"] = static_cast<Json::Int64>(zoneId);
  json["zoneName"] = zoneName;
  json["name"] = name;
  json["dating"] = dating;
  json["yearFrom"] = optionalYear(yearFrom);
  json["yearTo"] = optionalYear(yearTo);
  json["material"] = material;
  json["summary"] = summary;
  json["coverMediaId"] = coverMediaId
                             ? Json::Value(static_cast<Json::Int64>(*coverMediaId))
                             : Json::Value();
  return json;
}

Json::Value Artifact::toPublicDetailJson() const {
  Json::Value json = toPublicJson();
  json["dimensions"] = dimensions;
  json["discoveryPlace"] = discoveryPlace;
  json["publicDescription"] = publicDescription;
  json["publishedAt"] = optionalText(publishedAt);
  json["media"] = Json::Value(Json::arrayValue);
  for (const auto &item : media) json["media"].append(item.toJson());
  return json;
}

Json::Value ArtifactPage::toPublicJson() const {
  Json::Value json;
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toPublicJson());
  json["total"] = static_cast<Json::Int64>(total);
  return json;
}

Json::Value ArtifactPage::toJson() const {
  Json::Value json;
  json["items"] = Json::Value(Json::arrayValue);
  for (const auto &item : items) json["items"].append(item.toJson());
  json["total"] = static_cast<Json::Int64>(total);
  return json;
}

std::optional<ArtifactQuery> ArtifactQuery::fromParams(
    const std::map<std::string, std::string> &params, std::string *error) {
  ArtifactQuery query;
  long page = query.page;
  long pageSize = query.pageSize;
  if (!readPositive(params, "zoneId", 999999999, &query.zoneId) ||
      !readPositive(params, "page", 999999999, &page) ||
      !readPositive(params, "pageSize", MAX_PAGE_SIZE, &pageSize)) {
    *error = "zoneId, page, pageSize phải là số nguyên dương";
    return std::nullopt;
  }
  query.page = static_cast<int>(page);
  query.pageSize = static_cast<int>(pageSize);
  const auto status = params.find("status");
  if (status != params.end() && !status->second.empty()) {
    if (!isArtifactStatus(status->second)) {
      *error = "Trạng thái phải là DRAFT, PENDING, PUBLISHED hoặc UNPUBLISHED";
      return std::nullopt;
    }
    query.status = status->second;
  }
  const auto q = params.find("q");
  if (q != params.end()) query.q = trim(q->second);
  return query;
}

std::optional<ArtifactRequest> ArtifactRequest::fromJson(
    const Json::Value &body, std::string *error) {
  ArtifactRequest request;
  if (!body.isObject() || !body["zoneId"].isIntegral() ||
      body["zoneId"].asInt64() <= 0) {
    *error = "Cần chọn khu trưng bày";
    return std::nullopt;
  }
  request.zoneId = body["zoneId"].asInt64();
  if (!readText(body, "name", true, &request.name) ||
      !readText(body, "dating", true, &request.dating) ||
      !readText(body, "material", true, &request.material)) {
    *error = "Cần nhập tên, niên đại và chất liệu";
    return std::nullopt;
  }
  if (!readYear(body["yearFrom"], &request.yearFrom) ||
      !readYear(body["yearTo"], &request.yearTo) ||
      request.yearFrom.has_value() != request.yearTo.has_value() ||
      (request.yearFrom && *request.yearFrom > *request.yearTo)) {
    *error = "Năm trên dòng thời gian phải là số nguyên khác 0 (số âm là trước "
             "Công nguyên), năm bắt đầu không sau năm kết thúc";
    return std::nullopt;
  }
  if (!readText(body, "dimensions", false, &request.dimensions) ||
      !readText(body, "discoveryPlace", false, &request.discoveryPlace) ||
      !readText(body, "conservationStatus", false,
                &request.conservationStatus) ||
      !readText(body, "storageLocation", false, &request.storageLocation) ||
      !readText(body, "expertDescription", false,
                &request.expertDescription)) {
    *error = "Các trường thông tin hồ sơ phải là chuỗi";
    return std::nullopt;
  }
  return request;
}

}  // namespace dcsv
