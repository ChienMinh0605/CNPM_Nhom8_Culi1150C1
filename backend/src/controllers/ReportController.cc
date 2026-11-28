#include "controllers/ReportController.h"

#include <map>

#include "controllers/AccountErrors.h"
#include "repositories/ReportRepository.h"

using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

Task<HttpResponsePtr> ReportController::revenue(HttpRequestPtr req) {
  const auto &params = req->getParameters();
  std::string error;
  auto query = dcsv::RevenueQuery::fromParams(
      std::map<std::string, std::string>(params.begin(), params.end()), &error);
  if (!query) co_return dcsv::invalidInput(error);
  const auto report = co_await dcsv::ReportRepository::revenue(std::move(*query));
  co_return HttpResponse::newHttpJsonResponse(report.toJson());
}
