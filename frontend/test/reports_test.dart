import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/features/admin/reports_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

String _ymd(DateTime date) => date.toIso8601String().substring(0, 10);

Map<String, dynamic> _report({bool empty = false}) => {
  'from': '2026-11-01',
  'to': '2026-11-02',
  'revenue': empty ? 0 : 1250000,
  'ticketsSold': empty ? 0 : 30,
  'visitors': empty ? 0 : 12,
  'byTicketType': [
    {
      'name': 'Người lớn',
      'revenue': empty ? 0 : 1000000,
      'ticketsSold': empty ? 0 : 20,
      'visitors': empty ? 0 : 8,
    },
  ],
  'byDay': [
    {
      'date': '2026-11-01',
      'revenue': empty ? 0 : 1000000,
      'ticketsSold': empty ? 0 : 20,
      'visitors': 0,
    },
    {
      'date': '2026-11-02',
      'revenue': empty ? 0 : 250000,
      'ticketsSold': empty ? 0 : 10,
      'visitors': empty ? 0 : 12,
    },
  ],
};

Future<List<Uri>> _pump(
  WidgetTester tester,
  Map<String, dynamic> body, {
  double width = 1200,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final requested = <Uri>[];
  await tester.pumpWidget(
    MaterialApp(
      home: ReportsPage(
        api: ApiClient(
          baseUrl: '',
          httpClient: MockClient((request) async {
            requested.add(request.url);
            return http.Response.bytes(
              utf8.encode(jsonEncode(body)),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return requested;
}

Future<void> _pickDay(WidgetTester tester, String field, String day) async {
  await tester.tap(find.widgetWithText(TextFormField, field));
  await tester.pumpAndSettle();
  await tester.tap(find.text(day));
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  test('chỉ Quản lý bảo tàng vào được', () {
    expect(guard(Uri.parse('/quan-tri/bao-cao'), 'MANAGER'), isNull);
    expect(guard(Uri.parse('/quan-tri/bao-cao'), 'EDITOR'), '/quan-tri');
    expect(
      guard(Uri.parse('/quan-tri/bao-cao'), null),
      '/dang-nhap?tiep=%2Fquan-tri%2Fbao-cao',
    );
  });

  testWidgets('mặc định từ đầu tháng tới hôm nay, hiện tổng định dạng tiền', (
    tester,
  ) async {
    // Màn 360px (NFR09): không tràn.
    final requested = await _pump(tester, _report(), width: 360);
    final today = DateTime.now();

    expect(requested.single.path, '/api/v1/reports/revenue');
    expect(requested.single.queryParameters, {
      'from': _ymd(DateTime(today.year, today.month, 1)),
      'to': _ymd(DateTime(today.year, today.month, today.day)),
    });
    expect(find.text('1.250.000 ₫'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('Người lớn'), findsOneWidget);
    expect(find.text('01/11/2026'), findsWidgets);
    expect(find.text('Cao nhất: 1.000.000 ₫'), findsOneWidget);
  });

  testWidgets('nút Tháng trước gửi đúng khoảng; từ > đến thì báo lỗi, '
      'không gọi máy chủ', (tester) async {
    final requested = await _pump(tester, _report());
    final today = DateTime.now();

    await tester.tap(find.text('Tháng trước'));
    await tester.pumpAndSettle();
    expect(requested.last.queryParameters, {
      'from': _ymd(DateTime(today.year, today.month - 1, 1)),
      'to': _ymd(DateTime(today.year, today.month, 0)),
    });

    await _pickDay(tester, 'Từ ngày', '28');
    final count = requested.length;
    await _pickDay(tester, 'Đến ngày', '1');
    expect(find.text('Từ ngày phải trước hoặc bằng Đến ngày'), findsOneWidget);
    expect(requested.length, count);
  });

  testWidgets('không có số liệu thì báo rõ', (tester) async {
    await _pump(tester, _report(empty: true));
    expect(
      find.text(
        'Không có số liệu bán vé hay lượt khách trong khoảng ngày này.',
      ),
      findsOneWidget,
    );
  });
}
