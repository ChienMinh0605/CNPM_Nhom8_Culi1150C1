#pragma once

#include <drogon/utils/coroutine.h>

#include <stdexcept>
#include <string>
#include <vector>

#include "models/Assistant.h"

namespace dcsv {

// Không gọi được mô hình AI. code: AI_NOT_CONFIGURED, AI_UNAVAILABLE.
struct ChatModelError : std::runtime_error {
  ChatModelError(std::string errorCode, const std::string &message)
      : std::runtime_error(message), code(std::move(errorCode)) {}
  std::string code;
};

// Giao diện trừu tượng mô hình hội thoại (US26).
class ChatModel {
 public:
  virtual ~ChatModel() = default;

  // Câu trả lời cho cuộc trò chuyện; lỗi thì ném ChatModelError. careful là câu
  // khó, chấp nhận chờ lâu hơn để suy luận kỹ.
  virtual drogon::Task<std::string> reply(std::vector<ChatMessage> messages,
                                          bool careful) const = 0;
};

}  // namespace dcsv
