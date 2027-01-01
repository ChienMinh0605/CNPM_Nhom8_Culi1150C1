#pragma once

#include <string>
#include <vector>

#include "integrations/ChatModel.h"

namespace dcsv {

// Gọi dịch vụ AI theo chuẩn Chat Completions của OpenAI, nên dùng được Gemini,
// DeepSeek hoặc mô hình tự chạy (Ollama) chỉ bằng cấu hình AI_* trong .env.
class OpenAiChatModel : public ChatModel {
 public:
  static const OpenAiChatModel &defaultInstance();

  drogon::Task<std::string> reply(std::vector<ChatMessage> messages,
                                  bool careful) const override;
};

}  // namespace dcsv
