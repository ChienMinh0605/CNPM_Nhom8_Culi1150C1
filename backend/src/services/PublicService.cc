#include "services/PublicService.h"

#include <drogon/drogon.h>

#include "repositories/ExhibitionRepository.h"
#include "repositories/MediaAssetRepository.h"
#include "repositories/PublicRepository.h"
#include "repositories/TicketTypeRepository.h"
#include "repositories/TimeSlotRepository.h"
#include "services/ArtifactService.h"
#include "utils/Env.h"

namespace dcsv {

namespace {

constexpr long FEATURED_COUNT = 8;
constexpr long CLOSED_DAYS_SHOWN = 10;

drogon::orm::DbClientPtr db() { return drogon::app().getDbClient(); }

ArtifactError notFound(const char *message) {
  return ArtifactError("NOT_FOUND", message);
}

}  // namespace

drogon::Task<PublicHome> PublicService::home() {
  PublicHome home;
  home.zones = co_await PublicRepository::findZones(db());
  home.currentExhibitions =
      co_await ExhibitionRepository::findPublished(db(), "CURRENT");
  home.featuredArtifacts =
      co_await PublicRepository::findFeatured(db(), FEATURED_COUNT);
  co_return home;
}

drogon::Task<VisitInfo> PublicService::visitInfo() {
  VisitInfo info;
  // Triển khai thực tế có thể cấu hình địa chỉ qua biến MUSEUM_ADDRESS trong .env.
  info.address = env("MUSEUM_ADDRESS", "");
  info.ticketTypes = co_await TicketTypeRepository::findActive();
  info.timeSlots = co_await TimeSlotRepository::findAll();
  info.closedDays =
      co_await PublicRepository::findUpcomingClosedDays(db(), CLOSED_DAYS_SHOWN);
  co_return info;
}

drogon::Task<std::vector<Zone>> PublicService::zones() {
  co_return co_await PublicRepository::findZones(db());
}

drogon::Task<ArtifactPage> PublicService::artifacts(ArtifactQuery query) {
  co_return co_await PublicRepository::findArtifactPage(db(), std::move(query));
}

drogon::Task<Artifact> PublicService::artifact(std::string code) {
  auto artifact = co_await PublicRepository::findArtifactByCode(db(), code);
  if (!artifact) throw notFound("Không tìm thấy hiện vật");
  artifact->media =
      co_await MediaAssetRepository::findByArtifact(db(), artifact->id, false);
  co_return *artifact;
}

drogon::Task<std::pair<std::string, std::string>> PublicService::mediaFile(
    long id) {
  auto file = co_await PublicRepository::findMediaFile(db(), id);
  if (!file) throw notFound("Không tìm thấy ảnh");
  co_return *file;
}

drogon::Task<std::string> PublicService::qrLabels(long zoneId) {
  ArtifactQuery query;
  query.zoneId = zoneId;
  query.pageSize = ArtifactQuery::MAX_PAGE_SIZE;
  std::vector<Artifact> artifacts;
  for (;; ++query.page) {
    const ArtifactPage page =
        co_await PublicRepository::findArtifactPage(db(), query);
    artifacts.insert(artifacts.end(), page.items.begin(), page.items.end());
    if (page.items.empty() ||
        static_cast<long>(artifacts.size()) >= page.total) {
      break;
    }
  }
  co_return qrLabelsHtml(artifacts,
                         env("FRONTEND_URL", "http://localhost:5180"));
}

drogon::Task<PublicExhibitionList> PublicService::exhibitions(
    ExhibitionPhaseQuery query) {
  PublicExhibitionList list;
  list.items = co_await ExhibitionRepository::findPublished(db(), query.phase);
  co_return list;
}

drogon::Task<Exhibition> PublicService::exhibition(long id) {
  auto exhibition = co_await ExhibitionRepository::findById(db(), id, true, false);
  if (!exhibition) throw notFound("Không tìm thấy triển lãm");
  co_return *exhibition;
}

drogon::Task<std::pair<std::string, std::string>> PublicService::exhibitionCover(
    long id) {
  const auto cover = co_await ExhibitionRepository::findCover(db(), id, true);
  if (!cover) throw notFound("Không tìm thấy ảnh bìa");
  co_return std::make_pair(cover->fileKey, cover->contentType);
}

}  // namespace dcsv
