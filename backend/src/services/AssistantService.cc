#include "services/AssistantService.h"

#include <drogon/drogon.h>

#include <ctime>

#include "integrations/OpenAiChatModel.h"
#include "repositories/PublicRepository.h"
#include "services/PublicService.h"
#include "utils/Env.h"
#include "utils/RateLimit.h"

namespace dcsv {

namespace {

constexpr long ARTICLES = 5;

// Ngày theo giờ Việt Nam (UTC+7, không đổi giờ theo mùa), YYYY-MM-DD.
std::string vnToday() {
  const std::time_t now = std::time(nullptr) + 7 * 3600;
  std::tm utc{};
  gmtime_r(&now, &utc);
  char buffer[16];
  std::strftime(buffer, sizeof buffer, "%Y-%m-%d", &utc);
  return buffer;
}

// Mỗi câu hỏi tốn tiền hoặc hạn mức của dịch vụ AI, mà ai cũng gọi được.
void checkLimits(const std::string &clientIp) {
  static RateLimit perVisitor(20, std::chrono::minutes(10));
  static RateLimit perDay(envInt("AI_DAILY_LIMIT", 300), std::chrono::hours(24));
  if (!perVisitor.allow(clientIp)) {
    throw ChatModelError("TOO_MANY_QUESTIONS",
                         "Bạn hỏi hơi nhanh, vài phút nữa hãy hỏi tiếp");
  }
  if (!perDay.allow("")) {
    throw ChatModelError("TOO_MANY_QUESTIONS",
                         "Hôm nay trợ lý đã hết lượt trả lời, mời bạn quay lại sau");
  }
}

}  // namespace

const AssistantService &AssistantService::defaultInstance() {
  static const AssistantService instance(OpenAiChatModel::defaultInstance());
  return instance;
}

drogon::Task<AssistantAnswer> AssistantService::ask(AskRequest request,
                                                    std::string clientIp) const {
  checkLimits(clientIp);
  const auto db = drogon::app().getDbClient();
  AssistantContext context;
  context.today = vnToday();
  // shortcut: danh mục đưa vào tối đa 100 hiện vật; nhiều hơn thì chỉ đưa các
  // hiện vật tìm được theo câu hỏi.
  // Tham số và kết quả của co_await đều để ở biến có tên: GCC 11 hủy hai lần đối
  // tượng tạm tạo ngay trong biểu thức co_await.
  ArtifactQuery all;
  all.pageSize = ArtifactQuery::MAX_PAGE_SIZE;
  ArtifactPage page = co_await PublicRepository::findArtifactPage(db, all);
  context.catalogue = std::move(page.items);
  const std::string text = request.searchText();
  context.articles =
      co_await PublicRepository::findForQuestion(db, text, ARTICLES);
  const ExhibitionPhaseQuery allPhases;
  PublicExhibitionList exhibitions =
      co_await PublicService::exhibitions(allPhases);
  context.exhibitions = std::move(exhibitions.items);
  context.visit = co_await PublicService::visitInfo();
  const auto messages = assistantMessages(request, context);
  const std::string reply = co_await model_.reply(messages);
  co_return AssistantAnswer::fromReply(reply, context.catalogue);
}

}  // namespace dcsv
