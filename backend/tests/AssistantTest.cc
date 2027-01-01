#include <gtest/gtest.h>

#include "models/Assistant.h"
#include "utils/RateLimit.h"

using namespace dcsv;

namespace {

Artifact artifact(const std::string &code, const std::string &name) {
  Artifact item;
  item.code = code;
  item.name = name;
  return item;
}

}  // namespace

TEST(AskRequest, KeepsLastTurnsAndLimitsLength) {  // FR51
  Json::Value body;
  std::string error;
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
  body["question"] = "  ";
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
  for (int i = 0; i < 500; ++i) body["question"] = body["question"].asString() + "ố";
  ASSERT_TRUE(AskRequest::fromJson(body, &error)) << error;
  body["question"] = body["question"].asString() + "ố";
  EXPECT_FALSE(AskRequest::fromJson(body, &error));

  body["question"] = "Nó ở đâu?";
  EXPECT_EQ(AskRequest::fromJson(body, &error)->searchText(), "Nó ở đâu?");
  for (int i = 1; i <= 5; ++i) {
    Json::Value turn;
    turn["question"] = "Câu " + std::to_string(i);
    // 1 byte rồi toàn ký tự 3 byte, để chỗ cắt rơi vào giữa một ký tự.
    std::string answer = "a";
    for (int k = 0; k < 2000; ++k) answer += "ố";
    turn["answer"] = answer;
    turn["codes"].append("DCSV-KN-0002");
    turn["codes"].append(7);
    body["history"].append(turn);
  }
  const auto request = AskRequest::fromJson(body, &error);
  ASSERT_TRUE(request) << error;
  ASSERT_EQ(request->history.size(), 3u);
  EXPECT_EQ(request->history[0].question, "Câu 3");
  EXPECT_EQ(request->history[0].answer.size(), 1u + 999 * 3);
  EXPECT_EQ(request->searchText(), "Câu 5 Nó ở đâu?");
  EXPECT_EQ(request->history[2].codes,
            std::vector<std::string>{"DCSV-KN-0002"});

  body["history"][4].removeMember("answer");
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
  body["history"] = "x";
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
}

TEST(AskRequest, ListingQuestionsNeedReasoning) {  // FR51
  AskRequest request;
  for (const char *hard : {"Liệt kê các tượng", "Hãy so sánh hai trống",
                           "Hiện vật nào bằng đá?", "Bảo tàng có những ấn nào?",
                           "Lập lộ trình 30 phút"}) {
    request.question = hard;
    EXPECT_TRUE(request.needsReasoning()) << hard;
  }
  for (const char *easy : {"Nó ở đâu?", "Giá vé bao nhiêu?", "Cửu đỉnh là gì?"}) {
    request.question = easy;
    EXPECT_FALSE(request.needsReasoning()) << easy;
  }
}

TEST(Assistant, PromptHasPublicDataOnly) {  // FR51, NFR04
  AssistantContext context;
  context.today = "2027-01-01";
  Artifact drum = artifact("DCSV-KN-0002", "Trống đồng Ngọc Lũ");
  drum.publicDescription = "Bài về trống";
  drum.storageLocation = "Kho bí mật";
  drum.expertDescription = "Ghi chú nội bộ";
  drum.zoneName = "Khởi nguồn";
  drum.material = "Đồng";
  Artifact treasure = artifact("DCSV-HT-0001", "Cửu đỉnh");
  treasure.publicDescription = "Được công nhận **Bảo vật quốc gia**";
  treasure.zoneName = "Hoàng triều";
  Artifact axe = artifact("DCSV-KN-0001", "Rìu đá");
  axe.publicDescription = "Hiện vật này không phải Bảo vật quốc gia";
  axe.zoneName = "Khởi nguồn";
  context.catalogue = {axe, drum, treasure};
  context.related = {"DCSV-KN-0002"};
  DayAvailability day;
  day.date = "2027-01-02";
  day.slots.push_back({TimeSlot{1, "08:00", "10:00", 50}, 12});
  context.days = {day, DayAvailability{"2027-01-03", true, "Bảo trì", {}}};
  Exhibition exhibition;
  exhibition.title = "Ký ức trên đá";
  exhibition.phase = "UPCOMING";
  exhibition.startDate = "2027-01-31";
  context.exhibitions = {exhibition};
  AskRequest request;
  request.question = "Trống có gì?";
  request.history.push_back({"Chào", "Chào bạn", {}});

  const auto messages = assistantMessages(request, context);
  ASSERT_EQ(messages.size(), 4u);
  EXPECT_EQ(messages[0].role, "system");
  EXPECT_NE(messages[0].content.find("Bài về trống"), std::string::npos);
  EXPECT_NE(messages[0].content.find(
                "3 hiện vật, chia 2 khu: Hoàng triều 1; Khởi nguồn 2;"),
            std::string::npos);
  EXPECT_NE(messages[0].content.find("Trong đó 1 hiện vật"), std::string::npos);
  EXPECT_NE(messages[0].content.find("Chỗ còn trống thứ Bảy 02/01/2027: "
                                     "08:00–10:00 còn 12 chỗ"),
            std::string::npos);
  EXPECT_NE(messages[0].content.find("Chủ nhật 03/01/2027: đóng cửa"),
            std::string::npos);
  // Bài đầy đủ chỉ của hiện vật liên quan và hiện vật đang mở.
  EXPECT_EQ(messages[0].content.find("## [DCSV-HT-0001]"), std::string::npos);
  EXPECT_EQ(messages[0].content.find("Khách đang xem"), std::string::npos);
  request.artifactCode = "DCSV-HT-0001";
  const std::string opened = assistantMessages(request, context)[0].content;
  EXPECT_NE(opened.find("## [DCSV-HT-0001]"), std::string::npos);
  EXPECT_NE(opened.find("Khách đang xem hiện vật Cửu đỉnh"), std::string::npos);
  EXPECT_NE(opened.find("- Đồng: Trống đồng Ngọc Lũ [DCSV-KN-0002]\n"),
            std::string::npos);
  EXPECT_EQ(opened.find("- Vàng:"), std::string::npos);
  request.history.back().codes = {"DCSV-KN-0001"};
  const auto followed = assistantMessages(request, context);
  EXPECT_NE(followed[0].content.find("## [DCSV-KN-0001]"), std::string::npos);
  EXPECT_EQ(followed[2].content, "Chào bạn [DCSV-KN-0001]");
  request.artifactCode = "khong-co";
  EXPECT_EQ(assistantMessages(request, context)[0].content.find("Khách đang xem"),
            std::string::npos);
  EXPECT_NE(messages[0].content.find("Sắp diễn ra: Ký ức trên đá (31/01/2027"),
            std::string::npos);
  EXPECT_EQ(messages[0].content.find("Kho bí mật"), std::string::npos);
  EXPECT_EQ(messages[0].content.find("Ghi chú nội bộ"), std::string::npos);
  EXPECT_EQ(messages[2].role, "assistant");
  EXPECT_EQ(messages[3].content, "Trống có gì?");
}

TEST(Assistant, ReplyCodesBecomeSources) {  // FR51
  const std::vector<Artifact> catalogue{artifact("DCSV-KN-0002", "Ngọc Lũ"),
                                        artifact("DCSV-KN-0003", "Hoàng Hạ")};
  const auto answer = AssistantAnswer::fromReply(
      "Có **Ngọc Lũ** [DCSV-KN-0002] và Hoàng Hạ [DCSV-KN-0003, DCSV-KN-0002].\n"
      "Còn cái lạ [DCSV-XX-9999].",
      catalogue);
  EXPECT_EQ(answer.answer,
            "Có **Ngọc Lũ** và Hoàng Hạ.\nCòn cái lạ.");
  const Json::Value json = answer.toJson();
  ASSERT_EQ(json["sources"].size(), 2u);
  EXPECT_EQ(json["sources"][1]["code"].asString(), "DCSV-KN-0003");
  EXPECT_EQ(json["sources"][0]["name"].asString(), "Ngọc Lũ");
  EXPECT_EQ(AssistantAnswer::fromReply("Gồm:\n* **A**: 1\n  * B\n**C** * 2", {}).answer,
            "Gồm:\n- **A**: 1\n- B\n**C** * 2");
  EXPECT_TRUE(AssistantAnswer::fromReply("Chào bạn", {}).toJson()["sources"].isArray());
}

TEST(Assistant, EnglishQuestionAsksForEnglishAnswer) {  // FR51
  const auto sent = [](const std::string &question) {
    AskRequest request;
    request.question = question;
    return assistantMessages(request, AssistantContext{}).back().content;
  };
  EXPECT_EQ(sent("How much is a ticket?"),
            "How much is a ticket?\n(Answer in English.)");
  EXPECT_EQ(sent("gia ve the nao, do ai ban"), "gia ve the nao, do ai ban");
  EXPECT_EQ(sent("Trống đồng is gì?"), "Trống đồng is gì?");
}

TEST(Assistant, NamedArtifactWithoutCodeIsStillASource) {  // FR51
  const std::vector<Artifact> catalogue{
      artifact("DCSV-HT-0012", "Ngục trung nhật ký (Nhật ký trong tù)"),
      artifact("DCSV-KN-0003", "Trống đồng Hoàng Hạ")};
  const auto answer =
      AssistantAnswer::fromReply("Cuốn **ngục trung nhật ký** viết năm 1942.", catalogue);
  ASSERT_EQ(answer.sources.size(), 1u);
  EXPECT_EQ(answer.sources[0].code, "DCSV-HT-0012");
}

TEST(Assistant, FollowUpLineBecomesSuggestions) {  // FR51
  const std::vector<Artifact> catalogue{artifact("DCSV-KN-0002", "Ngọc Lũ")};
  const auto answer = AssistantAnswer::fromReply(
      "Trống đẹp [DCSV-KN-0002].\n\n**HỎI TIẾP:** Đúc khi nào? | | Ở đâu "
      "[DCSV-KN-0002]? | Ba? | Bốn?\n",
      catalogue);
  EXPECT_EQ(answer.answer, "Trống đẹp.");
  EXPECT_EQ(answer.followUps,
            (std::vector<std::string>{"Đúc khi nào?", "Ở đâu?", "Ba?"}));
  EXPECT_EQ(answer.toJson()["followUps"].size(), 3u);
  EXPECT_TRUE(answer.toJson()["sources"][0]["coverMediaId"].isNull());
  EXPECT_TRUE(AssistantAnswer::fromReply("Chào", {}).toJson()["followUps"].empty());
}

TEST(Assistant, UnansweredAndStoredQuestionJson) {  // FR54
  EXPECT_TRUE(AssistantAnswer::fromReply("Bảo tàng chưa có thông tin này.", {})
                  .unanswered());
  const auto answer = AssistantAnswer::fromReply("Năm 1057.", {});
  EXPECT_FALSE(answer.unanswered());
  EXPECT_TRUE(answer.toJson()["id"].isNull());
  AssistantQuestion question;
  EXPECT_TRUE(question.toJson()["helpful"].isNull());
  question.helpful = false;
  EXPECT_FALSE(question.toJson()["helpful"].asBool());
  EXPECT_TRUE(question.toJson()["helpful"].isBool());
}

TEST(RateLimit, CountsPerKeyInsideWindow) {  // FR52
  using std::chrono::seconds;
  RateLimit limit(2, seconds(60));
  const RateLimit::Clock::time_point start{};
  EXPECT_TRUE(limit.allow("a", start));
  EXPECT_TRUE(limit.allow("a", start + seconds(30)));
  EXPECT_FALSE(limit.allow("a", start + seconds(59)));
  EXPECT_TRUE(limit.allow("b", start + seconds(59)));
  EXPECT_TRUE(limit.allow("a", start + seconds(60)));
  EXPECT_FALSE(limit.allow("a", start + seconds(61)));
}
