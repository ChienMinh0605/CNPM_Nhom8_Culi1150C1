#pragma once

#include <cstddef>
#include <set>
#include <string_view>

namespace dcsv {

// Giới hạn phần công chúng (FR17), tính theo ký tự Unicode.
inline constexpr std::size_t MAX_SUMMARY_CHARS = 200;
inline constexpr std::size_t MAX_PUBLIC_DESCRIPTION_CHARS = 20000;

// Số ký tự Unicode (code point) của chuỗi UTF-8, không phải số byte.
std::size_t countCodePoints(std::string_view text);

// Mọi id ảnh chèn trong Markdown dạng ![chú thích](media:ID) (FR17): tìm mọi
// "media:" theo sau là chữ số. Số quá dài (hơn 18 chữ số) ghi thành 0 để
// không khớp ảnh nào.
std::set<long> embeddedMediaIds(std::string_view markdown);

}  // namespace dcsv
