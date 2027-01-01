#pragma once

#include <json/json.h>

#include <optional>
#include <string>
#include <vector>

#include "models/Artifact.h"
#include "models/Exhibition.h"
#include "models/Portal.h"

namespace dcsv {

// Một tin trong cuộc trò chuyện gửi cho mô hình AI.
struct ChatMessage {
  std::string role;  // system, user, assistant
  std::string content;
};

// Câu hỏi của khách (US26, FR51) kèm vài lượt trước để hiểu "nó", "cái đó".
struct AskRequest {
  static constexpr std::size_t MAX_QUESTION = 500;  // ký tự
  static constexpr std::size_t MAX_HISTORY = 3;     // lượt hỏi đáp gần nhất

  struct Turn {
    std::string question;
    std::string answer;
  };

  std::string question;
  std::vector<Turn> history;

  // { question, history?: [{ question, answer }] }. Lịch sử dài thì chỉ giữ
  // các lượt cuối, chữ quá dài thì cắt bớt.
  static std::optional<AskRequest> fromJson(const Json::Value &body,
                                            std::string *error);

  // Chữ dùng để tìm bài liên quan: câu này và câu hỏi ngay trước.
  std::string searchText() const;
};

// Dữ liệu của bảo tàng mà trợ lý được phép dựa vào, chỉ gồm phần công khai.
struct AssistantContext {
  std::string today;  // YYYY-MM-DD
  std::vector<Artifact> catalogue;  // mọi hiện vật đã xuất bản, không có bài
  std::vector<Artifact> articles;   // vài hiện vật sát câu hỏi, có bài
  std::vector<Exhibition> exhibitions;
  VisitInfo visit;
};

// Lời dặn kèm dữ liệu, rồi lịch sử và câu hỏi.
std::vector<ChatMessage> assistantMessages(const AskRequest &request,
                                           const AssistantContext &context);

// Câu trả lời: mã hiện vật mô hình ghi trong ngoặc vuông được gỡ khỏi chữ và
// đổi thành nguồn; mã không có trong danh mục thì bỏ.
struct AssistantAnswer {
  static constexpr std::size_t MAX_SOURCES = 4;

  std::string answer;
  std::vector<Artifact> sources;

  static AssistantAnswer fromReply(const std::string &reply,
                                   const std::vector<Artifact> &catalogue);

  // { answer, sources: [{ code, name }] }
  Json::Value toJson() const;
};

}  // namespace dcsv
