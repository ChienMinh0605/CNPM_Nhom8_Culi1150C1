#include <gtest/gtest.h>

#include "models/Artifact.h"
#include "models/Content.h"

using namespace dcsv;

namespace {

Json::Value parse(const std::string &text) {
  Json::Value json;
  Json::Reader().parse(text, json);
  return json;
}

}  // namespace

TEST(ContentModel, ArtifactAndExhibitionTypes) {
  EXPECT_TRUE(isContentType("artifact"));
  EXPECT_TRUE(isContentType("exhibition"));
  EXPECT_FALSE(isContentType("artifacts"));
  EXPECT_FALSE(isContentType(""));
}

TEST(ContentModel, ItemJsonHasNullsForMissingFields) {
  ContentItem item;
  item.id = 5;
  item.title = "Trống đồng";
  item.code = "DCSV-KN-0001";
  item.updatedAt = "2026-11-27T09:00:00+07:00";
  Json::Value json = item.toJson();
  EXPECT_EQ(json["type"].asString(), "artifact");
  EXPECT_EQ(json["id"].asInt64(), 5);
  EXPECT_EQ(json["status"].asString(), "DRAFT");
  EXPECT_TRUE(json["rejectReason"].isNull());
  EXPECT_TRUE(json["editorName"].isNull());
  EXPECT_TRUE(json["submittedAt"].isNull());
  item.rejectReason = "Thiếu nguồn";
  item.editorName = "Hải";
  EXPECT_EQ(item.toJson()["rejectReason"].asString(), "Thiếu nguồn");
  EXPECT_EQ(item.toJson()["editorName"].asString(), "Hải");
}

TEST(ContentModel, QueryStatusIsOptionalButChecked) {
  std::string error;
  EXPECT_EQ(ContentQuery::fromParams({}, &error)->status, "");
  EXPECT_EQ(ContentQuery::fromParams({{"status", "PENDING"}}, &error)->status,
            "PENDING");
  EXPECT_FALSE(ContentQuery::fromParams({{"status", "pending"}}, &error));
}

TEST(ContentModel, PublicDescriptionLimitsCountCharacters) {
  std::string error;
  auto request = PublicDescriptionRequest::fromJson(
      parse(R"j({"summary":" Tóm tắt ","publicDescription":"![a](media:4)"})j"),
      &error);
  ASSERT_TRUE(request) << error;
  EXPECT_EQ(request->summary, "Tóm tắt");
  EXPECT_EQ(request->mediaIds, (std::set<long>{4}));

  // Rỗng vẫn lưu được khi còn Nháp; thiếu trường thì không.
  EXPECT_TRUE(PublicDescriptionRequest::fromJson(
      parse(R"({"summary":"","publicDescription":""})"), &error));
  EXPECT_FALSE(PublicDescriptionRequest::fromJson(parse(R"({"summary":"a"})"), &error));
  EXPECT_FALSE(PublicDescriptionRequest::fromJson(
      parse(R"({"summary":1,"publicDescription":""})"), &error));

  // 200 chữ "ố" (400+ byte) vẫn đúng giới hạn; 201 thì quá.
  std::string summary;
  for (int i = 0; i < 200; ++i) summary += "ố";
  Json::Value body;
  body["summary"] = summary;
  body["publicDescription"] = std::string(20000, 'a');
  EXPECT_TRUE(PublicDescriptionRequest::fromJson(body, &error)) << error;
  body["summary"] = summary + "ố";
  EXPECT_FALSE(PublicDescriptionRequest::fromJson(body, &error));
  EXPECT_EQ(error, "Tóm tắt tối đa 200 ký tự");
  body["summary"] = summary;
  body["publicDescription"] = std::string(20001, 'a');
  EXPECT_FALSE(PublicDescriptionRequest::fromJson(body, &error));
}

TEST(ContentModel, RejectNeedsReason) {
  std::string error;
  auto request = RejectRequest::fromJson(parse(R"({"reason":" Thiếu ảnh "})"), &error);
  ASSERT_TRUE(request);
  EXPECT_EQ(request->reason, "Thiếu ảnh");
  EXPECT_FALSE(RejectRequest::fromJson(parse(R"({"reason":"   "})"), &error));
  EXPECT_EQ(error, "Cần nhập lý do từ chối");
  EXPECT_FALSE(RejectRequest::fromJson(parse("{}"), &error));
}

TEST(ContentModel, ArtifactDetailHasPublicFields) {
  Artifact artifact;
  Json::Value json = artifact.toDetailJson();
  EXPECT_EQ(json["summary"].asString(), "");
  EXPECT_EQ(json["publicDescription"].asString(), "");
  EXPECT_TRUE(json["editorId"].isNull());
  EXPECT_TRUE(json["editorName"].isNull());
  EXPECT_TRUE(json["rejectReason"].isNull());
  EXPECT_TRUE(json["submittedAt"].isNull());
  EXPECT_TRUE(json["publishedAt"].isNull());
  artifact.editorId = 4;
  artifact.publishedAt = "2026-11-27T09:00:00+07:00";
  json = artifact.toDetailJson();
  EXPECT_EQ(json["editorId"].asInt64(), 4);
  EXPECT_EQ(json["publishedAt"].asString(), "2026-11-27T09:00:00+07:00");
  EXPECT_FALSE(artifact.toJson().isMember("summary"));  // danh sách không đổi
}
