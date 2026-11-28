#pragma once

#include <string>

namespace dcsv {

// Ảnh PNG (đen trắng, 8 bit xám) của mã QR chứa text, mỗi ô vuông scale
// điểm ảnh, lề trắng border ô theo chuẩn QR. Dùng trong email vé (FR40).
// Ném std::runtime_error nếu không tạo được mã.
std::string qrPng(const std::string &text, int scale = 8, int border = 4);

}  // namespace dcsv
