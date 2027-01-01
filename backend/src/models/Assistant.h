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
    std::vector<std::string> codes;  // hiện vật đã hiện thẻ ở lượt đó
  };

  std::string question;
  std::vector<Turn> history;
  std::string artifactCode;  // hiện vật khách đang mở, "" là không có

  // { question, history?: [{ question, answer, codes? }], artifactCode? }. Lịch sử dài thì chỉ giữ
  // các lượt cuối, chữ quá dài thì cắt bớt.
  static std::optional<AskRequest> fromJson(const Json::Value &body,
                                            std::string *error);

  // Chữ dùng để tìm bài liên quan: câu này và câu hỏi ngay trước.
  std::string searchText() const;

  // Câu nhờ liệt kê, so sánh, gợi ý: phải lọc cả danh mục nên mô hình cần suy
  // luận kỹ hơn, trả lời nhanh thì hay nhầm.
  bool needsReasoning() const;
};

// Dữ liệu của bảo tàng mà trợ lý được phép dựa vào, chỉ gồm phần công khai.
struct AssistantContext {
  std::string today;  // YYYY-MM-DD
  std::vector<Artifact> catalogue;  // mọi hiện vật đã xuất bản, kèm bài
  std::vector<std::string> related;  // mã các hiện vật sát câu hỏi nhất
  std::vector<DayAvailability> days;  // chỗ còn trống vài ngày tới
  std::vector<Exhibition> exhibitions;
  VisitInfo visit;
};

// Lời dặn kèm dữ liệu, rồi lịch sử và câu hỏi. Danh mục có mọi hiện vật; bài
// đầy đủ chỉ kèm của hiện vật đang mở và các hiện vật trong related.
std::vector<ChatMessage> assistantMessages(const AskRequest &request,
                                           const AssistantContext &context);

// Câu trả lời: mã hiện vật mô hình ghi trong ngoặc vuông được gỡ khỏi chữ và
// đổi thành nguồn; mã không có trong danh mục thì bỏ. Hiện vật được gọi đúng tên
// mà mô hình quên ghi mã cũng thành nguồn. Dòng "HỎI TIẾP:" cuối bài
// thành các câu gợi ý.
struct AssistantAnswer {
  static constexpr std::size_t MAX_SOURCES = 12;
  static constexpr std::size_t MAX_FOLLOW_UPS = 3;

  std::optional<std::string> id;  // id câu đã lưu để khách đánh giá
  std::string answer;
  std::vector<Artifact> sources;
  std::vector<std::string> followUps;

  static AssistantAnswer fromReply(const std::string &reply,
                                   const std::vector<Artifact> &catalogue);

  // Trợ lý nói bảo tàng chưa có thông tin khách hỏi.
  bool unanswered() const;

  // { id, answer, sources: [{ code, name, dating, coverMediaId }],
  //   followUps: [] }
  Json::Value toJson() const;
};

// Một câu khách đã hỏi, cho nhân viên xem lại (FR54).
struct AssistantQuestion {
  std::string id;
  std::string askedAt;
  std::string question;
  std::string answer;
  bool unanswered = false;
  std::optional<bool> helpful;  // nullopt là khách chưa đánh giá

  // { id, askedAt, question, answer, unanswered, helpful }
  Json::Value toJson() const;
};

}  // namespace dcsv
