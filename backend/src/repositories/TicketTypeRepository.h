#pragma once

#include <drogon/utils/coroutine.h>

#include <optional>
#include <vector>

#include "models/TicketType.h"

namespace dcsv {

// Bảng ticket_types (FR34, FR35).
class TicketTypeRepository {
 public:
  static drogon::Task<std::vector<TicketType>> findAll();
  // Chỉ loại vé đang bán, cho trang mua vé (FR35).
  static drogon::Task<std::vector<TicketType>> findActive();
  // Bỏ qua type.id; trả loại vé vừa lưu kèm id mới.
  static drogon::Task<TicketType> insert(TicketType type);
  // nullopt nếu không có loại vé này.
  static drogon::Task<std::optional<TicketType>> update(long id,
                                                        TicketType type);
  // Trả false nếu không có loại vé này. Ném lỗi khóa ngoại nếu đã có người mua.
  static drogon::Task<bool> remove(long id);
};

}  // namespace dcsv
