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
  // Hiện vật đã xuất bản có năm, cũ nhất trước (FR47).
  static drogon::Task<ArtifactPage> timeline();
  // Kèm ảnh và video Công khai.
  static drogon::Task<Artifact> artifact(std::string code);
  // { khóa file, Content-Type } của ảnh Công khai.
  static drogon::Task<std::pair<std::string, std::string>> mediaFile(long id);
  static drogon::Task<PublicExhibitionList> exhibitions(
      ExhibitionPhaseQuery query);
  static drogon::Task<Exhibition> exhibition(long id);
  static drogon::Task<std::pair<std::string, std::string>> exhibitionCover(long id);
};

}  // namespace dcsv
