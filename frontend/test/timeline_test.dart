import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/portal/timeline_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _item(String code, String zone, String name, int year) => {
  'code': code,
  'zoneName': zone,
  'name': name,
  'dating': 'theo nguồn',
  'yearFrom': year,
  'yearTo': year,
  'summary': 'Tóm tắt $name',
  'coverMediaId': null,
};

final _items = [
  _item('DCSV-KN-0001', 'Khởi nguồn', 'Rìu đá', -500),
  _item('DCSV-KN-0002', 'Khởi nguồn', 'Trống đồng', -200),
  _item('DCSV-RB-0003', 'Rồng bay', 'Tượng A Di Đà', 1057),
  _item('DCSV-HT-0002', 'Hoàng triều', 'Ấn vàng', 1823),
];

Future<void> _open(
  WidgetTester tester, {
  String? code,
  List<Map<String, dynamic>>? items,
  Size size = const Size(1280, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiClient(
    baseUrl: '',
    session: Session(),
    httpClient: MockClient((request) async {
      expect(request.url.path, '/api/v1/public/timeline');
      return http.Response.bytes(
        utf8.encode(jsonEncode({'items': items ?? _items, 'total': 4})),
        200,
      );
    }),
  );
  await tester.pumpWidget(
    MaterialApp.router(
      // Khóa mới để mỗi lần mở là một trang mới.
      key: UniqueKey(),
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => TimelinePage(api: api, code: code),
          ),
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
  testWidgets('kéo trục, bấm mốc, chọn thời kỳ và dùng phím đều đổi hiện vật', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Rìu đá'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);

    await tester.tap(find.byTooltip('Mốc sau'));
    await tester.pumpAndSettle();
    expect(find.text('Trống đồng'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Rồng bay'));
    await tester.pumpAndSettle();
    expect(find.text('Tượng A Di Đà'), findsOneWidget);
    expect(find.text('Năm 1057'), findsOneWidget);

    await tester.drag(find.byType(Slider), const Offset(900, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ấn vàng'), findsOneWidget);
    expect(find.text('4/4'), findsOneWidget);
    final next = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(next.onPressed, isNull);

    Focus.of(
      tester.element(
        find.descendant(
          of: find.byType(Slider),
          matching: find.byType(CompositedTransformTarget),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Tượng A Di Đà'), findsOneWidget);

    await tester.tap(find.text('Đọc và nghe câu chuyện'));
    await tester.pumpAndSettle();
    expect(find.text('mở DCSV-RB-0003'), findsOneWidget);
  });

  testWidgets('mở đúng mốc theo mã, mã lạ về mốc đầu, không tràn màn hẹp', (
    tester,
  ) async {
    await _open(tester, code: 'DCSV-HT-0002', size: const Size(360, 1600));
    expect(find.text('Ấn vàng'), findsOneWidget);
    await _open(tester, code: 'khong-co', size: const Size(360, 1600));
    expect(find.text('Rìu đá'), findsOneWidget);
    await _open(tester, items: []);
    expect(find.text('Chưa có hiện vật trên dòng thời gian'), findsOneWidget);
    await _open(tester, items: [_items.first]);
    expect(find.byType(Slider), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
