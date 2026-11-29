#include "services/ReportService.h"

#include <utility>

#include "repositories/ReportRepository.h"

namespace dcsv {

drogon::Task<RevenueReport> ReportService::revenue(RevenueQuery query) {
  co_return co_await ReportRepository::revenue(std::move(query));
}

}  // namespace dcsv
