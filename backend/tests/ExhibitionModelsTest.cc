#include <gtest/gtest.h>

#include "models/Artifact.h"
#include "models/Exhibition.h"
#include "models/Portal.h"

using namespace dcsv;

namespace {

Json::Value parse(const std::string &text) {
  Json::Value json;
  Json::Reader().parse(text, json);
  return json;
}

std::optional<ExhibitionRequest> request(const std::string &text,
                                         std::string *error) {
  return ExhibitionRequest::fromJson(parse(text), error);
}

const char *VALID =
    R"({"title":" Trống đồng ","summary":"Ngắn","description":"# Bài",)"
    R"("startDate":"2026-12-01","endDate":"2027-01-31",)"
    R"("items":[{"artifactId":3,"caption":" Mở đầu "},{"artifactId":1}]})";

}  // namespace

TEST(ExhibitionModel, PhaseValues) {
  EXPECT_TRUE(isExhibitionPhase("CURRENT"));
  EXPECT_TRUE(isExhibitionPhase("UPCOMING"));
  EXPECT_TRUE(isExhibitionPhase("PAST"));
  EXPECT_FALSE(isExhibitionPhase("current"));
  EXPECT_FALSE(isExhibitionPhase(""));
}

TEST(ExhibitionModel, ParsesValidRequestInOrder) {
  std::string error;
  auto parsed = request(VALID, &error);
  ASSERT_TRUE(parsed) << error;
  EXPECT_EQ(parsed->title, "Trống đồng");
  EXPECT_EQ(parsed->startDate, "2026-12-01");
  ASSERT_EQ(parsed->items.size(), 2u);
  EXPECT_EQ(parsed->items[0].artifactId, 3);
  EXPECT_EQ(parsed->items[0].caption, "Mở đầu");
  EXPECT_EQ(parsed->items[1].artifactId, 1);
  EXPECT_EQ(parsed->items[1].caption, "");
}

TEST(ExhibitionModel, DraftMayHaveEmptyTextAndNoItems) {
  std::string error;
  EXPECT_TRUE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02"})", &error))
      << error;
}

TEST(ExhibitionModel, EndDateMustBeAfterStartDate) {  // FR25
  std::string error;
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-01"})", &error));
  EXPECT_EQ(error, "Ngày kết thúc phải sau ngày bắt đầu");
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-02","endDate":"2026-12-01"})", &error));
}

TEST(ExhibitionModel, RejectsBadInput) {
  std::string error;
  EXPECT_FALSE(request(R"({"startDate":"2026-12-01","endDate":"2026-12-02"})", &error));
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-02-30","endDate":"2026-12-02"})", &error));
  EXPECT_FALSE(request(R"({"title":"A","startDate":"2026-12-01"})", &error));
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02","summary":5})",
      &error));
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02","items":{}})",
      &error));
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02",)"
      R"("items":[{"artifactId":"1"}]})",
      &error));
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02",)"
      R"("items":[{"artifactId":0}]})",
      &error));
}

TEST(ExhibitionModel, RejectsDuplicateArtifact) {  // FR26
  std::string error;
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02",)"
      R"("items":[{"artifactId":1},{"artifactId":1}]})",
      &error));
  EXPECT_EQ(error, "Một hiện vật chỉ được chọn một lần");
}

TEST(ExhibitionModel, LengthLimitsCountUnicodeCharacters) {
  std::string error;
  std::string summary;
  for (int i = 0; i < 200; ++i) summary += "ệ";
  const std::string base =
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02","summary":")";
  EXPECT_TRUE(request(base + summary + "\"}", &error)) << error;
  EXPECT_FALSE(request(base + summary + "ệ\"}", &error));
  std::string items = "[";
  for (int i = 1; i <= 101; ++i) {
    items += (i > 1 ? "," : "") + std::string(R"({"artifactId":)") +
             std::to_string(i) + "}";
  }
  EXPECT_FALSE(request(
      R"({"title":"A","startDate":"2026-12-01","endDate":"2026-12-02","items":)" +
          items + "]}",
      &error));
  EXPECT_EQ(error, "Một triển lãm tối đa 100 hiện vật");
}

TEST(ExhibitionModel, PublicJsonHidesReviewFields) {  // NFR04
  Exhibition exhibition;
  exhibition.id = 2;
  exhibition.title = "Trống đồng";
  exhibition.status = "PUBLISHED";
  exhibition.editorId = 4;
  exhibition.editorName = "BTV";
  exhibition.rejectReason = "cũ";
  ExhibitionItem item;
  item.artifactId = 7;
  item.caption = "Lời dẫn";
  item.status = "PUBLISHED";
  item.coverMediaId = 9;
  exhibition.items.push_back(item);

  Json::Value detail = exhibition.toPublicDetailJson();
  for (const char *key : {"status", "editorId", "editorName", "rejectReason",
                          "submittedAt", "updatedAt", "createdAt"}) {
    EXPECT_FALSE(detail.isMember(key)) << key;
  }
  EXPECT_TRUE(detail["artifactCoverMediaId"].isNull());
  EXPECT_EQ(detail["items"][0]["caption"].asString(), "Lời dẫn");
  EXPECT_EQ(detail["items"][0]["coverMediaId"].asInt64(), 9);
  EXPECT_FALSE(detail["items"][0].isMember("status"));

  Json::Value staff = exhibition.toDetailJson();
  EXPECT_EQ(staff["status"].asString(), "PUBLISHED");
  EXPECT_EQ(staff["editorId"].asInt64(), 4);
  EXPECT_EQ(staff["rejectReason"].asString(), "cũ");
  EXPECT_EQ(staff["items"][0]["status"].asString(), "PUBLISHED");
  EXPECT_TRUE(staff["submittedAt"].isNull());
}

TEST(ExhibitionModel, PhaseQuery) {
  std::string error;
  auto all = ExhibitionPhaseQuery::fromParams({}, &error);
  ASSERT_TRUE(all);
  EXPECT_EQ(all->phase, "");
  auto past = ExhibitionPhaseQuery::fromParams({{"phase", "PAST"}}, &error);
  ASSERT_TRUE(past);
  EXPECT_EQ(past->phase, "PAST");
  EXPECT_FALSE(ExhibitionPhaseQuery::fromParams({{"phase", "SOON"}}, &error));
}

TEST(PortalModel, PublicArtifactHasNoInternalFields) {  // FR32, NFR04
  Artifact artifact;
  artifact.id = 1;
  artifact.code = "DCSV-KN-0001";
  artifact.summary = "Tóm tắt";
  artifact.conservationStatus = "Tốt";
  artifact.storageLocation = "Kho A";
  artifact.expertDescription = "Nội bộ";
  artifact.editorId = 3;
  artifact.editorName = "BTV";
  artifact.rejectReason = "Lý do";
  Json::Value json = artifact.toPublicDetailJson();
  for (const char *key :
       {"conservationStatus", "storageLocation", "expertDescription", "editorId",
        "editorName", "rejectReason", "status", "submittedAt", "updatedAt"}) {
    EXPECT_FALSE(json.isMember(key)) << key;
  }
  EXPECT_EQ(json["summary"].asString(), "Tóm tắt");
  EXPECT_TRUE(json["coverMediaId"].isNull());
  EXPECT_TRUE(json["media"].isArray());

  ArtifactPage page;
  page.items.push_back(artifact);
  page.total = 5;
  Json::Value list = page.toPublicJson();
  EXPECT_EQ(list["total"].asInt64(), 5);
  EXPECT_FALSE(list["items"][0].isMember("storageLocation"));
  EXPECT_FALSE(list["items"][0].isMember("status"));
}

TEST(PortalModel, HomeAndVisitInfoJson) {
  PublicHome home;
  Exhibition exhibition;
  exhibition.title = "A";
  exhibition.status = "PUBLISHED";
  home.currentExhibitions.push_back(exhibition);
  Json::Value json = home.toJson();
  EXPECT_TRUE(json["zones"].isArray());
  EXPECT_EQ(json["currentExhibitions"][0]["title"].asString(), "A");
  EXPECT_FALSE(json["currentExhibitions"][0].isMember("status"));
  EXPECT_TRUE(json["featuredArtifacts"].isArray());

  VisitInfo info;
  info.address = "Hà Nội";
  info.closedDays.push_back({"2026-12-25", "Bảo trì"});
  Json::Value visit = info.toJson();
  EXPECT_EQ(visit["address"].asString(), "Hà Nội");
  EXPECT_EQ(visit["closedDays"][0]["date"].asString(), "2026-12-25");
  EXPECT_TRUE(visit["ticketTypes"].isArray());
  EXPECT_TRUE(visit["timeSlots"].isArray());
}
