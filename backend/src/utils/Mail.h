#pragma once

#include <string>
#include <string_view>
#include <vector>

namespace dcsv {

// Ảnh nhúng trong thư HTML, gọi bằng <img src="cid:contentId">.
struct InlineImage {
  std::string contentId;
  std::string contentType;  // ví dụ image/png
  std::string data;
};

// Một thư cần gửi: có cả bản chữ thường và bản HTML (UTF-8).
struct MailContent {
  std::string toAddress;
  std::string toName;
  std::string subject;
  std::string text;
  std::string html;
  std::vector<InlineImage> images;
};

// Thoát &, <, >, " để chèn chữ người dùng nhập vào HTML.
std::string htmlEscape(std::string_view text);

// Base64 chia dòng 76 ký tự (RFC 2045).
std::string base64Mime(std::string_view data);

// Thư MIME đầy đủ (RFC 5322): multipart/alternative gồm bản chữ và bản HTML,
// HTML kèm ảnh nhúng (multipart/related) nếu có. boundary là chuỗi ngẫu nhiên
// do người gọi tạo; date dạng RFC 5322 (ví dụ "Sat, 28 Nov 2026 09:00:00 +0700").
std::string buildMime(const MailContent &mail, const std::string &fromAddress,
                      const std::string &fromName, const std::string &boundary,
                      const std::string &date);

}  // namespace dcsv
