#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "models/Exhibition.h"

namespace dcsv {

// Bảng exhibitions, exhibition_items (FR25–FR27, FR33). Các hàm nhận db để
// chạy được trong cùng một giao dịch. publicView = true: chỉ triển lãm Đã
// xuất bản, chỉ đếm và trả hiện vật Đã xuất bản, chỉ ảnh đại diện Công khai
// (NFR04). Trạng thái duyệt đổi qua ContentRepository.
class ExhibitionRepository {
 public:
  // Nhân viên: editorId 0 là mọi người; status "" là không lọc. Sửa gần
  // nhất trước.
  static drogon::Task<std::vector<Exhibition>> findForStaff(
      drogon::orm::DbClientPtr db, long editorId, std::string status);

  // Công khai: phase "" là mọi giai đoạn. Theo ngày bắt đầu.
  static drogon::Task<std::vector<Exhibition>> findPublished(
      drogon::orm::DbClientPtr db, std::string phase);

  // Chi tiết kèm items. internalCovers: ảnh đại diện Nội bộ của hiện vật
  // cũng được trả (QL).
  static drogon::Task<std::optional<Exhibition>> findById(
      drogon::orm::DbClientPtr db, long id, bool publicView, bool internalCovers);

  // Số hiện vật trong ids đang Đã xuất bản (FR26).
  static drogon::Task<long> countPublishedArtifacts(drogon::orm::DbClientPtr db,
                                                    std::vector<long> ids);

  // Triển lãm Nháp mới; trả id.
  static drogon::Task<long> insert(drogon::orm::DbClientPtr db,
                                   ExhibitionRequest request, long editorId);

  // Sửa nếu editorId là người tạo và không Chờ duyệt; Đã xuất bản hoặc Đã gỡ
  // thì về Nháp (FR20). Trả false nếu không sửa được.
  static drogon::Task<bool> update(drogon::orm::DbClientPtr db, long id,
                                   ExhibitionRequest request, long editorId);

  // Thay toàn bộ danh sách hiện vật theo thứ tự của items.
  static drogon::Task<> replaceItems(drogon::orm::DbClientPtr db, long id,
                                     std::vector<ExhibitionRequest::Item> items);

  // Đặt ảnh bìa với cùng điều kiện như update; trả khóa ảnh cũ ("" nếu chưa
  // có), nullopt nếu không đặt được.
  static drogon::Task<std::optional<std::string>> setCover(
      drogon::orm::DbClientPtr db, long id, std::string fileKey,
      std::string contentType, long editorId);

  // Xóa nếu Nháp và do editorId tạo; trả khóa ảnh bìa ("" nếu không có),
  // nullopt nếu không xóa được.
  static drogon::Task<std::optional<std::string>> removeDraft(
      drogon::orm::DbClientPtr db, long id, long editorId);

  // { khóa file, Content-Type } của ảnh bìa; publishedOnly: chỉ khi triển
  // lãm Đã xuất bản. Kèm editorId để kiểm quyền xem của nhân viên.
  struct Cover {
    std::string fileKey;
    std::string contentType;
    long editorId = 0;
  };
  static drogon::Task<std::optional<Cover>> findCover(
      drogon::orm::DbClientPtr db, long id, bool publishedOnly);
};

}  // namespace dcsv
