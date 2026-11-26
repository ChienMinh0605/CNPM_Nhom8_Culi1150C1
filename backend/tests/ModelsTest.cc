#include <gtest/gtest.h>

#include "models/CheckInResult.h"
#include "models/PaymentResult.h"
#include "models/TicketOrder.h"
#include "models/TicketType.h"
#include "models/TimeSlot.h"

using namespace dcsv;

namespace {

Json::Value parse(const std::string &text) {
  Json::Value json;
  Json::Reader().parse(text, json);
  return json;
}

}  // namespace

TEST(TicketTypeModel, ReadsValidBodyAndDefaultsToActive) {
  const auto type = TicketType::fromJson(
      parse(R"({"name":"Người lớn","audience":"Từ 16 tuổi","price":40000})"));
  ASSERT_TRUE(type);
  EXPECT_EQ(type->name, "Người lớn");
  EXPECT_EQ(type->price, 40000);
  EXPECT_TRUE(type->active);
}

TEST(TicketTypeModel, RejectsMissingNameOrNegativePrice) {
  EXPECT_FALSE(TicketType::fromJson(parse(R"({"audience":"x","price":1})")));
  EXPECT_FALSE(TicketType::fromJson(
      parse(R"({"name":"","audience":"x","price":1})")));
  EXPECT_FALSE(TicketType::fromJson(
      parse(R"({"name":"A","audience":"x","price":-1})")));
  EXPECT_FALSE(TicketType::fromJson(
      parse(R"({"name":"A","audience":"x","price":1,"active":"có"})")));
  EXPECT_FALSE(TicketType::fromJson(parse("[]")));
}

TEST(TicketTypeModel, JsonHasApiFieldNames) {
  const Json::Value json = TicketType{5, "Đoàn", "Từ 20 người", 30000, false}.toJson();
  EXPECT_EQ(json["id"].asInt64(), 5);
  EXPECT_EQ(json["audience"].asString(), "Từ 20 người");
  EXPECT_FALSE(json["active"].asBool());
  EXPECT_EQ(json.size(), 5u);
}

TEST(TimeSlotModel, StartMustBeBeforeEndAndCapacityPositive) {
  EXPECT_TRUE(TimeSlot::fromJson(
      parse(R"({"startTime":"08:00","endTime":"10:00","capacity":50})")));
  EXPECT_FALSE(TimeSlot::fromJson(
      parse(R"({"startTime":"10:00","endTime":"08:00","capacity":50})")));
  EXPECT_FALSE(TimeSlot::fromJson(
      parse(R"({"startTime":"08:00","endTime":"10:00","capacity":0})")));
  EXPECT_FALSE(TimeSlot::fromJson(
      parse(R"({"startTime":"8h","endTime":"10:00","capacity":5})")));
}

TEST(TimeSlotModel, ClosedDayNeedsValidDate) {
  const auto day = ClosedDay::fromJson(parse(R"({"date":"2026-12-24"})"));
  ASSERT_TRUE(day);
  EXPECT_EQ(day->reason, "");
  EXPECT_FALSE(ClosedDay::fromJson(parse(R"({"date":"24/12/2026"})")));
  EXPECT_FALSE(ClosedDay::fromJson(
      parse(R"({"date":"2026-12-24","reason":5})")));
}

TEST(TimeSlotModel, AvailabilityJsonListsSlotsWithRemaining) {
  DayAvailability day{"2026-12-01", false, "", {}};
  day.slots.push_back({TimeSlot{7, "08:00", "10:00", 50}, 3});
  const Json::Value json = day.toJson();
  EXPECT_EQ(json["slots"][0]["id"].asInt64(), 7);
  EXPECT_EQ(json["slots"][0]["remaining"].asInt(), 3);
  const DayAvailability closed{"2026-12-24", true, "Lễ", {}};
  EXPECT_TRUE(closed.toJson()["slots"].isArray());
}

TEST(TicketOrderModel, StatusRoundTrip) {
  for (const auto status : {OrderStatus::Pending, OrderStatus::Paid,
                            OrderStatus::Used, OrderStatus::Cancelled}) {
    EXPECT_EQ(orderStatusFrom(toString(status)), status);
  }
  EXPECT_THROW(orderStatusFrom("paid"), std::invalid_argument);
}

TEST(TicketOrderModel, JsonHasNullCheckInUntilScanned) {
  TicketOrder order;
  order.code = "ABC";
  order.status = OrderStatus::Paid;
  order.items = {{"Người lớn", 2, 40000}, {"Trẻ em", 1, 10000}};
  EXPECT_EQ(order.guestCount(), 3);
  Json::Value json = order.toJson();
  EXPECT_EQ(json["status"].asString(), "PAID");
  EXPECT_TRUE(json["checkedInAt"].isNull());
  EXPECT_EQ(json["items"][1]["name"].asString(), "Trẻ em");
  EXPECT_EQ(json["items"][1]["unitPrice"].asInt(), 10000);

  order.checkedInAt = "2026-11-21T09:05:00+07:00";
  EXPECT_EQ(order.toJson()["checkedInAt"].asString(),
            "2026-11-21T09:05:00+07:00");
}

TEST(CreateOrderRequestModel, ReadsValidRequestAndDropsUnknownFields) {
  std::string error;
  const auto request = CreateOrderRequest::fromJson(
      parse(R"({"visitDate":"2026-12-01","timeSlotId":7,"items":[
        {"ticketTypeId":1,"quantity":2,"price":0},
        {"ticketTypeId":3,"quantity":1}]})"),
      &error);
  ASSERT_TRUE(request) << error;
  EXPECT_EQ(request->timeSlotId, 7);
  EXPECT_EQ(request->ticketCount(), 3);
  EXPECT_EQ(OrderLine::listToJson(request->lines),
            "[{\"quantity\":2,\"ticketTypeId\":1},"
            "{\"quantity\":1,\"ticketTypeId\":3}]\n");
}

TEST(CreateOrderRequestModel, RejectsBadDateWithDateMessage) {
  std::string error;
  EXPECT_FALSE(CreateOrderRequest::fromJson(
      parse(R"({"visitDate":"01/12/2026","timeSlotId":7,"items":[]})"),
      &error));
  EXPECT_EQ(error, "Ngày phải có dạng YYYY-MM-DD");
}

TEST(CreateOrderRequestModel, RejectsBadTickets) {
  const std::string itemsMessage =
      "Cần chọn khung giờ và từ 1 đến 10 vé, mỗi loại vé một dòng";
  for (const char *items : {
           R"([])",                                        // không có vé
           R"([{"ticketTypeId":1,"quantity":0}])",         // số lượng 0
           R"([{"ticketTypeId":1,"quantity":11}])",        // quá 10 vé
           R"([{"ticketTypeId":1,"quantity":6},
               {"ticketTypeId":2,"quantity":5}])",        // cả đơn 11 vé
           R"([{"ticketTypeId":1,"quantity":1},
               {"ticketTypeId":1,"quantity":1}])",        // trùng loại vé
           R"([{"ticketTypeId":"1","quantity":1}])",       // id không phải số
       }) {
    std::string error;
    EXPECT_FALSE(CreateOrderRequest::fromJson(
        parse(std::string(R"({"visitDate":"2026-12-01","timeSlotId":7,"items":)") +
              items + "}"),
        &error))
        << items;
    EXPECT_EQ(error, itemsMessage) << items;
  }
  std::string error;
  EXPECT_FALSE(CreateOrderRequest::fromJson(
      parse(R"({"visitDate":"2026-12-01","items":[{"ticketTypeId":1,"quantity":1}]})"),
      &error));
  EXPECT_EQ(error, itemsMessage);
}

TEST(CheckInResultModel, OrderIsNullWhenCodeUnknown) {
  const Json::Value json =
      CheckInResult{false, "Mã vé không tồn tại", std::nullopt}.toJson();
  EXPECT_FALSE(json["valid"].asBool());
  EXPECT_TRUE(json["order"].isNull());
}

TEST(PaymentResultModel, AddsResponseCodeToOrderFields) {
  TicketOrder order;
  order.code = "ABC";
  const Json::Value json = PaymentResult{order, "24"}.toJson();
  EXPECT_EQ(json["code"].asString(), "ABC");
  EXPECT_EQ(json["responseCode"].asString(), "24");
  const Json::Value ipn = IpnReply{"00", "Confirm Success"}.toJson();
  EXPECT_EQ(ipn["RspCode"].asString(), "00");
  EXPECT_EQ(ipn["Message"].asString(), "Confirm Success");
}
