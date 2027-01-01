#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "models/Artifact.h"
#include "models/TimeSlot.h"
#include "models/Zone.h"

namespace dcsv {

// Truy vấn của cổng công khai (E04). Mọi câu chỉ đọc hiện vật Đã xuất bản và
// ảnh Công khai (NFR04); không đọc thông tin nội bộ, người viết.
class PublicRepository {
 public:
  // Theo thứ tự thời gian; artifactCount chỉ đếm hiện vật Đã xuất bản.
  static drogon::Task<std::vector<Zone>> findZones(drogon::orm::DbClientPtr db);

  // FR30, FR31: q tìm trong tên và tóm tắt, không phân biệt hoa thường và
  // dấu; query.status bị bỏ qua. Sắp theo khu rồi theo mã.
  static drogon::Task<ArtifactPage> findArtifactPage(drogon::orm::DbClientPtr db,
                                                     ArtifactQuery query);

  // FR47: mọi hiện vật có năm, theo năm bắt đầu rồi năm kết thúc.
  static drogon::Task<ArtifactPage> findTimeline(drogon::orm::DbClientPtr db);

  // FR28: limit hiện vật có ảnh đại diện Công khai, mới xuất bản nhất.
  static drogon::Task<std::vector<Artifact>> findFeatured(
      drogon::orm::DbClientPtr db, long limit);

  // Chi tiết chưa có media; nullopt nếu không có hoặc chưa xuất bản.
  static drogon::Task<std::optional<Artifact>> findArtifactByCode(
      drogon::orm::DbClientPtr db, std::string code);

  // FR51: mọi hiện vật kèm bài giới thiệu, chưa có media.
  static drogon::Task<std::vector<Artifact>> findAllArticles(
      drogon::orm::DbClientPtr db);

  // FR51: mã của tối đa limit hiện vật khớp nhiều từ của text nhất (không phân
  // biệt dấu; từ trong tên nặng hơn từ trong bài).
  static drogon::Task<std::vector<std::string>> findForQuestion(
      drogon::orm::DbClientPtr db, std::string text, long limit);

  // { khóa file, Content-Type } của ảnh Công khai thuộc hiện vật Đã xuất bản.
  static drogon::Task<std::optional<std::pair<std::string, std::string>>>
  findMediaFile(drogon::orm::DbClientPtr db, long mediaId);

  // Ngày đóng cửa từ hôm nay (giờ Việt Nam) trở đi.
  static drogon::Task<std::vector<ClosedDay>> findUpcomingClosedDays(
      drogon::orm::DbClientPtr db, long limit);
};

}  // namespace dcsv
