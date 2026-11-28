import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/admin/content_pages.dart';
import 'package:dcsv_frontend/features/admin/exhibition_editor_page.dart';
import 'package:dcsv_frontend/features/admin/exhibitions_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB'
  '0C8AAAAASUVORK5CYII=',
);

Map<String, dynamic> _detail({String status = 'DRAFT'}) => {
  'id': 7,
  'title': 'Đất nước đứng lên',
  'summary': 'Những năm tháng hào hùng',
  'description': '## Mở đầu',
  'startDate': '2026-05-10',
  'endDate': '2026-08-30',
  'phase': 'PAST',
  'status': status,
  'hasCover': true,
  'editorId': 1,
  'editorName': 'Lan',
  'rejectReason': null,
  'submittedAt': status == 'PENDING' ? '2026-03-06T12:00:00Z' : null,
  'publishedAt': null,
  'createdAt': '2026-03-05T12:00:00Z',
  'updatedAt': '2026-03-05T12:00:00Z',
  'items': [
    {
      'artifactId': 5,
      'caption': 'Trống đồng mở đầu',
      'code': 'KN-0001',
      'name': 'Trống đồng',
      'zoneName': 'Khởi nguồn',
      'dating': 'Thế kỷ 3 TCN',
      'status': 'PUBLISHED',
      'coverMediaId': 9,
    },
    {
      'artifactId': 6,
      'caption': '',
      'code': 'KN-0002',
      'name': 'Rìu đá',
      'zoneName': 'Khởi nguồn',
      'dating': '',
      'status': 'UNPUBLISHED',
      'coverMediaId': null,
    },
  ],
};

/// Máy chủ giả: ghi lại yêu cầu vào [sent]; [reply] trả trước, rồi đến ảnh,
/// danh sách khu, danh sách hiện vật, còn lại là [detail].
ApiClient _api(
  List<http.Request> sent, {
  http.Response? Function(http.Request request)? reply,
  Map<String, dynamic>? detail,
}) => ApiClient(
  baseUrl: '',
  session: Session(),
  httpClient: MockClient((request) async {
    sent.add(request);
    final custom = reply?.call(request);
    if (custom != null) return custom;
    final path = request.url.path;
    if (path.endsWith('/file') || path.endsWith('/cover')) {
      return http.Response.bytes(_png, 200);
    }
    if (path == '/api/v1/zones') return _json({'items': [], 'total': 0});
    if (path == '/api/v1/artifacts') {
      return _json({
        'items': [
          {
            'id': 5,
            'code': 'KN-0001',
            'zoneName': 'Khởi nguồn',
            'name': 'Trống đồng',
            'dating': '',
            'status': 'PUBLISHED',
            'coverMediaId': 9,
          },
          {
            'id': 8,
            'code': 'DV-0003',
            'zoneName': 'Đại Việt',
            'name': 'Ấn vàng',
            'dating': '',
            'status': 'PUBLISHED',
            'coverMediaId': null,
          },
        ],
        'total': 2,
      });
    }
    return _json(detail ?? _detail(), request.method == 'POST' ? 201 : 200);
  }),
);

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1200, 3000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pickDay(WidgetTester tester, String label, int day) async {
  await _tap(tester, find.widgetWithText(TextFormField, label));
  await tester.tap(find.text('$day'));
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

TextField _field(WidgetTester tester, String label) => tester.widget(
  find.descendant(
    of: find.widgetWithText(TextFormField, label),
    matching: find.byType(TextField),
  ),
);

Iterable<http.Request> _writes(List<http.Request> sent) =>
    sent.where((r) => r.method != 'GET');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('guard: triển lãm cho Quản lý và Biên tập viên, soạn chỉ BTV', () {
    String? go(String path, String? role) => guard(Uri.parse(path), role);

    expect(go('/quan-tri/trien-lam', 'EDITOR'), isNull);
    expect(go('/quan-tri/trien-lam', 'MANAGER'), isNull);
    expect(go('/quan-tri/trien-lam', 'CURATOR'), '/quan-tri/hien-vat');
    expect(go('/quan-tri/trien-lam/moi', 'EDITOR'), isNull);
    expect(go('/quan-tri/trien-lam/moi', 'MANAGER'), '/quan-tri');
    expect(go('/quan-tri/trien-lam/7', 'EDITOR'), isNull);
    expect(go('/quan-tri/trien-lam/7', 'MANAGER'), '/quan-tri');
    expect(go('/quan-tri/duyet/trien-lam/7', 'MANAGER'), isNull);
    expect(go('/quan-tri/duyet/trien-lam/7', 'EDITOR'), '/quan-tri');
  });

  group('trang biên tập triển lãm', () {
    testWidgets('sắp lại hiện vật, sửa lời dẫn rồi lưu đúng body', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(tester, ExhibitionEditorPage(id: 7, api: _api(sent)));
      expect(sent.first.url.path, '/api/v1/exhibitions/7');
      expect(_field(tester, 'Ngày bắt đầu *').controller!.text, '10/05/2026');
      // Rìu đá đã bị gỡ: cảnh báo ngay trên dòng của nó.
      expect(find.textContaining('không còn Đã xuất bản'), findsOneWidget);

      await _tap(tester, find.byTooltip('Xuống dưới').first);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lời dẫn').first,
        ' Rìu đá thời tiền sử ',
      );
      await _tap(tester, find.widgetWithText(FilledButton, 'Lưu'));

      final put = _writes(sent).single;
      expect(put.method, 'PUT');
      expect(put.url.path, '/api/v1/exhibitions/7');
      expect(jsonDecode(put.body), {
        'title': 'Đất nước đứng lên',
        'summary': 'Những năm tháng hào hùng',
        'description': '## Mở đầu',
        'startDate': '2026-05-10',
        'endDate': '2026-08-30',
        'items': [
          {'artifactId': 6, 'caption': 'Rìu đá thời tiền sử'},
          {'artifactId': 5, 'caption': 'Trống đồng mở đầu'},
        ],
      });
    });

    testWidgets('tạo mới: ngày kết thúc phải sau ngày bắt đầu, rồi POST', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(tester, ExhibitionEditorPage(api: _api(sent)));
      expect(
        find.text('Lưu triển lãm lần đầu rồi mới tải ảnh bìa được.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tên triển lãm *'),
        'Triển lãm thử',
      );
      await _pickDay(tester, 'Ngày bắt đầu *', 15);
      await _pickDay(tester, 'Ngày kết thúc *', 10);
      expect(find.text('Ngày kết thúc phải sau ngày bắt đầu'), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, 'Lưu'));
      expect(sent, isEmpty);

      await _pickDay(tester, 'Ngày kết thúc *', 20);
      expect(find.text('Ngày kết thúc phải sau ngày bắt đầu'), findsNothing);

      await _tap(tester, find.text('Thêm hiện vật'));
      expect(
        sent
            .singleWhere((r) => r.url.path == '/api/v1/artifacts')
            .url
            .queryParameters,
        containsPair('status', 'PUBLISHED'),
      );
      await _tap(tester, find.text('Ấn vàng'));
      await _tap(tester, find.text('Thêm (1)'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Lưu'));

      final post = _writes(sent).single;
      expect(post.url.path, '/api/v1/exhibitions');
      final now = DateTime.now();
      String day(int d) =>
          DateTime(now.year, now.month, d).toIso8601String().substring(0, 10);
      expect(jsonDecode(post.body), {
        'title': 'Triển lãm thử',
        'summary': '',
        'description': '',
        'startDate': day(15),
        'endDate': day(20),
        'items': [
          {'artifactId': 8, 'caption': ''},
        ],
      });
    });

    testWidgets('gửi duyệt thiếu nội dung thì hiện lời máy chủ', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ExhibitionEditorPage(
          id: 7,
          api: _api(
            sent,
            reply: (request) => request.url.path.endsWith('/submit')
                ? _json({
                    'error': {
                      'code': 'INCOMPLETE',
                      'message': 'Cần có ảnh bìa trước khi gửi duyệt',
                    },
                  }, 400)
                : null,
          ),
        ),
      );
      await _tap(tester, find.text('Gửi duyệt'));
      expect(_writes(sent).map((r) => r.url.path), [
        '/api/v1/exhibitions/7',
        '/api/v1/contents/exhibition/7/submit',
      ]);
      expect(find.text('Cần có ảnh bìa trước khi gửi duyệt'), findsOneWidget);
    });

    testWidgets('Chờ duyệt thì khóa sửa; màn 360 px không tràn', (
      tester,
    ) async {
      await _pump(
        tester,
        ExhibitionEditorPage(
          id: 7,
          api: _api([], detail: _detail(status: 'PENDING')),
        ),
        size: const Size(360, 3000),
      );
      expect(find.textContaining('đang chờ Quản lý duyệt'), findsOneWidget);
      expect(_field(tester, 'Tên triển lãm *').readOnly, isTrue);
      expect(find.text('Lưu'), findsNothing);
      expect(find.text('Thêm hiện vật'), findsNothing);
      expect(find.byTooltip('Xuống dưới'), findsNothing);
    });

    testWidgets('Đã xuất bản: báo trước, lưu phải xác nhận về Nháp', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ExhibitionEditorPage(
          id: 7,
          api: _api(sent, detail: _detail(status: 'PUBLISHED')),
        ),
      );
      expect(find.textContaining('sẽ đưa về Nháp'), findsOneWidget);
      expect(find.text('Xóa'), findsNothing);
      await _tap(tester, find.widgetWithText(FilledButton, 'Lưu'));
      expect(find.text('Lưu thay đổi?'), findsOneWidget);
      await _tap(tester, find.text('Hủy'));
      expect(_writes(sent), isEmpty);
    });
  });

  group('duyệt triển lãm', () {
    testWidgets('đọc /exhibitions/{id}, Duyệt gọi đúng endpoint', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ReviewPage(
          type: 'exhibition',
          id: 7,
          api: _api(sent, detail: _detail(status: 'PENDING')),
        ),
      );
      expect(sent.first.url.path, '/api/v1/exhibitions/7');
      expect(
        sent.any((r) => r.url.path == '/api/v1/exhibitions/7/cover'),
        isTrue,
      );
      expect(find.text('Trống đồng mở đầu'), findsOneWidget);

      await _tap(tester, find.text('Duyệt'));
      expect(
        _writes(sent).single.url.path,
        '/api/v1/contents/exhibition/7/approve',
      );
    });

    testWidgets('Đã xuất bản thì Quản lý gỡ được', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ReviewPage(
          type: 'exhibition',
          id: 7,
          api: _api(sent, detail: _detail(status: 'PUBLISHED')),
        ),
      );
      expect(find.text('Duyệt'), findsNothing);
      await _tap(tester, find.widgetWithText(OutlinedButton, 'Gỡ'));
      await _tap(tester, find.text('Gỡ nội dung'));
      expect(
        _writes(sent).single.url.path,
        '/api/v1/contents/exhibition/7/unpublish',
      );
    });
  });

  testWidgets('Nội dung của tôi: mục triển lãm mở trang biên tập triển lãm', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => MyContentsPage(
            api: _api(
              [],
              reply: (request) => _json({
                'items': [
                  {
                    'type': 'exhibition',
                    'id': 7,
                    'title': 'Đất nước đứng lên',
                    'code': '',
                    'status': 'DRAFT',
                    'rejectReason': null,
                    'updatedAt': '2026-03-05T12:00:00Z',
                  },
                ],
                'total': 1,
              }),
            ),
          ),
        ),
        GoRoute(
          path: '/quan-tri/trien-lam/:id',
          builder: (context, state) =>
              Text('soạn ${state.pathParameters['id']}'),
        ),
      ],
    );
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Đất nước đứng lên'), findsOneWidget);
    expect(find.text('Triển lãm · Cập nhật 05/03/2026'), findsOneWidget);
    expect(find.text('Tạo triển lãm'), findsOneWidget);
    await _tap(tester, find.text('Đất nước đứng lên'));
    expect(find.text('soạn 7'), findsOneWidget);
  });

  testWidgets('danh sách triển lãm: BTV có nút tạo, Quản lý thì không', (
    tester,
  ) async {
    Future<Session> as(String role) async {
      final session = Session();
      await session.signIn({
        'token': 't',
        'account': {'id': 1, 'fullName': 'Người thử', 'role': role},
      });
      return session;
    }

    final list = {
      'items': [
        {
          'id': 7,
          'title': 'Đất nước đứng lên',
          'summary': '',
          'startDate': '2026-05-10',
          'endDate': '2026-08-30',
          'phase': 'PAST',
          'status': 'PUBLISHED',
          'hasCover': true,
          'artifactCount': 2,
          'editorName': 'Lan',
          'updatedAt': '2026-03-05T12:00:00Z',
        },
      ],
      'total': 1,
    };
    final sent = <http.Request>[];
    await _pump(
      tester,
      ExhibitionsPage(
        api: _api(sent, reply: (request) => _json(list)),
        session: await as('EDITOR'),
      ),
    );
    expect(sent.single.url.path, '/api/v1/exhibitions');
    expect(find.text('Tạo triển lãm'), findsOneWidget);
    expect(
      find.text('10/05/2026 – 30/08/2026 · Đã kết thúc · 2 hiện vật'),
      findsOneWidget,
    );
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Chờ duyệt'));
    expect(sent.last.url.queryParameters, {'status': 'PENDING'});

    await _pump(
      tester,
      ExhibitionsPage(
        key: const ValueKey('ql'),
        api: _api([], reply: (request) => _json(list)),
        session: await as('MANAGER'),
      ),
    );
    expect(find.text('Tạo triển lãm'), findsNothing);
    expect(find.textContaining('2 hiện vật · Lan'), findsOneWidget);
  });
}
