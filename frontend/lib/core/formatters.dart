/// Định dạng hiển thị theo NFR10.
library;

/// Tiền VNĐ, phân cách hàng nghìn bằng dấu chấm: 120000 -> "120.000 ₫".
String formatVnd(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${amount < 0 ? '-' : ''}$buffer ₫';
}

/// Ngày dạng dd/mm/yyyy.
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

/// Khoảng năm trên dòng thời gian, số âm là trước Công nguyên: "Năm 1057",
/// "Thế kỷ 3–2 TCN", "1484–1780", "300.000–400.000 năm trước".
String formatYears(int from, int to) {
  if (to < -10000) {
    String thousands(int year) => formatVnd(-year).replaceFirst(' ₫', '');
    return '${thousands(to)}–${thousands(from)} năm trước';
  }
  String year(int y) => y < 0 ? '${-y} TCN' : '$y';
  if (from == to) return 'Năm ${year(from)}';
  // Trọn thế kỷ: 1401–1500 là thế kỷ 15, -300 đến -101 là thế kỷ 3–2 TCN.
  final wholeCenturies =
      (from > 0 ? from % 100 == 1 : -from % 100 == 0) &&
      (to > 0 ? to % 100 == 0 : -to % 100 == 1);
  final (a, b) = wholeCenturies
      ? ((from.abs() + 99) ~/ 100, (to.abs() + 99) ~/ 100)
      : (from.abs(), to.abs());
  final prefix = wholeCenturies ? 'Thế kỷ ' : '';
  if (from < 0 && to > 0) return '$prefix$a TCN – ${prefix.toLowerCase()}$b';
  final era = to < 0 ? ' TCN' : '';
  return a == b ? '$prefix$a$era' : '$prefix$a–$b$era';
}
