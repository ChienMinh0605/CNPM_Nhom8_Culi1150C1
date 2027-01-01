import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/features/admin/artifacts_page.dart';
import 'package:dcsv_frontend/features/portal/scan_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Mở [page] trong router có sẵn trang hiện vật để kiểm tra chuyển trang.
Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => page),
          GoRoute(
            path: '/hien-vat/:code',
            builder: (_, state) => Text('mở ${state.pathParameters['code']}'),
          ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('lấy mã hiện vật từ đường dẫn trên nhãn, bỏ qua mã lạ', () {
    expect(
      artifactCodeIn('https://example.test/#/hien-vat/DCSV-KN-0002'),
      'DCSV-KN-0002',
    );
    expect(artifactCodeIn(' dcsv-ht-0012 '), 'DCSV-HT-0012');
    expect(artifactCodeIn('A1B2C3D4E5F6'), isNull);
    expect(artifactCodeIn('https://example.test/'), isNull);
  });

  test('in nhãn mọi khu thì không gửi zoneId, máy chủ chỉ nhận số dương', () {
    expect(qrLabelsUri(null).path, '/api/v1/public/qr-labels');
    expect(qrLabelsUri(null).hasQuery, isFalse);
    expect(qrLabelsUri(3).query, 'zoneId=3');
  });

  test('trang quét mã không cần đăng nhập', () {
    expect(guard(Uri.parse('/quet-ma'), null), isNull);
  });

  testWidgets('nhập tay mã hiện vật thì mở bài, mã lạ thì báo lỗi', (
    tester,
  ) async {
    await _pump(tester, const ScanPage(useCamera: false));
    await tester.enterText(find.byType(TextField), 'ABC');
    await tester.tap(find.byTooltip('Mở hiện vật'));
    await tester.pumpAndSettle();
    expect(
      find.text('Đây không phải mã hiện vật của bảo tàng'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'dcsv-kn-0002');
    await tester.tap(find.byTooltip('Mở hiện vật'));
    await tester.pumpAndSettle();
    expect(find.text('mở DCSV-KN-0002'), findsOneWidget);
  });
}
