#include "services/AssistantService.h"

#include <drogon/drogon.h>

#include <ctime>

#include "integrations/OpenAiChatModel.h"
#include "repositories/AssistantRepository.h"
#include "repositories/PublicRepository.h"
#include "services/PublicService.h"
#include "services/TicketOrderService.h"
#include "utils/Env.h"
#include "utils/RateLimit.h"

namespace dcsv {

namespace {

constexpr long ARTICLES = 8;
constexpr int DAYS_AHEAD = 7;  // số ngày báo chỗ trống, tính cả hôm nay

// Ngày hôm nay cộng offset ngày theo giờ Việt Nam (UTC+7, không đổi giờ theo
// mùa), YYYY-MM-DD.
std::string vnDay(int offset) {
  const std::time_t now = std::time(nullptr) + 7 * 3600 + offset * 86400L;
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
  context.today = vnDay(0);
  // Tham số và kết quả của co_await đều để ở biến có tên: GCC 11 hủy hai lần đối
  // tượng tạm tạo ngay trong biểu thức co_await.
  // shortcut: danh mục đưa vào mọi hiện vật; quá vài trăm hiện vật thì lời gửi đi
  // quá dài, khi đó chỉ đưa các hiện vật tìm được theo câu hỏi.
  context.catalogue = co_await PublicRepository::findAllArticles(db);
  const std::string text = request.searchText();
  context.related = co_await PublicRepository::findForQuestion(db, text, ARTICLES);
  for (int i = 0; i < DAYS_AHEAD; ++i) {
    const std::string date = vnDay(i);
    DayAvailability day = co_await TicketOrderService::availability(date);
    context.days.push_back(std::move(day));
  }
  const ExhibitionPhaseQuery allPhases;
  PublicExhibitionList exhibitions =
      co_await PublicService::exhibitions(allPhases);
  context.exhibitions = std::move(exhibitions.items);
  context.visit = co_await PublicService::visitInfo();
  const auto messages = assistantMessages(request, context);
  const std::string reply =
      co_await model_.reply(messages, request.needsReasoning());
  AssistantAnswer answer = AssistantAnswer::fromReply(reply, context.catalogue);
  try {
    answer.id = co_await AssistantRepository::insert(
        db, request.question, answer.answer, answer.unanswered());
  } catch (const drogon::orm::DrogonDbException &e) {
    // Lưu để cải thiện thôi, không lưu được thì khách vẫn phải nhận câu trả lời.
    LOG_ERROR << "Không lưu được câu hỏi: " << e.base().what();
  }
  co_return answer;
}

drogon::Task<bool> AssistantService::rate(std::string id, bool helpful) {
  co_return co_await AssistantRepository::setHelpful(
      drogon::app().getDbClient(), std::move(id), helpful);
}

drogon::Task<std::vector<AssistantQuestion>> AssistantService::questions(
    std::string filter) {
  co_return co_await AssistantRepository::findRecent(
      drogon::app().getDbClient(), std::move(filter));
}

}  // namespace dcsv
