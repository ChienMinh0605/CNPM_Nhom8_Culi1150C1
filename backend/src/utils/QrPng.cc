#include "utils/QrPng.h"

#include <qrencode.h>
#include <zlib.h>

#include <memory>
#include <stdexcept>
#include <vector>

namespace dcsv {

namespace {

void appendBigEndian(std::string &out, unsigned int value) {
  for (int shift = 24; shift >= 0; shift -= 8) {
    out.push_back(static_cast<char>((value >> shift) & 0xFF));
  }
}

// Một khối PNG: độ dài, loại, dữ liệu, CRC của loại + dữ liệu.
void appendChunk(std::string &png, const char *type, const std::string &data) {
  appendBigEndian(png, static_cast<unsigned int>(data.size()));
  const std::string body = std::string(type, 4) + data;
  png += body;
  appendBigEndian(png, static_cast<unsigned int>(
                           crc32(0, reinterpret_cast<const Bytef *>(body.data()),
                                 static_cast<uInt>(body.size()))));
}

}  // namespace

std::string qrPng(const std::string &text, int scale, int border) {
  std::unique_ptr<QRcode, decltype(&QRcode_free)> qr(
      QRcode_encodeString8bit(text.c_str(), 0, QR_ECLEVEL_M), &QRcode_free);
  if (!qr) throw std::runtime_error("Không tạo được mã QR");
  const int modules = qr->width + 2 * border;
  const int size = modules * scale;

  // Mỗi dòng ảnh: 1 byte bộ lọc (0) rồi size điểm ảnh, 0 là đen, 255 là trắng.
  std::string raw;
  raw.reserve(static_cast<std::size_t>(size) * (size + 1));
  for (int y = 0; y < size; ++y) {
    raw.push_back(0);
    const int row = y / scale - border;
    for (int x = 0; x < size; ++x) {
      const int col = x / scale - border;
      const bool dark = row >= 0 && col >= 0 && row < qr->width &&
                        col < qr->width &&
                        (qr->data[row * qr->width + col] & 1);
      raw.push_back(dark ? 0 : static_cast<char>(255));
    }
  }
  uLongf compressedSize = compressBound(static_cast<uLong>(raw.size()));
  std::string compressed(compressedSize, '\0');
  if (compress2(reinterpret_cast<Bytef *>(compressed.data()), &compressedSize,
                reinterpret_cast<const Bytef *>(raw.data()),
                static_cast<uLong>(raw.size()), Z_BEST_COMPRESSION) != Z_OK) {
    throw std::runtime_error("Không nén được ảnh mã QR");
  }
  compressed.resize(compressedSize);

  std::string header;
  appendBigEndian(header, static_cast<unsigned int>(size));
  appendBigEndian(header, static_cast<unsigned int>(size));
  header += std::string("\x08\x00\x00\x00\x00", 5);  // 8 bit, xám, không xen kẽ

  std::string png = "\x89PNG\r\n\x1a\n";
  appendChunk(png, "IHDR", header);
  appendChunk(png, "IDAT", compressed);
  appendChunk(png, "IEND", "");
  return png;
}

}  // namespace dcsv
