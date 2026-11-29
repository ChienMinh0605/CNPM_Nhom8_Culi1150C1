import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/features/portal/my_tickets_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

Map<String, dynamic> _order(
  String code,
  String status, {
  String visitDate = '2026-11-21',
  String? checkedInAt,
  String? expiresAt,
}) => {
  'code': code,
  'status': status,
  'visitDate': visitDate,
  'startTime': '08:00',
  'endTime': '10:00',
  'totalAmount': 80000,
  'checkedInAt': checkedInAt,
  'createdAt': '2026-11-20T09:05:00+07:00',
  'expiresAt': expiresAt,
  'items': [
    {'name': 'Người lớn', 'quantity': 2, 'unitPrice': 40000},
  ],
};

Future<List<Uri>> _pump(
  WidgetTester tester,
  List<Map<String, dynamic>> orders,
) async {
  // Màn hẹp như điện thoại (NFR09).
  tester.view.physicalSize = const Size(400, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final requested = <Uri>[];
  await tester.pumpWidget(
    MaterialApp(
      home: MyTicketsPage(
        api: ApiClient(
          baseUrl: '',
          httpClient: MockClient((request) async {
            requested.add(request.url);
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({'items': orders, 'total': orders.length}),
              ),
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

void main() {
  test('chỉ Thành viên vào được, khách sang đăng nhập', () {
    expect(guard(Uri.parse('/ve-cua-toi'), 'MEMBER'), isNull);
    expect(
      guard(Uri.parse('/ve-cua-toi'), null),
      '/dang-nhap?tiep=%2Fve-cua-toi',
    );
    expect(guard(Uri.parse('/ve-cua-toi'), 'TICKET_STAFF'), '/soat-ve');
    expect(guard(Uri.parse('/ve-cua-toi'), 'MANAGER'), '/quan-tri');
  });

  testWidgets('đơn đã thanh toán có QR và mã chữ, đơn sắp tới lên đầu', (
    tester,
  ) async {
    final requested = await _pump(tester, [
      _order(
        'USED01',
        'USED',
        visitDate: '2026-11-21',
        checkedInAt: '2026-11-21T09:05:00+07:00',
      ),
      _order('PAID01', 'PAID', visitDate: '2099-01-02'),
    ]);

    expect(requested.single.path, '/api/v1/orders/mine');
    expect(find.text('Sắp tới'), findsOneWidget);
    expect(find.text('Đã thanh toán'), findsOneWidget);
    expect(find.text('Đã sử dụng'), findsOneWidget);
    // QR của vé đã dùng vẫn hiện nhưng mờ.
    expect(find.byType(QrImageView), findsNWidgets(2));
    expect(find.text('PAID01'), findsOneWidget);
    expect(find.text('02/01/2099'), findsOneWidget);
    expect(find.text('Đã vào cổng lúc 09:05 21/11/2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Mã đơn PAID01')).dy,
      lessThan(tester.getTopLeft(find.text('Mã đơn USED01')).dy),
    );
  });

  testWidgets('đơn chờ thanh toán và đã hủy không có QR', (tester) async {
    await _pump(tester, [
      _order('PEND01', 'PENDING', expiresAt: '2026-11-20T09:20:00+07:00'),
      _order('CANC01', 'CANCELLED'),
    ]);

    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Chờ thanh toán'), findsOneWidget);
    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.text('Đang giữ chỗ tới 09:20 20/11/2026'), findsOneWidget);
  });

  testWidgets('chưa có đơn thì mời mua vé', (tester) async {
    await _pump(tester, []);
    expect(find.text('Bạn chưa có vé nào'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Mua vé'), findsOneWidget);
  });
}
