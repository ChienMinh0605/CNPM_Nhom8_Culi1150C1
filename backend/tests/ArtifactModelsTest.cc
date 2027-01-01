#include <gtest/gtest.h>

#include "models/Artifact.h"
#include "models/MediaAsset.h"
#include "models/Zone.h"

using namespace dcsv;

namespace {

Json::Value parse(const std::string &text) {
  Json::Value json;
  Json::Reader().parse(text, json);
  return json;
}

}  // namespace

TEST(ArtifactModel, RequestNeedsZoneNameDatingMaterial) {
  std::string error;
  const auto request = ArtifactRequest::fromJson(
      parse(R"({"zoneId":2,"name":" Trống đồng ","dating":"Đông Sơn",)"
            R"("material":"Đồng","storageLocation":"Kho A"})"),
      &error);
  ASSERT_TRUE(request) << error;
  EXPECT_EQ(request->zoneId, 2);
  EXPECT_EQ(request->name, "Trống đồng");
  EXPECT_EQ(request->storageLocation, "Kho A");
  EXPECT_EQ(request->dimensions, "");

  EXPECT_FALSE(ArtifactRequest::fromJson(
      parse(R"({"name":"A","dating":"B","material":"C"})"), &error));
  EXPECT_FALSE(ArtifactRequest::fromJson(
      parse(R"({"zoneId":1,"name":"A","dating":"B","material":"  "})"), &error));
  EXPECT_EQ(error, "Cần nhập tên, niên đại và chất liệu");
  EXPECT_FALSE(ArtifactRequest::fromJson(
      parse(R"({"zoneId":1,"name":"A","dating":"B","material":"C","dimensions":5})"),
      &error));
  EXPECT_FALSE(ArtifactRequest::fromJson(parse("[]"), &error));
}

TEST(ArtifactRequest, TimelineYearsComeInPairs) {  // FR48
  const auto years = [](const std::string &fields) {
    std::string error;
    return ArtifactRequest::fromJson(
        parse(R"({"zoneId":1,"name":"A","dating":"B","material":"C")" + fields +
              "}"),
        &error);
  };
  ASSERT_TRUE(years(""));
  EXPECT_FALSE(years("")->yearFrom);
  const auto bc = years(R"(,"yearFrom":-300,"yearTo":-101)");
  ASSERT_TRUE(bc);
  EXPECT_EQ(*bc->yearFrom, -300);
  EXPECT_EQ(*bc->yearTo, -101);
  for (const char *bad :
       {R"(,"yearFrom":1057)", R"(,"yearFrom":1121,"yearTo":1057)",
        R"(,"yearFrom":0,"yearTo":5)", R"(,"yearFrom":"1","yearTo":5)",
        R"(,"yearFrom":1.5,"yearTo":5)", R"(,"yearFrom":1,"yearTo":10000)"}) {
    EXPECT_FALSE(years(bad)) << bad;
  }

  Artifact artifact;
  EXPECT_TRUE(artifact.toPublicJson()["yearFrom"].isNull());
  artifact.yearFrom = artifact.yearTo = -1400;
  EXPECT_EQ(artifact.toPublicJson()["yearFrom"].asInt(), -1400);
  EXPECT_EQ(artifact.toDetailJson()["yearTo"].asInt(), -1400);
}

TEST(ArtifactModel, EditorJsonHasNoInternalKeys) {
  Artifact artifact;
  artifact.id = 1;
  artifact.code = "DCSV-KN-0001";
  EXPECT_TRUE(artifact.toJson()["coverMediaId"].isNull());
  EXPECT_FALSE(artifact.toDetailJson().isMember("storageLocation"));
  EXPECT_FALSE(artifact.toDetailJson().isMember("conservationStatus"));
  artifact.storageLocation = "Kho A";
  artifact.conservationStatus = "Tốt";
  artifact.coverMediaId = 9;
  EXPECT_EQ(artifact.toDetailJson()["storageLocation"].asString(), "Kho A");
  EXPECT_EQ(artifact.toJson()["coverMediaId"].asInt64(), 9);
  EXPECT_FALSE(artifact.toJson().isMember("media"));
  EXPECT_TRUE(artifact.toDetailJson()["media"].isArray());
}

TEST(ArtifactModel, QueryParamsDefaultsAndLimits) {
  std::string error;
  auto query = ArtifactQuery::fromParams({}, &error);
  ASSERT_TRUE(query);
  EXPECT_EQ(query->page, 1);
  EXPECT_EQ(query->pageSize, 20);
  EXPECT_EQ(query->zoneId, 0);

  query = ArtifactQuery::fromParams(
      {{"q", " bình "}, {"zoneId", "3"}, {"status", "PUBLISHED"},
       {"page", "2"}, {"pageSize", "500"}},
      &error);
  ASSERT_TRUE(query);
  EXPECT_EQ(query->q, "bình");
  EXPECT_EQ(query->zoneId, 3);
  EXPECT_EQ(query->pageSize, 100);

  EXPECT_FALSE(ArtifactQuery::fromParams({{"status", "draft"}}, &error));
  EXPECT_FALSE(ArtifactQuery::fromParams({{"page", "0"}}, &error));
  EXPECT_FALSE(ArtifactQuery::fromParams({{"page", "-1"}}, &error));
  EXPECT_FALSE(ArtifactQuery::fromParams({{"zoneId", "abc"}}, &error));
}

TEST(ArtifactModel, PageJsonHasTotal) {
  ArtifactPage page;
  page.items.resize(2);
  page.total = 57;
  const Json::Value json = page.toJson();
  EXPECT_EQ(json["items"].size(), 2u);
  EXPECT_EQ(json["total"].asInt64(), 57);
}

TEST(MediaModel, PublicNeedsSourceAndLicense) {
  std::string error;
  EXPECT_TRUE(MediaUpdateRequest::fromJson(
      parse(R"({"title":"Mặt trống","visibility":"INTERNAL"})"), &error));
  EXPECT_FALSE(MediaUpdateRequest::fromJson(
      parse(R"({"source":"Bảo tàng","license":"","visibility":"PUBLIC"})"),
      &error));
  EXPECT_EQ(error, "Ảnh công khai phải ghi nguồn và giấy phép");
  EXPECT_TRUE(MediaUpdateRequest::fromJson(
      parse(R"({"source":"Bảo tàng","license":"CC BY 4.0","visibility":"PUBLIC"})"),
      &error));
  EXPECT_FALSE(MediaUpdateRequest::fromJson(
      parse(R"({"visibility":"SECRET"})"), &error));
}

TEST(MediaModel, VideoRequestTakesYoutubeId) {
  std::string error;
  const auto video = VideoRequest::fromJson(
      parse(R"({"url":"https://youtu.be/dQw4w9WgXcQ","title":"Giới thiệu"})"),
      &error);
  ASSERT_TRUE(video);
  EXPECT_EQ(video->youtubeId, "dQw4w9WgXcQ");
  EXPECT_FALSE(VideoRequest::fromJson(parse(R"({"url":"https://vimeo.com/1"})"),
                                      &error));
  EXPECT_FALSE(VideoRequest::fromJson(parse(R"({})"), &error));
}

TEST(MediaModel, OrderRequestRejectsDuplicatesAndBadCover) {
  std::string error;
  auto order = MediaOrderRequest::fromJson(parse(R"({"ids":[3,1,2],"coverId":1})"),
                                           &error);
  ASSERT_TRUE(order);
  EXPECT_EQ(order->ids, (std::vector<long>{3, 1, 2}));
  EXPECT_EQ(order->coverId, 1);
  order = MediaOrderRequest::fromJson(parse(R"({"ids":[],"coverId":null})"), &error);
  ASSERT_TRUE(order);
  EXPECT_FALSE(order->coverId);
  EXPECT_FALSE(MediaOrderRequest::fromJson(parse(R"({"ids":[1,1]})"), &error));
  EXPECT_FALSE(MediaOrderRequest::fromJson(parse(R"({"ids":["1"]})"), &error));
  EXPECT_FALSE(MediaOrderRequest::fromJson(parse(R"({"ids":[1],"coverId":"x"})"),
                                           &error));
}

TEST(MediaModel, JsonDependsOnType) {
  MediaAsset image;
  image.contentType = "image/png";
  image.fileKey = "bimat";
  EXPECT_EQ(image.toJson()["contentType"].asString(), "image/png");
  EXPECT_FALSE(image.toJson().isMember("youtubeId"));
  EXPECT_FALSE(image.toJson().isMember("fileKey"));
  MediaAsset video;
  video.type = "VIDEO";
  video.youtubeId = "dQw4w9WgXcQ";
  EXPECT_EQ(video.toJson()["youtubeId"].asString(), "dQw4w9WgXcQ");
  EXPECT_FALSE(video.toJson().isMember("contentType"));
  MediaAsset audio;
  audio.type = "AUDIO";
  audio.contentType = "audio/mpeg";
  EXPECT_EQ(audio.toJson()["contentType"].asString(), "audio/mpeg");
  EXPECT_FALSE(audio.toJson().isMember("youtubeId"));
}

TEST(ZoneModel, NameAndPeriodRequired) {
  std::string error;
  const auto zone = ZoneRequest::fromJson(
      parse(R"({"name":"Khởi nguồn","periodRange":"Tiền sử"})"), &error);
  ASSERT_TRUE(zone);
  EXPECT_EQ(zone->description, "");
  EXPECT_FALSE(ZoneRequest::fromJson(parse(R"({"name":"Khởi nguồn"})"), &error));
  EXPECT_FALSE(ZoneRequest::fromJson(
      parse(R"({"name":"","periodRange":"x","description":"y"})"), &error));
  const Json::Value json = Zone{1, "KN", "Khởi nguồn", "Tiền sử", "", 1, true, 4}.toJson();
  EXPECT_EQ(json["artifactCount"].asInt64(), 4);
  EXPECT_TRUE(json["hasCover"].asBool());
  EXPECT_EQ(json.size(), 8u);
}
