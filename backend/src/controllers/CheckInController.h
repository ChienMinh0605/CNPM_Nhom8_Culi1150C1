#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US21 – Soát vé bằng mã QR (FR43–FR45). Dành cho Nhân viên quầy vé.
class CheckInController : public drogon::HttpController<CheckInController> {
 public:
  // shortcut: chưa ghi nhân viên nào soát vé, thêm cột khi cần tra cứu.
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(CheckInController::checkIn, "/api/v1/check-in", drogon::Post,
                "dcsv::TicketStaffOnly");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> checkIn(drogon::HttpRequestPtr req);
};
