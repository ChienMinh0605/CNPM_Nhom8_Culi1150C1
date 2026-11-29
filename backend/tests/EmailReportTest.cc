#include <gtest/gtest.h>

#include "models/PasswordReset.h"
#include "models/Report.h"
#include "models/TicketOrder.h"
#include "utils/Mail.h"
#include "utils/Password.h"
#include "utils/QrPng.h"

using namespace dcsv;

namespace {

Json::Value parse(const std::string &text) {
  Json::Value json;
  Json::Reader().parse(text, json);
  return json;
}

unsigned int bigEndian(const std::string &data, std::size_t at) {
  unsigned int value = 0;
  for (std::size_t i = 0; i < 4; ++i) {
    value = (value << 8) | static_cast<unsigned char>(data[at + i]);
  }
  return value;
}

TicketOrder sampleOrder() {
  TicketOrder order;
  order.code = "A1B2C3D4E5F6";
  order.status = OrderStatus::Paid;
  order.visitDate = "2026-12-05";
  order.startTime = "08:00";
  order.endTime = "10:00";
  order.totalAmount = 1240000;
  order.createdAt = "2026-11-28T09:00:00+07:00";
  order.expiresAt = "2026-11-28T09:15:00+07:00";
  order.items.push_back({"Người lớn <VIP>", 31, 40000});
  return order;
}

}  // namespace

TEST(QrPng, ProducesSquarePngScaledWithBorder) {
  const std::string png = qrPng("A1B2C3D4E5F6", 4, 4);
  ASSERT_GT(png.size(), 33u);
  EXPECT_EQ(png.substr(0, 8), std::string("\x89PNG\r\n\x1a\n"));
  EXPECT_EQ(png.substr(12, 4), "IHDR");
  const unsigned int width = bigEndian(png, 16);
  EXPECT_EQ(width, bigEndian(png, 20));
  // Phiên bản 1 (21 ô) cộng lề 4 ô mỗi bên, mỗi ô 4 điểm ảnh.
  EXPECT_EQ(width, (21u + 8u) * 4u);
  EXPECT_EQ(png.substr(png.size() - 8, 4), "IEND");
}

TEST(Mail, EscapesHtml) {
  EXPECT_EQ(htmlEscape("<a href=\"x\">A & B</a>"),
            "&lt;a href=&quot;x&quot;&gt;A &amp; B&lt;/a&gt;");
}

TEST(Mail, Base64WrapsAt76) {
  const std::string encoded = base64Mime(std::string(100, 'a'));
  EXPECT_EQ(encoded.find("\r\n"), 76u);
  EXPECT_EQ(base64Mime("abc"), "YWJj\r\n");
}

TEST(Mail, BuildsMultipartWithInlineImage) {
  MailContent mail;
  mail.toAddress = "khach@example.com";
  mail.toName = "Khách";
  mail.subject = "Vé tham quan";
  mail.text = "chữ";
  mail.html = "<p>html</p>";
  mail.images.push_back({"qr", "image/png", "PNGDATA"});
  const std::string mime =
      buildMime(mail, "no-reply@dcsv.test", "Bảo tàng", "b1", "Sat, 28 Nov 2026");
  EXPECT_NE(mime.find("To: =?UTF-8?B?"), std::string::npos);
  EXPECT_NE(mime.find("<khach@example.com>"), std::string::npos);
  EXPECT_NE(mime.find("Subject: =?UTF-8?B?"), std::string::npos);
  EXPECT_NE(mime.find("multipart/alternative; boundary=\"b1-a\""), std::string::npos);
  EXPECT_NE(mime.find("multipart/related; boundary=\"b1-r\""), std::string::npos);
  EXPECT_NE(mime.find("Content-ID: <qr>"), std::string::npos);
  EXPECT_NE(mime.find("--b1-a--\r\n"), std::string::npos);
  EXPECT_NE(mime.find("--b1-r--\r\n"), std::string::npos);
  // Không dòng nào dài quá 998 ký tự (RFC 5322).
  std::size_t start = 0;
  for (std::size_t end; (end = mime.find("\r\n", start)) != std::string::npos;
       start = end + 2) {
    EXPECT_LE(end - start, 998u);
  }
}

TEST(PasswordReset, Sha256Hex) {
  EXPECT_EQ(sha256Hex("abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
}

TEST(PasswordReset, ParsesRequests) {  // FR04
  std::string error;
  auto forgot = ForgotPasswordRequest::fromJson(parse(R"({"email":" A@X.VN "})"), &error);
  ASSERT_TRUE(forgot);
  EXPECT_EQ(forgot->email, "a@x.vn");
  EXPECT_FALSE(ForgotPasswordRequest::fromJson(parse(R"({"email":"abc"})"), &error));
  EXPECT_FALSE(ForgotPasswordRequest::fromJson(parse("{}"), &error));

  auto reset = ResetPasswordRequest::fromJson(
      parse(R"({"token":"abc","password":"matkhau123"})"), &error);
  ASSERT_TRUE(reset);
  EXPECT_EQ(reset->token, "abc");
  EXPECT_FALSE(ResetPasswordRequest::fromJson(
      parse(R"({"token":"","password":"matkhau123"})"), &error));
  EXPECT_FALSE(ResetPasswordRequest::fromJson(
      parse(R"({"token":"abc","password":"ngan1"})"), &error));
  EXPECT_FALSE(ResetPasswordRequest::fromJson(
      parse(R"({"token":"abc","password":"chicochu"})"), &error));
}

TEST(PasswordReset, MailEscapesNameAndHasLink) {
  const auto mail = passwordResetMail("a@x.vn", "<b>An</b>",
                                      "http://x/#/dat-lai-mat-khau?token=t&u=1", 30);
  EXPECT_EQ(mail.toAddress, "a@x.vn");
  EXPECT_NE(mail.html.find("&lt;b&gt;An&lt;/b&gt;"), std::string::npos);
  EXPECT_NE(mail.html.find("token=t&amp;u=1"), std::string::npos);
  EXPECT_NE(mail.text.find("token=t&u=1"), std::string::npos);
  EXPECT_NE(mail.text.find("30 phút"), std::string::npos);
  EXPECT_TRUE(mail.images.empty());
}

TEST(TicketMail, HasQrAndFormattedOrder) {  // FR40
  const auto mail = ticketMail(sampleOrder(), "tv@x.vn", "Thành viên",
                               "http://x/#/ve-cua-toi");
  ASSERT_EQ(mail.images.size(), 1u);
  EXPECT_EQ(mail.images[0].contentId, "qr");
  EXPECT_EQ(mail.images[0].data.substr(1, 3), "PNG");
  EXPECT_NE(mail.subject.find("A1B2C3D4E5F6"), std::string::npos);
  EXPECT_NE(mail.html.find("cid:qr"), std::string::npos);
  EXPECT_NE(mail.html.find("1.240.000 ₫"), std::string::npos);
  EXPECT_NE(mail.html.find("40.000 ₫"), std::string::npos);
  EXPECT_NE(mail.html.find("05/12/2026"), std::string::npos);
  EXPECT_NE(mail.html.find("&lt;VIP&gt;"), std::string::npos);
  EXPECT_EQ(mail.html.find("<VIP>"), std::string::npos);
}

TEST(MyOrders, ListJson) {  // FR42
  MyOrders orders;
  orders.items.push_back(sampleOrder());
  const Json::Value json = orders.toJson();
  EXPECT_EQ(json["total"].asInt(), 1);
  EXPECT_EQ(json["items"][0]["code"].asString(), "A1B2C3D4E5F6");
  EXPECT_EQ(json["items"][0]["status"].asString(), "PAID");
  EXPECT_EQ(json["items"][0]["createdAt"].asString(), "2026-11-28T09:00:00+07:00");
  EXPECT_EQ(json["items"][0]["expiresAt"].asString(), "2026-11-28T09:15:00+07:00");
}

TEST(RevenueQuery, ValidatesRange) {  // FR46
  std::string error;
  auto ok = RevenueQuery::fromParams({{"from", "2026-11-01"}, {"to", "2026-11-30"}},
                                     &error);
  ASSERT_TRUE(ok);
  EXPECT_EQ(ok->from, "2026-11-01");
  EXPECT_TRUE(RevenueQuery::fromParams({{"from", "2026-11-01"}, {"to", "2026-11-01"}},
                                       &error));
  EXPECT_FALSE(RevenueQuery::fromParams({{"from", "2026-11-02"}, {"to", "2026-11-01"}},
                                        &error));
  EXPECT_EQ(error, "Từ ngày phải trước hoặc bằng đến ngày");
  EXPECT_FALSE(RevenueQuery::fromParams({{"from", "2026-11-01"}}, &error));
  EXPECT_FALSE(RevenueQuery::fromParams({{"from", "2026-02-30"}, {"to", "2026-03-01"}},
                                        &error));
  // 2028 nhuận: 01/01 – 31/12 là 366 ngày, thêm một ngày là quá.
  EXPECT_TRUE(RevenueQuery::fromParams({{"from", "2028-01-01"}, {"to", "2028-12-31"}},
                                       &error));
  EXPECT_FALSE(RevenueQuery::fromParams({{"from", "2027-12-31"}, {"to", "2028-12-31"}},
                                        &error));
  EXPECT_EQ(error, "Mỗi lần xem tối đa 366 ngày");
}

TEST(RevenueReport, TotalsFromTicketTypes) {
  RevenueReport report;
  report.from = "2026-11-01";
  report.to = "2026-11-02";
  report.byTicketType = {{"Người lớn", 80000, 2, 1}, {"Trẻ em", 10000, 1, 1}};
  report.byDay = {{"2026-11-01", 90000, 3, 0}, {"2026-11-02", 0, 0, 2}};
  const Json::Value json = report.toJson();
  EXPECT_EQ(json["revenue"].asInt64(), 90000);
  EXPECT_EQ(json["ticketsSold"].asInt64(), 3);
  EXPECT_EQ(json["visitors"].asInt64(), 2);
  EXPECT_EQ(json["byTicketType"][1]["name"].asString(), "Trẻ em");
  EXPECT_EQ(json["byDay"][1]["date"].asString(), "2026-11-02");
  EXPECT_EQ(json["byDay"][1]["visitors"].asInt64(), 2);
}
