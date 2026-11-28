#pragma once

#include <drogon/MultiPart.h>

#include <optional>
#include <string>
#include <vector>

#include "services/ArtifactService.h"
#include "utils/ApiResponse.h"

namespace dcsv {

// Đổi ArtifactError thành mã HTTP theo docs/thiet-ke/api.md.
inline drogon::HttpResponsePtr artifactErrorResponse(const ArtifactError &e) {
  const auto status =
      e.code == "NOT_FOUND"                              ? drogon::k404NotFound
      : e.code == "FORBIDDEN" || e.code == "NOT_OWNER" ? drogon::k403Forbidden
      : e.code == "ZONE_FULL" || e.code == "ARTIFACT_NOT_DRAFT" ||
              e.code == "ZONE_HAS_ARTIFACTS" || e.code == "CONTENT_LOCKED" ||
              e.code == "INVALID_STATE" || e.code == "NOT_DRAFT"
          ? drogon::k409Conflict
          : drogon::k400BadRequest;
  return makeError(status, e.code, e.what());
}

// Các file của trường field trong body multipart/form-data; nullopt nếu body
// không phải multipart. File trỏ vào body của req nên chỉ dùng khi req còn.
inline std::optional<std::vector<drogon::HttpFile>> uploadedFiles(
    const drogon::HttpRequestPtr &req, const std::string &field) {
  drogon::MultiPartParser parser;
  if (parser.parse(req) != 0) return std::nullopt;
  std::vector<drogon::HttpFile> files;
  for (const auto &file : parser.getFiles()) {
    if (file.getItemName() == field) files.push_back(file);
  }
  return files;
}

}  // namespace dcsv
