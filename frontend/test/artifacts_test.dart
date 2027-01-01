import 'dart:convert';
import 'dart:typed_data';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/admin/artifact_media.dart';
import 'package:dcsv_frontend/features/admin/artifact_page.dart';
import 'package:dcsv_frontend/features/admin/artifacts_page.dart';
import 'package:dcsv_frontend/features/admin/zones_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

// Ảnh PNG 1×1 thật, để Image.memory không báo lỗi giải mã.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB'
  '0C8AAAAASUVORK5CYII=',
);

const _zones = [
  {'id': 1, 'code': 'KN', 'name': 'Khởi nguồn', 'periodRange': 'Tiền sử'},
  {'id': 2, 'code': 'GT', 'name': 'Giao thoa', 'periodRange': 'Bắc thuộc'},
];

Map<String, dynamic> _detail({
  String status = 'DRAFT',
  bool hidden = true,
  List<Map<String, dynamic>> media = const [],
}) => {
  'id': 5,
  'code': 'KN-0001',
  'zoneId': 1,
  'zoneName': 'Khởi nguồn',
  'name': 'Trống đồng',
  'dating': 'Thế kỷ 3 TCN',
  'material': 'Đồng',
  'dimensions': '',
  'discoveryPlace': '',
  if (hidden) 'conservationStatus': 'Tốt',
  if (hidden) 'storageLocation': 'Kho A',
  'expertDescription': '',
  'status': status,
  'coverMediaId': null,
  'createdAt': '2026-03-05T12:00:00Z',
  'updatedAt': '2026-03-05T12:00:00Z',
  'media': media,
};

/// Máy chủ giả: ghi lại mọi yêu cầu vào [sent], trả [reply] (mặc định là
/// danh sách khu cho /zones, ảnh cho /file, hồ sơ [_detail] cho phần còn lại).
ApiClient _api(
  List<http.Request> sent, {
  http.Response? Function(http.Request request)? reply,
  Map<String, dynamic>? detail,
  Session? session,
}) => ApiClient(
  baseUrl: '',
  session: session ?? Session(),
  httpClient: MockClient((request) async {
    sent.add(request);
    final custom = reply?.call(request);
    if (custom != null) return custom;
    final path = request.url.path;
    if (path == '/api/v1/zones') return _json({'items': _zones, 'total': 2});
    if (path.endsWith('/file')) return http.Response.bytes(_png, 200);
    return _json(detail ?? _detail());
  }),
);

Future<Session> _as(String role) async {
  final session = Session();
  await session.signIn({
    'token': 't',
    'account': {'id': 1, 'fullName': 'Người thử', 'role': role},
  });
  return session;
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1200, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pumpAndSettle();
}

/// Lời ghi của multipart có cả byte ảnh, nên đọc bằng latin1 thay vì utf8.
String _raw(http.Request request) => latin1.decode(request.bodyBytes);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('guard: trang hiện vật và khu trưng bày theo ma trận phân quyền', () {
    String? go(String path, String? role) => guard(Uri.parse(path), role);

    for (final role in ['MANAGER', 'CURATOR', 'EDITOR']) {
      expect(go('/quan-tri/hien-vat', role), isNull);
      expect(go('/quan-tri/hien-vat/12', role), isNull);
    }
    expect(go('/quan-tri/hien-vat/moi', 'CURATOR'), isNull);
    expect(go('/quan-tri/hien-vat/moi', 'EDITOR'), '/quan-tri');
    expect(go('/quan-tri/hien-vat/12', 'ADMIN'), '/quan-tri/tai-khoan');
    expect(go('/quan-tri/hien-vat/12', 'TICKET_STAFF'), '/soat-ve');
    expect(
      go('/quan-tri/hien-vat/12', null),
      '/dang-nhap?tiep=%2Fquan-tri%2Fhien-vat%2F12',
    );
    expect(go('/quan-tri/khu-trung-bay', 'CURATOR'), isNull);
    expect(go('/quan-tri/khu-trung-bay', 'MANAGER'), '/quan-tri');
    expect(go('/quan-tri/khu-trung-bay', 'EDITOR'), '/quan-tri');
    expect(go('/dang-nhap', 'CURATOR'), '/quan-tri/hien-vat');
  });

  test('kiểm tra file ảnh ở máy khách', () {
    PickedFile file(String name, int size) =>
        (name: name, bytes: Uint8List(size));
    expect(checkImageFile(file('a.jpg', 10)), isNull);
    expect(checkImageFile(file('a.JPEG', 10)), isNull);
    expect(checkImageFile(file('a.png', 10)), isNull);
    expect(checkImageFile(file('a.webp', maxImageBytes)), isNull);
    expect(checkImageFile(file('a.gif', 10)), contains('a.gif'));
    expect(checkImageFile(file('png', 10)), isNotNull);
    expect(
      checkImageFile(file('lon.jpg', maxImageBytes + 1)),
      'lon.jpg: lớn hơn 10 MB',
    );
  });

  group('danh sách hiện vật', () {
    http.Response? list(http.Request request) =>
        request.url.path == '/api/v1/artifacts'
        ? _json({
            'items': [
              {..._detail(), 'status': 'PENDING'},
            ],
            'total': 45,
          })
        : null;

    testWidgets('tìm, lọc và phân trang gửi đúng tham số', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ArtifactsPage(
          api: _api(sent, reply: list),
          session: await _as('CURATOR'),
        ),
      );
      Map<String, String> lastQuery() => sent
          .lastWhere((r) => r.url.path == '/api/v1/artifacts')
          .url
          .queryParameters;

      expect(lastQuery(), {'page': '1', 'pageSize': '20'});
      expect(find.text('KN-0001'), findsOneWidget);
      expect(find.text('Trống đồng'), findsOneWidget);
      expect(find.text('05/03/2026'), findsOneWidget);
      expect(find.text('Chờ duyệt'), findsOneWidget);
      expect(find.text('Trang 1/3'), findsOneWidget);
      expect(find.text('Thêm hiện vật'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, ' trống ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(lastQuery(), {'q': 'trống', 'page': '1', 'pageSize': '20'});

      await tester.tap(find.text('Tất cả khu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khởi nguồn').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tất cả trạng thái'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đã gỡ').last);
      await tester.pumpAndSettle();
      expect(lastQuery(), {
        'q': 'trống',
        'zoneId': '1',
        'status': 'UNPUBLISHED',
        'page': '1',
        'pageSize': '20',
      });

      await tester.tap(find.byTooltip('Trang sau'));
      await tester.pumpAndSettle();
      expect(lastQuery()['page'], '2');
      expect(find.text('Trang 2/3'), findsOneWidget);
    });

    testWidgets('màn 360 px không tràn; Quản lý không có nút thêm', (
      tester,
    ) async {
      await _pump(
        tester,
        ArtifactsPage(
          api: _api([], reply: list),
          session: await _as('MANAGER'),
        ),
        size: const Size(360, 800),
      );
      expect(find.text('Trống đồng'), findsOneWidget);
      expect(find.text('Thêm hiện vật'), findsNothing);
    });
  });

  testWidgets('tạo hồ sơ: báo lỗi cạnh trường bắt buộc, gửi đúng body', (
    tester,
  ) async {
    final sent = <http.Request>[];
    await _pump(
      tester,
      ArtifactPage(api: _api(sent), session: await _as('CURATOR')),
    );

    await tester.tap(find.text('Lưu hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn khu trưng bày'), findsOneWidget);
    expect(find.text('Không được để trống'), findsNWidgets(3));
    expect(sent.where((r) => r.method == 'POST'), isEmpty);

    await tester.tap(find.text('Khu trưng bày *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GT · Giao thoa').last);
    await tester.pumpAndSettle();
    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    await type('Tên hiện vật *', ' Trống đồng ');
    await type('Niên đại *', 'Thế kỷ 3 TCN');
    await type('Chất liệu *', 'Đồng');
    await type('Vị trí lưu giữ', 'Kho A');
    await type('Năm bắt đầu trên dòng thời gian', '-300');
    await type('Năm kết thúc (trống là cùng năm bắt đầu)', '-500');
    await tester.tap(find.text('Lưu hồ sơ'));
    await tester.pumpAndSettle();
    expect(
      find.text('Năm kết thúc không được trước năm bắt đầu'),
      findsOneWidget,
    );
    expect(sent.where((r) => r.method == 'POST'), isEmpty);
    await type('Năm kết thúc (trống là cùng năm bắt đầu)', '');
    await tester.tap(find.text('Lưu hồ sơ'));
    await tester.pumpAndSettle();

    final post = sent.singleWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/v1/artifacts');
    expect(jsonDecode(post.body), {
      'zoneId': 2,
      'name': 'Trống đồng',
      'dating': 'Thế kỷ 3 TCN',
      'yearFrom': -300,
      'yearTo': -300,
      'material': 'Đồng',
      'dimensions': '',
      'discoveryPlace': '',
      'conservationStatus': '',
      'storageLocation': 'Kho A',
      'expertDescription': '',
    });
    // Đã lưu: hiện mã máy chủ cấp và khu ảnh.
    expect(find.text('KN-0001'), findsOneWidget);
    expect(find.text('Chưa có ảnh, video hoặc thuyết minh.'), findsOneWidget);
  });

  testWidgets(
    'hồ sơ đã xuất bản: cảnh báo về Nháp; ảnh kiểm tra trước khi tải',
    (tester) async {
      final sent = <http.Request>[];
      var picked = <PickedFile>[];
      final me = await _as('CURATOR');
      await _pump(
        tester,
        ArtifactPage(
          id: 5,
          api: _api(
            sent,
            detail: _detail(
              status: 'PUBLISHED',
              media: [
                {
                  'id': 9,
                  'type': 'IMAGE',
                  'title': 'Mặt trống',
                  'source': '',
                  'license': '',
                  'visibility': 'INTERNAL',
                  'sortOrder': 1,
                  'isCover': true,
                  'contentType': 'image/png',
                },
                {
                  'id': 10,
                  'type': 'VIDEO',
                  'title': '',
                  'source': '',
                  'license': '',
                  'visibility': 'INTERNAL',
                  'sortOrder': 2,
                  'isCover': false,
                  'youtubeId': 'dQw4w9WgXcQ',
                },
              ],
            ),
            session: me,
          ),
          session: me,
          pickFiles: ({bool multiple = false}) async => picked,
          pickNarration: ({bool multiple = false}) async => [
            (name: 'KN-0001.mp3', bytes: Uint8List(4)),
          ],
        ),
      );
      // Ảnh quản trị tải kèm token.
      final file = sent.singleWhere(
        (r) => r.url.path == '/api/v1/media/9/file',
      );
      expect(file.headers['Authorization'], 'Bearer t');
      expect(find.text('Đại diện'), findsOneWidget);
      expect(find.text('Mở trên YouTube'), findsOneWidget);
      expect(find.text('Xóa hồ sơ'), findsNothing);

      await tester.tap(find.text('Lưu hồ sơ'));
      await tester.pumpAndSettle();
      expect(find.text('Lưu thay đổi?'), findsOneWidget);
      await tester.tap(find.text('Lưu và về Nháp'));
      await tester.pumpAndSettle();
      expect(sent.where((r) => r.method == 'PUT').single.url.path, '$_p/5');

      await tester.tap(find.text('Tải thuyết minh lên'));
      await tester.pumpAndSettle();
      expect(sent.any((r) => r.url.path == '$_p/5/narration'), isTrue);

      picked = [
        (name: 'mat.jpg', bytes: Uint8List(4)),
        (name: 'hoa-van.gif', bytes: Uint8List(4)),
      ];
      await tester.tap(find.text('Tải ảnh lên'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('hoa-van.gif: chỉ nhận ảnh JPG, PNG hoặc WEBP'),
        findsOneWidget,
      );
      expect(sent.where((r) => r.url.path == '$_p/5/media'), isEmpty);

      picked = [(name: 'mat.jpg', bytes: Uint8List.fromList('abc'.codeUnits))];
      await tester.tap(find.text('Tải ảnh lên'));
      await tester.pumpAndSettle();
      final upload = sent.singleWhere((r) => r.url.path == '$_p/5/media');
      expect(upload.method, 'POST');
      expect(_raw(upload), contains('name="files"; filename="mat.jpg"'));

      await tester.tap(find.byTooltip('Xuống sau').first);
      await tester.pumpAndSettle();
      final order = sent.lastWhere((r) => r.url.path == '$_p/5/media-order');
      expect(jsonDecode(order.body), {
        'ids': [10, 9],
        'coverId': 9,
      });
    },
  );

  testWidgets('Biên tập viên: không có hai trường bị ẩn và không sửa được', (
    tester,
  ) async {
    await _pump(
      tester,
      ArtifactPage(
        id: 5,
        api: _api(
          [],
          detail: _detail(
            hidden: false,
            media: [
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
            ],
          ),
        ),
        session: await _as('EDITOR'),
      ),
    );
    expect(find.text('Chất liệu *'), findsOneWidget);
    expect(find.text('Mặt trống'), findsOneWidget);
    expect(find.text('Vị trí lưu giữ'), findsNothing);
    expect(find.text('Tình trạng bảo quản'), findsNothing);
    expect(find.text('Lưu hồ sơ'), findsNothing);
    expect(find.text('Tải ảnh lên'), findsNothing);
    expect(find.byTooltip('Sửa'), findsNothing);
    expect(find.byTooltip('Xóa'), findsNothing);
  });

  testWidgets('khu còn hiện vật: hiện đúng câu báo của máy chủ', (
    tester,
  ) async {
    await _pump(
      tester,
      ZonesPage(
        api: _api(
          [],
          reply: (request) => request.method == 'DELETE'
              ? _json({
                  'error': {
                    'code': 'ZONE_HAS_ARTIFACTS',
                    'message': 'Khu còn hiện vật, không xóa được',
                  },
                }, 409)
              : _json({
                  'items': [
                    {..._zones[0], 'artifactCount': 3, 'hasCover': false},
                  ],
                  'total': 1,
                }),
        ),
      ),
    );
    expect(find.text('KN · Khởi nguồn'), findsOneWidget);
    expect(find.text('Tiền sử · 3 hiện vật'), findsOneWidget);

    await tester.tap(find.byTooltip('Thao tác'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Khu còn hiện vật, không xóa được'), findsOneWidget);
  });
}

const _p = '/api/v1/artifacts';
