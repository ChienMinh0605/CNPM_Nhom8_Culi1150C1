#pragma once

#include <drogon/utils/coroutine.h>

#include "integrations/ChatModel.h"
#include "models/Assistant.h"

namespace dcsv {

// US26 – Trợ lý hỏi đáp trên cổng công khai (FR51): tìm bài liên quan trong CSDL,
// đưa cho mô hình AI và trả lời kèm nguồn. Tiêm ChatModel theo quan hệ Tập hợp.
class AssistantService {
 public:
  explicit AssistantService(const ChatModel &model) : model_(model) {}

  static const AssistantService &defaultInstance();

  // Hết lượt hỏi (FR52) thì ném ChatModelError TOO_MANY_QUESTIONS.
  drogon::Task<AssistantAnswer> ask(AskRequest request,
                                    std::string clientIp) const;

 private:
  const ChatModel &model_;
};

}  // namespace dcsv
