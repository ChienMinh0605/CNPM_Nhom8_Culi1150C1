import 'package:dcsv_frontend/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatVnd phân cách hàng nghìn bằng dấu chấm', () {
    expect(formatVnd(0), '0 ₫');
    expect(formatVnd(999), '999 ₫');
    expect(formatVnd(40000), '40.000 ₫');
    expect(formatVnd(1250000), '1.250.000 ₫');
  });

  test('formatDate trả về dd/mm/yyyy', () {
    expect(formatDate(DateTime(2026, 11, 3)), '03/11/2026');
  });

  test('formatYears đọc năm, thế kỷ và trước Công nguyên', () {
    expect(formatYears(-400000, -300000), '300.000–400.000 năm trước');
    expect(formatYears(-1400, -1000), '1400–1000 TCN');
    expect(formatYears(-700, 100), 'Thế kỷ 7 TCN – thế kỷ 1');
    expect(formatYears(-300, -101), 'Thế kỷ 3–2 TCN');
    expect(formatYears(-300, 50), '300 TCN – 50');
    expect(formatYears(1, 300), 'Thế kỷ 1–3');
    expect(formatYears(1057, 1057), 'Năm 1057');
    expect(formatYears(-208, -208), 'Năm 208 TCN');
    expect(formatYears(1401, 1500), 'Thế kỷ 15');
    expect(formatYears(1484, 1780), '1484–1780');
  });
}
