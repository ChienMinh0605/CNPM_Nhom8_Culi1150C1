#pragma once

#include <drogon/utils/coroutine.h>

#include <string>
#include <utility>
#include <vector>

#include "models/Artifact.h"
#include "models/Exhibition.h"
#include "models/Portal.h"
#include "models/Zone.h"

namespace dcsv {

// US12–US16 – Cổng công khai (FR28–FR33), không cần đăng nhập. Chỉ trả nội
// dung Đã xuất bản; không có thì ném ArtifactError NOT_FOUND (NFR04).
class PublicService {
 public:
  static drogon::Task<PublicHome> home();
  static drogon::Task<VisitInfo> visitInfo();
  static drogon::Task<std::vector<Zone>> zones();
  static drogon::Task<ArtifactPage> artifacts(ArtifactQuery query);
  // Kèm ảnh và video Công khai.
  static drogon::Task<Artifact> artifact(std::string code);
  // { khóa file, Content-Type } của ảnh Công khai.
  static drogon::Task<std::pair<std::string, std::string>> mediaFile(long id);
  // Trang HTML in nhãn QR của hiện vật đã xuất bản (FR47); zoneId 0 là mọi khu.
  static drogon::Task<std::string> qrLabels(long zoneId);
  static drogon::Task<PublicExhibitionList> exhibitions(
      ExhibitionPhaseQuery query);
  static drogon::Task<Exhibition> exhibition(long id);
  static drogon::Task<std::pair<std::string, std::string>> exhibitionCover(long id);
};

}  // namespace dcsv
