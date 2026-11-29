#pragma once

#include <drogon/HttpResponse.h>
#include <json/json.h>

#include <string>
#include <vector>

namespace dcsv {

// Định dạng lỗi chung của API (xem docs/thiet-ke/api.md):
//   { "error": { "code": "FORBIDDEN", "message": "..." } }
inline drogon::HttpResponsePtr makeError(drogon::HttpStatusCode status,
                                         const std::string &code,
                                         const std::string &message) {
  Json::Value body;
  body["error"]["code"] = code;
  body["error"]["message"] = message;
  auto resp = drogon::HttpResponse::newHttpJsonResponse(body);
  resp->setStatusCode(status);
  return resp;
}

// Danh sách Model dạng { items: [...], total } (docs/thiet-ke/api.md). Model
// cần có hàm toJson().
template <typename Model>
drogon::HttpResponsePtr listResponse(const std::vector<Model> &models) {
  Json::Value body;
  body["items"] = Json::Value(Json::arrayValue);
  for (const auto &model : models) body["items"].append(model.toJson());
  body["total"] = static_cast<Json::UInt64>(models.size());
  return drogon::HttpResponse::newHttpJsonResponse(body);
}

// Một Model, kèm mã HTTP (mặc định 200).
template <typename Model>
drogon::HttpResponsePtr modelResponse(
    const Model &model, drogon::HttpStatusCode status = drogon::k200OK) {
  auto resp = drogon::HttpResponse::newHttpJsonResponse(model.toJson());
  resp->setStatusCode(status);
  return resp;
}

}  // namespace dcsv
