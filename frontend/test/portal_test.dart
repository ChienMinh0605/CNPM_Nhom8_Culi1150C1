import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/portal/artifact_detail_page.dart';
import 'package:dcsv_frontend/features/portal/artifact_search_page.dart';
import 'package:dcsv_frontend/features/portal/exhibition_public_view.dart';
import 'package:dcsv_frontend/features/portal/exhibitions_page.dart';
import 'package:dcsv_frontend/features/portal/home_page.dart';
import 'package:dcsv_frontend/features/portal/visit_info_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

const _zones = [
  {
    'id': 1,
    'code': 'KN',
    'name': 'Khởi nguồn',
    'periodRange': 'Tiền sử – 179 TCN',
    'description': 'Thời dựng nước.',
    'sortOrder': 1,
    'hasCover': true,
    'artifactCount': 12,
  },
  {
    'id': 2,
    'code': 'BT',
    'name': 'Bắc thuộc',
    'periodRange': '179 TCN – 938',
    'description': '',
    'sortOrder': 2,
    'hasCover': false,
    'artifactCount': 3,
  },
];

Map<String, dynamic> _card(int n) => {
  'id': n,
  'code': 'DCSV-KN-${n.toString().padLeft(4, '0')}',
  'zoneId': 1,
  'zoneName': 'Khởi nguồn',
  'name': 'Hiện vật $n',
  'dating': 'Thế kỷ 3 TCN',
  'material': 'Đồng',
  'summary': '',
  'coverMediaId': n == 1 ? 9 : null,
};

Map<String, dynamic> _exhibition(int id, String title, String phase) => {
  'id': id,
  'title': title,
  'summary': '',
  'startDate': '2026-11-01',
  'endDate': '2026-12-31',
  'phase': phase,
  'hasCover': false,
  'artifactCount': 2,
};

const _detail = {
  'id': 1,
  'code': 'DCSV-KN-0001',
  'zoneId': 1,
  'zoneName': 'Khởi nguồn',
  'name': 'Trống đồng Ngọc Lũ',
  'dating': 'Thế kỷ 3 TCN',
  'material': 'Đồng',
  'summary': 'Trống đồng tiêu biểu.',
  'coverMediaId': 9,
  'dimensions': 'Cao 63 cm',
  'discoveryPlace': 'Hà Nam',
  'publicDescription': 'Bài giới thiệu.',
  'publishedAt': '2026-11-01T00:00:00Z',
  // Máy chủ không trả hai trường này; có ở đây để chắc trang không hiện ra.
  'storageLocation': 'Kho A',
  'conservationStatus': 'Tốt',
  'media': [
    {
      'id': 9,
      'type': 'IMAGE',
      'title': 'Mặt trống',
      'source': 'Bảo tàng',
      'license': 'CC BY',
      'visibility': 'PUBLIC',
      'sortOrder': 1,
      'isCover': true,
    },
    {
      'id': 11,
      'type': 'VIDEO',
      'title': 'Phim tư liệu',
      'source': 'VTV',
      'license': 'Trích dẫn',
      'visibility': 'PUBLIC',
      'sortOrder': 2,
      'isCover': false,
      'youtubeId': 'abc123',
    },
  ],
};

/// Máy chủ giả của cổng công khai; ghi lại URL đã gọi vào [sent].
ApiClient _api(List<Uri> sent) => ApiClient(
  baseUrl: '',
  session: Session(),
  httpClient: MockClient((request) async {
    sent.add(request.url);
    final query = request.url.queryParameters;
    return switch (request.url.path) {
      '/api/v1/public/home' => _json({
        'zones': _zones,
        'currentExhibitions': [_exhibition(3, 'Ánh sáng Đông Sơn', 'CURRENT')],
        'featuredArtifacts': [_card(1), _card(2)],
      }),
      '/api/v1/public/zones' => _json({'items': _zones, 'total': 2}),
      '/api/v1/public/artifacts' =>
        query['q'] == 'xyz'
            ? _json({'items': [], 'total': 0})
            : _json({
                'items': [for (var i = 1; i <= 12; i++) _card(i)],
                'total': 30,
              }),
      '/api/v1/public/artifacts/DCSV-KN-0001' => _json(_detail),
      '/api/v1/public/exhibitions' => _json({
        'items': [
          _exhibition(1, 'Triển lãm A', 'PAST'),
          _exhibition(2, 'Triển lãm B', 'CURRENT'),
          _exhibition(3, 'Triển lãm C', 'UPCOMING'),
        ],
        'total': 3,
      }),
      '/api/v1/public/visit-info' => _json({
        'address': '1 Tràng Tiền, Hà Nội',
        'ticketTypes': [
          {
            'id': 1,
            'name': 'Người lớn',
            'audience': 'Từ 16 tuổi',
            'price': 40000,
            'active': true,
          },
        ],
        'timeSlots': [
          {'id': 1, 'startTime': '08:00', 'endTime': '10:00', 'capacity': 50},
          {'id': 2, 'startTime': '10:00', 'endTime': '12:00', 'capacity': 50},
        ],
        'closedDays': [
          {'date': '2026-12-01', 'reason': 'Bảo trì'},
        ],
      }),
      _ => _json({
        'error': {'code': 'NOT_FOUND', 'message': 'Không tìm thấy'},
      }, 404),
    };
  }),
);

/// Mở [location] trong router thu nhỏ dùng [api] giả.
Future<GoRouter> _open(
  WidgetTester tester,
  String location,
  ApiClient api, {
  Size size = const Size(1280, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomePage(api: api),
      ),
      GoRoute(
        path: '/tim-kiem',
        builder: (context, state) => ArtifactSearchPage(
          key: ValueKey(state.uri.toString()),
          api: api,
          q: state.uri.queryParameters['q'] ?? '',
          zoneId: int.tryParse(state.uri.queryParameters['khu'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/hien-vat/:code',
        builder: (context, state) => ArtifactDetailPage(
          key: ValueKey(state.uri.toString()),
          api: api,
          code: state.pathParameters['code']!,
          tour: state.uri.queryParameters['lo-trinh']?.split(',') ?? const [],
        ),
      ),
      GoRoute(
        path: '/trien-lam',
        builder: (context, state) => ExhibitionsPage(api: api),
      ),
      GoRoute(
        path: '/tham-quan',
        builder: (context, state) => VisitInfoPage(api: api),
      ),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('trang chủ hiện triển lãm, khu và hiện vật nổi bật', (
    tester,
  ) async {
    final router = await _open(tester, '/', _api([]));
    expect(find.text('Ánh sáng Đông Sơn'), findsOneWidget);
    expect(find.text('Khởi nguồn'), findsOneWidget);
    expect(find.text('Tiền sử – 179 TCN'), findsOneWidget);
    expect(find.text('12 hiện vật'), findsOneWidget);
    expect(find.text('Bắc thuộc'), findsOneWidget);
    expect(find.text('Hiện vật 2'), findsOneWidget);
    expect(find.textContaining('kết nối backend'), findsNothing);

    await tester.tap(find.text('Hiện vật 2'));
    await tester.pumpAndSettle();
    expect(_location(router), '/hien-vat/DCSV-KN-0002');
  });

  testWidgets('tìm kiếm gửi đúng q, zoneId, page và cập nhật đường dẫn', (
    tester,
  ) async {
    final sent = <Uri>[];
    final router = await _open(tester, '/tim-kiem?q=trống&khu=1', _api(sent));
    Map<String, String> lastSearch() => sent
        .lastWhere((uri) => uri.path == '/api/v1/public/artifacts')
        .queryParameters;

    expect(lastSearch(), {
      'q': 'trống',
      'zoneId': '1',
      'page': '1',
      'pageSize': '12',
    });
    expect(find.text('Tìm thấy 30 hiện vật'), findsOneWidget);
    expect(find.text('Trang 1/3'), findsOneWidget);

    await tester.tap(find.byTooltip('Trang sau'));
    await tester.pumpAndSettle();
    expect(lastSearch()['page'], '2');
    expect(find.text('Trang 2/3'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'gốm');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(Uri.parse(_location(router)).queryParameters, {
      'q': 'gốm',
      'khu': '1',
    });
    expect(lastSearch(), {
      'q': 'gốm',
      'zoneId': '1',
      'page': '1',
      'pageSize': '12',
    });

    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mọi khu').last);
    await tester.pumpAndSettle();
    expect(_location(router), '/tim-kiem?q=g%E1%BB%91m');
    expect(lastSearch().containsKey('zoneId'), isFalse);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Không tìm thấy hiện vật nào phù hợp'),
      findsOneWidget,
    );
  });

  testWidgets('chi tiết hiện vật: chỉ trường công khai, có video, phóng to', (
    tester,
  ) async {
    await _open(tester, '/hien-vat/DCSV-KN-0001', _api([]));
    expect(find.text('Trống đồng Ngọc Lũ'), findsOneWidget);
    expect(find.text('Hà Nam'), findsOneWidget);
    expect(find.textContaining('Vị trí lưu giữ'), findsNothing);
    expect(find.textContaining('Tình trạng bảo quản'), findsNothing);
    expect(find.text('Kho A'), findsNothing);
    expect(find.text('Tốt'), findsNothing);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Phim tư liệu'), findsOneWidget);
    expect(find.text('Nguồn: VTV · Giấy phép: Trích dẫn'), findsOneWidget);

    await tester.tap(find.byTooltip('Phóng to'));
    await tester.pumpAndSettle();
    expect(find.text('1/1'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Nguồn: Bảo tàng · Giấy phép: CC BY'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('lộ trình: đi tới, lùi, kết thúc; hiện vật ngoài lộ trình không '
      'có thanh', (tester) async {
    const tour = '?lo-trinh=DCSV-KN-0009,DCSV-KN-0001';
    final router = await _open(tester, '/hien-vat/DCSV-KN-0001$tour', _api([]));
    expect(find.text('Lộ trình của bạn: điểm 2/2'), findsNWidgets(2));
    await tester.tap(find.text('Trước').first);
    await tester.pumpAndSettle();
    expect(_location(router), '/hien-vat/DCSV-KN-0009$tour');
    router.go('/hien-vat/DCSV-KN-0001$tour');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kết thúc').first);
    await tester.pumpAndSettle();
    expect(_location(router), '/hien-vat/DCSV-KN-0001');
    expect(find.textContaining('Lộ trình của bạn'), findsNothing);
  });

  testWidgets('hiện vật không có hoặc chưa xuất bản', (tester) async {
    await _open(tester, '/hien-vat/DCSV-KN-9999', _api([]));
    expect(
      find.text('Không tìm thấy hiện vật hoặc hiện vật chưa được công bố'),
      findsOneWidget,
    );
    expect(find.text('Về trang chủ'), findsOneWidget);
  });

  testWidgets('trang triển lãm chia đúng ba nhóm', (tester) async {
    final sent = <Uri>[];
    await _open(tester, '/trien-lam', _api(sent));
    expect(sent.single.query, isEmpty);
    final order = [
      'Đang diễn ra',
      'Triển lãm B',
      'Sắp diễn ra',
      'Triển lãm C',
      'Đã kết thúc',
      'Triển lãm A',
    ].map((text) => _top(tester, text)).toList();
    expect(order, [...order]..sort());
  });

  testWidgets('thông tin tham quan', (tester) async {
    await _open(tester, '/tham-quan', _api([]));
    expect(find.text('40.000 ₫'), findsOneWidget);
    expect(find.text('08:00 – 12:00 hằng ngày'), findsOneWidget);
    expect(find.text('10:00 – 12:00'), findsOneWidget);
    expect(
      find.text('01/12/2026 – Bảo trì', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Hướng dẫn vào cổng'), findsOneWidget);
    expect(find.text('Địa chỉ'), findsNothing);
  });

  testWidgets('màn 360px đến 1920px không tràn, menu gom vào ngăn kéo', (
    tester,
  ) async {
    for (final location in [
      '/',
      '/tim-kiem',
      '/hien-vat/DCSV-KN-0001',
      '/trien-lam',
      '/tham-quan',
    ]) {
      await _open(tester, location, _api([]), size: const Size(360, 3000));
      expect(tester.takeException(), isNull, reason: location);
    }
    for (final width in [768.0, 1199.0, 1280.0, 1920.0]) {
      await _open(tester, '/', _api([]), size: Size(width, 3000));
      expect(tester.takeException(), isNull, reason: '$width');
    }
    await _open(tester, '/', _api([]), size: const Size(360, 3000));
    expect(find.text('Tham quan'), findsNothing);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Tham quan'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
  });

  testWidgets('ExhibitionPublicView hiện hiện vật và lời dẫn theo thứ tự', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final images = <Object?>[];
    final opened = <Object?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExhibitionPublicView(
              exhibition: {
                ..._exhibition(5, 'Sắc màu gốm Việt', 'UPCOMING'),
                'summary': 'Gốm qua các thời kỳ.',
                'description': '## Lời ngỏ\n\nChào mừng.',
                'items': [
                  {
                    'artifactId': 7,
                    'caption': 'Lời dẫn thứ nhất',
                    'code': 'DCSV-KN-0007',
                    'name': 'Bình gốm',
                    'zoneName': 'Khởi nguồn',
                    'dating': 'Thế kỷ 14',
                    'coverMediaId': null,
                  },
                  {
                    'artifactId': 8,
                    'caption': 'Lời dẫn thứ hai',
                    'code': 'DCSV-KN-0008',
                    'name': 'Đĩa men lam',
                    'zoneName': 'Bắc thuộc',
                    'dating': 'Thế kỷ 15',
                    'coverMediaId': 21,
                  },
                ],
              },
              imageBuilder: (media, width, height) {
                images.add(media['id']);
                return SizedBox(width: width, height: height);
              },
              coverBuilder: (width, height) => SizedBox(height: height),
              onOpenArtifact: (item) => opened.add(item['code']),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Sắc màu gốm Việt'), findsOneWidget);
    expect(find.text('Sắp diễn ra'), findsOneWidget);
    expect(find.text('01/11/2026 – 31/12/2026'), findsOneWidget);
    expect(find.text('Lời ngỏ'), findsOneWidget);
    expect(
      _top(tester, 'Lời dẫn thứ nhất'),
      lessThan(_top(tester, 'Lời dẫn thứ hai')),
    );
    expect(_top(tester, 'Bình gốm'), lessThan(_top(tester, 'Đĩa men lam')));
    // Không có ảnh bìa riêng: dùng ảnh của hiện vật đầu tiên có ảnh, rồi ảnh
    // từng hiện vật.
    expect(images, [21, 21]);

    await tester.tap(find.text('Đĩa men lam'));
    expect(opened, ['DCSV-KN-0008']);
  });
}
