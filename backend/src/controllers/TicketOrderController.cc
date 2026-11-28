#include "controllers/TicketOrderController.h"

#include "filters/AuthFilters.h"
#include "repositories/TicketTypeRepository.h"
#include "services/TicketOrderService.h"
#include "utils/ApiResponse.h"
#include "utils/DateTime.h"

using dcsv::makeError;
using dcsv::OrderError;
using dcsv::TicketOrderService;
using drogon::HttpRequestPtr;
using drogon::HttpResponse;
using drogon::HttpResponsePtr;
using drogon::Task;

namespace {

HttpResponsePtr badDate() {
  return makeError(drogon::k400BadRequest, "INVALID_INPUT",
                   "Ngày phải có dạng YYYY-MM-DD");
}

// Hết chỗ là xung đột (409), không có đơn là 404; còn lại là dữ liệu vào
// sai (400).
HttpResponsePtr orderError(const OrderError &e) {
  const auto status = e.code == "SOLD_OUT"    ? drogon::k409Conflict
                      : e.code == "NOT_FOUND" ? drogon::k404NotFound
                                              : drogon::k400BadRequest;
  return makeError(status, e.code, e.what());
}

// Chỉ lấy tham số vnp_* để kiểm chữ ký.
dcsv::VnpayParams vnpayParams(const HttpRequestPtr &req) {
  dcsv::VnpayParams params;
  for (const auto &[name, value] : req->getParameters()) {
    if (name.rfind("vnp_", 0) == 0) params[name] = value;
  }
  return params;
}

}  // namespace

Task<HttpResponsePtr> TicketOrderController::ticketTypes(HttpRequestPtr) {
  co_return dcsv::listResponse(
      co_await dcsv::TicketTypeRepository::findActive());
}

Task<HttpResponsePtr> TicketOrderController::availability(HttpRequestPtr req) {
  const std::string date = req->getParameter("date");
  if (!dcsv::isValidDate(date)) co_return badDate();
  dcsv::DayAvailability result;
  try {
    result = co_await TicketOrderService::availability(date);
  } catch (const OrderError &e) {
    co_return orderError(e);
  }
  co_return dcsv::modelResponse(result);
}

Task<HttpResponsePtr> TicketOrderController::mine(HttpRequestPtr req) {
  const auto orders =
      co_await TicketOrderService::myOrders(dcsv::currentAccount(req).id);
  co_return HttpResponse::newHttpJsonResponse(orders.toJson());
}

Task<HttpResponsePtr> TicketOrderController::create(HttpRequestPtr req) {
  const auto body = req->getJsonObject();
  std::string error;
  auto request =
      dcsv::CreateOrderRequest::fromJson(body ? *body : Json::Value(), &error);
  if (!request) {
    co_return makeError(drogon::k400BadRequest, "INVALID_INPUT", error);
  }
  request->memberId = dcsv::currentAccount(req).id;
  dcsv::CreatedOrder order;
  try {
    order = co_await TicketOrderService::createOrder(std::move(*request),
                                                     req->peerAddr().toIp());
  } catch (const OrderError &e) {
    co_return orderError(e);
  }
  co_return dcsv::modelResponse(order, drogon::k201Created);
}

Task<HttpResponsePtr> TicketOrderController::paymentReturn(HttpRequestPtr req) {
  dcsv::PaymentResult result;
  try {
    result = co_await TicketOrderService::paymentResult(vnpayParams(req));
  } catch (const OrderError &e) {
    co_return orderError(e);
  }
  co_return dcsv::modelResponse(result);
}

Task<HttpResponsePtr> TicketOrderController::paymentIpn(HttpRequestPtr req) {
  const dcsv::IpnReply reply =
      co_await TicketOrderService::confirmPayment(vnpayParams(req));
  co_return dcsv::modelResponse(reply);
}
