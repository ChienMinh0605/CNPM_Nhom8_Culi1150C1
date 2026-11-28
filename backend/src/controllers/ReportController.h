#pragma once

#include <drogon/HttpController.h>
#include <drogon/utils/coroutine.h>

// US22 – Báo cáo doanh thu và lượt khách (FR46): chỉ Quản lý.
class ReportController : public drogon::HttpController<ReportController> {
 public:
  METHOD_LIST_BEGIN
  ADD_METHOD_TO(ReportController::revenue, "/api/v1/reports/revenue",
                drogon::Get, "dcsv::ManagerOnly");
  METHOD_LIST_END

  drogon::Task<drogon::HttpResponsePtr> revenue(drogon::HttpRequestPtr req);
};
