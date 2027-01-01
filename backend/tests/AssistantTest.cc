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
    body["history"].append(turn);
  }
  const auto request = AskRequest::fromJson(body, &error);
  ASSERT_TRUE(request) << error;
  ASSERT_EQ(request->history.size(), 3u);
  EXPECT_EQ(request->history[0].question, "Câu 3");
  EXPECT_EQ(request->history[0].answer.size(), 1u + 999 * 3);
  EXPECT_EQ(request->searchText(), "Câu 5 Nó ở đâu?");

  body["history"][4].removeMember("answer");
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
  body["history"] = "x";
  EXPECT_FALSE(AskRequest::fromJson(body, &error));
}

TEST(Assistant, PromptHasPublicDataOnly) {  // FR51, NFR04
  AssistantContext context;
  context.today = "2027-01-01";
  Artifact drum = artifact("DCSV-KN-0002", "Trống đồng Ngọc Lũ");
  drum.publicDescription = "Bài về trống";
  drum.storageLocation = "Kho bí mật";
  drum.expertDescription = "Ghi chú nội bộ";
  context.catalogue = {drum};
  context.articles = {drum};
  Exhibition exhibition;
  exhibition.title = "Ký ức trên đá";
  exhibition.phase = "UPCOMING";
  exhibition.startDate = "2027-01-31";
  context.exhibitions = {exhibition};
  AskRequest request;
  request.question = "Trống có gì?";
  request.history.push_back({"Chào", "Chào bạn"});

  const auto messages = assistantMessages(request, context);
  ASSERT_EQ(messages.size(), 4u);
  EXPECT_EQ(messages[0].role, "system");
  EXPECT_NE(messages[0].content.find("Bài về trống"), std::string::npos);
  EXPECT_NE(messages[0].content.find("Danh mục 1 hiện vật"), std::string::npos);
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
