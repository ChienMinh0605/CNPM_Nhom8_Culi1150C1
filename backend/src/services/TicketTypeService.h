#pragma once

#include <drogon/utils/coroutine.h>

#include <vector>

#include "models/TicketType.h"
#include "services/TicketOrderService.h"

namespace dcsv {

// US17 – Thiết lập loại vé và giá vé (FR34, FR35). Lỗi ném OrderError
// (NOT_FOUND, TICKET_TYPE_IN_USE).
class TicketTypeService {
 public:
  static drogon::Task<std::vector<TicketType>> listAll();
  // Chỉ loại vé đang bán, cho trang mua vé (FR35).
  static drogon::Task<std::vector<TicketType>> listActive();
  static drogon::Task<TicketType> create(TicketType type);
  static drogon::Task<TicketType> update(long id, TicketType type);
  // Ném TICKET_TYPE_IN_USE nếu đã có đơn vé tham chiếu.
  static drogon::Task<> remove(long id);
};

}  // namespace dcsv
