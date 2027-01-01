#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <string_view>
#include <utility>

namespace dcsv {

// Mỗi ảnh tải lên tối đa 10 MB (FR13).
inline constexpr std::size_t MAX_IMAGE_BYTES = 10 * 1024 * 1024;

// "image/jpeg", "image/png" hoặc "image/webp" theo magic bytes ở đầu dữ
// liệu; nullopt nếu không phải 3 loại này. Không tin đuôi file hay
// Content-Type do trình duyệt gửi.
std::optional<std::string> detectImageType(std::string_view data);

// Lý do ảnh không nhận được (sai định dạng, rỗng, quá 10 MB); "" nếu hợp lệ.
std::string imageProblem(std::string_view data);

// Bản thuyết minh MP3, tối đa 10 MB (FR49): lý do không nhận được, "" nếu hợp lệ.
std::string audioProblem(std::string_view data);

// Đoạn (vị trí, độ dài) mà header Range của yêu cầu xin từ file dài size byte.
// nullopt nếu không có, sai hoặc xin nhiều đoạn: khi đó trả cả file. Safari chỉ
// phát âm thanh khi máy chủ trả được từng đoạn.
std::optional<std::pair<std::size_t, std::size_t>> byteRange(
    const std::string &header, std::size_t size);

// Mã video 11 ký tự từ đường dẫn YouTube (watch?v=, youtu.be/, embed/,
// shorts/; có hoặc không www., m.). nullopt nếu không phải đường dẫn video
// YouTube (FR13).
std::optional<std::string> youtubeIdFrom(const std::string &url);

}  // namespace dcsv
