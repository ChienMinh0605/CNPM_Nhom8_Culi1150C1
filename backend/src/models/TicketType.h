#pragma once

#include <json/json.h>

#include <optional>
#include <string>

namespace dcsv {

// Loại vé (FR34, FR35; Hình 10). Loại vé tắt thì không hiện ở trang mua vé.
struct TicketType {
  long id = 0;
  std::string name;
  std::string audience;  // đối tượng áp dụng
  int price = 0;         // VNĐ
  bool active = true;

  // { id, name, audience, price, active }
  Json::Value toJson() const;

  // Đọc từ body yêu cầu thêm hoặc sửa: cần name (không rỗng), audience,
  // price là số nguyên không âm; active không bắt buộc, mặc định true.
  // nullopt nếu dữ liệu sai.
  static std::optional<TicketType> fromJson(const Json::Value &body);
};

}  // namespace dcsv
