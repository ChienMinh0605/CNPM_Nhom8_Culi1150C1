#pragma once

#include <drogon/orm/DbClient.h>
#include <drogon/utils/coroutine.h>

#include <string>
#include <vector>

#include "models/Assistant.h"

namespace dcsv {

// Câu hỏi khách gửi trợ lý (FR54).
class AssistantRepository {
 public:
  static constexpr int KEEP_DAYS = 90;

  // Lưu một lượt hỏi đáp, trả id. Xóa luôn các câu cũ hơn KEEP_DAYS ngày.
  static drogon::Task<std::string> insert(drogon::orm::DbClientPtr db,
                                          std::string question,
                                          std::string answer, bool unanswered);

  // false nếu không có câu này.
  static drogon::Task<bool> setHelpful(drogon::orm::DbClientPtr db,
                                       std::string id, bool helpful);

  // Tối đa 200 câu mới nhất. filter: "" mọi câu, "unanswered" câu bảo tàng chưa
  // có thông tin, "unhelpful" câu khách báo chưa đúng.
  static drogon::Task<std::vector<AssistantQuestion>> findRecent(
      drogon::orm::DbClientPtr db, std::string filter);
};

}  // namespace dcsv
