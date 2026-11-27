#pragma once

#include <drogon/utils/coroutine.h>

#include <stdexcept>
#include <string>

#include "models/Account.h"
#include "models/Artifact.h"

namespace dcsv {

// Lỗi nghiệp vụ của hiện vật, ảnh/video, khu trưng bày (E02) và quy trình
// duyệt (E03). code là mã lỗi trả cho giao diện: NOT_FOUND, FORBIDDEN,
// NOT_OWNER, INVALID_INPUT, INVALID_FILE, INCOMPLETE, ZONE_NOT_FOUND,
// ZONE_FULL, ARTIFACT_NOT_DRAFT, ZONE_HAS_ARTIFACTS, CONTENT_LOCKED,
// INVALID_STATE.
struct ArtifactError : std::runtime_error {
  ArtifactError(std::string errorCode, const std::string &message)
      : std::runtime_error(message), code(std::move(errorCode)) {}
  std::string code;
};

// Biên tập viên không xem tình trạng bảo quản, vị trí lưu kho và ảnh Nội bộ
// (ma trận phân quyền).
inline bool seesInternal(Role role) { return role != Role::Editor; }

// US05 – Quản lý hồ sơ hiện vật (FR09–FR12). Xem: QL, CV, BTV; sửa: CV.
// request đã được kiểm tra (ArtifactRequest::fromJson).
class ArtifactService {
 public:
  static drogon::Task<ArtifactPage> search(ArtifactQuery query, Role viewer);

  // Chi tiết kèm ảnh/video mà người xem được thấy.
  static drogon::Task<Artifact> detail(long id, Role viewer);

  // Hồ sơ Nháp với mã DCSV-[mã khu]-[4 chữ số] cấp tự động (FR10).
  static drogon::Task<Artifact> create(ArtifactRequest request, long createdBy);

  // Đổi khu thì mã giữ nguyên.
  static drogon::Task<Artifact> update(long id, ArtifactRequest request);

  // Chỉ hồ sơ Nháp; xóa luôn file ảnh trong kho.
  static drogon::Task<> remove(long id);
};

}  // namespace dcsv
