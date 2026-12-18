#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <set>
#include <string>
#include <vector>

#include "models/Artifact.h"

namespace dcsv {

// Bảng artifacts (FR09–FR12). Các hàm nhận db để chạy được trong cùng một
// giao dịch. internal = false (Biên tập viên): không đọc tình trạng bảo
// quản, vị trí lưu kho, và ảnh đại diện Nội bộ.
class ArtifactRepository {
 public:
  // Sắp theo lần sửa gần nhất.
  static drogon::Task<ArtifactPage> findPage(drogon::orm::DbClientPtr db,
                                             ArtifactQuery query,
                                             bool internal);

  // Chi tiết, chưa có media. nullopt nếu không có hồ sơ này.
  static drogon::Task<std::optional<Artifact>> findById(
      drogon::orm::DbClientPtr db, long id, bool internal);

  // Hồ sơ Nháp mới với mã code đã cấp; trả id. Ném lỗi khóa ngoại nếu khu
  // không tồn tại.
  static drogon::Task<long> insert(drogon::orm::DbClientPtr db,
                                   std::string code, ArtifactRequest request,
                                   long createdBy);

  // Sửa thông tin (mã giữ nguyên) và tính là một lần sửa (markEdited). Trả
  // false nếu không có hồ sơ hoặc hồ sơ đang Chờ duyệt (FR19). Ném lỗi khóa ngoại nếu khu mới không tồn tại.
  static drogon::Task<bool> update(drogon::orm::DbClientPtr db, long id,
                                   ArtifactRequest request);

  // Ghi nhận hồ sơ vừa được sửa (kể cả sửa ảnh/video): Đã xuất bản hoặc Đã
  // gỡ thì về Nháp (FR11), cập nhật updated_at, và khóa dòng tới hết giao
  // dịch để các thao tác ảnh cùng lúc xếp hàng. Trả false nếu không có hồ sơ
  // hoặc hồ sơ đang Chờ duyệt (bản Quản lý duyệt phải đúng bản đã gửi, FR19).
  static drogon::Task<bool> markEdited(drogon::orm::DbClientPtr db, long id);

  // Xóa hồ sơ nếu đang Nháp (ảnh/video xóa theo). Trả khóa các file ảnh để
  // xóa khỏi kho; nullopt nếu không xóa được (không có hoặc không phải Nháp).
  static drogon::Task<std::optional<std::vector<std::string>>> removeDraft(
      drogon::orm::DbClientPtr db, long id);

  static drogon::Task<bool> exists(drogon::orm::DbClientPtr db, long id);

  // Lưu tóm tắt và bài giới thiệu (FR17): BTV đầu tiên lưu thành người viết;
  // Đã xuất bản hoặc Đã gỡ thì về Nháp (FR20). Trả false nếu không có hồ sơ,
  // đang Chờ duyệt (FR19) hoặc do BTV khác viết.
  static drogon::Task<bool> savePublicDescription(drogon::orm::DbClientPtr db,
                                                  long id, long editorId,
                                                  std::string summary,
                                                  std::string publicDescription);

  // Mọi id trong mediaIds là ảnh Công khai của hiện vật id.
  static drogon::Task<bool> allPublicImages(drogon::orm::DbClientPtr db,
                                            long id, std::set<long> mediaIds);
};

}  // namespace dcsv
