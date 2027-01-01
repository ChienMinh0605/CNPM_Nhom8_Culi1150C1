import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/admin/artifact_page.dart';
import 'package:dcsv_frontend/features/admin/content_editor_page.dart';
import 'package:dcsv_frontend/features/admin/content_pages.dart';
import 'package:dcsv_frontend/features/portal/artifact_public_view.dart';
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

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB'
  '0C8AAAAASUVORK5CYII=',
);

const _publicImage = {
  'id': 9,
  'type': 'IMAGE',
  'title': 'Mặt trống',
  'source': 'Bảo tàng',
  'license': 'CC BY',
  'visibility': 'PUBLIC',
  'isCover': true,
};

const _internalImage = {
  'id': 10,
  'type': 'IMAGE',
  'title': 'Ảnh kho',
  'source': '',
  'license': '',
  'visibility': 'INTERNAL',
  'isCover': false,
};

Map<String, dynamic> _detail({
  String status = 'DRAFT',
  Object? editorId,
  String? editorName,
  String? rejectReason,
  String summary = '',
  String description = '',
}) => {
  'id': 5,
  'code': 'KN-0001',
  'zoneId': 1,
  'zoneName': 'Khởi nguồn',
  'name': 'Trống đồng',
  'dating': 'Thế kỷ 3 TCN',
  'material': 'Đồng',
  'dimensions': 'Cao 60 cm',
  'discoveryPlace': '',
  'conservationStatus': 'Tốt',
  'storageLocation': 'Kho A',
  'expertDescription': '',
  'status': status,
  'summary': summary,
  'publicDescription': description,
  'editorId': editorId,
  'editorName': editorName,
  'rejectReason': rejectReason,
  'submittedAt': status == 'PENDING' ? '2026-03-06T12:00:00Z' : null,
  'publishedAt': null,
  'coverMediaId': 9,
  'createdAt': '2026-03-05T12:00:00Z',
  'updatedAt': '2026-03-05T12:00:00Z',
  'media': [_publicImage, _internalImage],
};

/// Máy chủ giả: ghi lại yêu cầu vào [sent]; [reply] trả trước, rồi đến ảnh
/// cho /file, danh sách khu, còn lại là [detail].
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
    if (path.endsWith('/file')) return http.Response.bytes(_png, 200);
    if (path == '/api/v1/zones') return _json({'items': [], 'total': 0});
    return _json(detail ?? _detail());
  }),
);

Future<Session> _as(String role, [int id = 1]) async {
  final session = Session();
  await session.signIn({
    'token': 't',
    'account': {'id': id, 'fullName': 'Người thử', 'role': role},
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

Iterable<TextSpan> _allSpans(InlineSpan span) sync* {
  if (span is! TextSpan) return;
  yield span;
  for (final child in span.children ?? const <InlineSpan>[]) {
    yield* _allSpans(child);
  }
}

TextSpan _span(WidgetTester tester, String text) => tester
    .widgetList<RichText>(find.byType(RichText))
    .expand((rich) => _allSpans(rich.text))
    .firstWhere((span) => span.text == text);

TextField _field(WidgetTester tester, String label) => tester.widget(
  find.descendant(
    of: find.widgetWithText(TextFormField, label),
    matching: find.byType(TextField),
  ),
);

const _bodyLabel = 'Bài giới thiệu (Markdown)';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('guard: biên tập chỉ Biên tập viên, duyệt chỉ Quản lý', () {
    String? go(String path, String? role) => guard(Uri.parse(path), role);

    expect(go('/quan-tri/hien-vat/5/bien-tap', 'EDITOR'), isNull);
    expect(go('/quan-tri/hien-vat/5/bien-tap', 'MANAGER'), '/quan-tri');
    expect(
      go('/quan-tri/hien-vat/5/bien-tap', 'CURATOR'),
      '/quan-tri/hien-vat',
    );
    expect(go('/quan-tri/noi-dung', 'EDITOR'), isNull);
    expect(go('/quan-tri/noi-dung', 'MANAGER'), '/quan-tri');
    expect(go('/quan-tri/duyet', 'MANAGER'), isNull);
    expect(go('/quan-tri/duyet', 'EDITOR'), '/quan-tri');
    expect(go('/quan-tri/duyet/hien-vat/5', 'MANAGER'), isNull);
    expect(go('/quan-tri/duyet/hien-vat/5', 'EDITOR'), '/quan-tri');
    expect(go('/quan-tri/duyet/hien-vat/5', 'ADMIN'), '/quan-tri/tai-khoan');
    expect(go('/quan-tri/duyet', null), '/dang-nhap?tiep=%2Fquan-tri%2Fduyet');
  });

  testWidgets('Markdown: tiêu đề, đậm, nghiêng, danh sách, ảnh', (
    tester,
  ) async {
    final built = <Object?>[];
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: MarkdownView(
            source:
                '# Lớn\n## Vừa\n### Nhỏ\n'
                'Đoạn có **đậm** và *nghiêng*\nnối dòng.\n\n'
                '- chấm một\n- chấm hai\n'
                '1. số một\n2. số hai\n\n'
                '![Mặt trước](media:9)\n'
                '![Lạ](media:77)\n'
                '#không phải tiêu đề',
            images: {9: _publicImage},
            imageBuilder: (media, width, height) {
              built.add(media['id']);
              return SizedBox(width: width, height: height);
            },
          ),
        ),
      ),
    );
    final theme = Theme.of(tester.element(find.text('Lớn')));
    TextStyle? style(String text) => tester.widget<Text>(find.text(text)).style;
    expect(style('Lớn')?.fontSize, theme.textTheme.headlineSmall?.fontSize);
    expect(style('Vừa')?.fontSize, theme.textTheme.titleLarge?.fontSize);
    expect(style('Nhỏ')?.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(style('Lớn')?.fontWeight, FontWeight.w600);

    expect(_span(tester, 'đậm').style?.fontWeight, FontWeight.w600);
    expect(_span(tester, 'nghiêng').style?.fontStyle, FontStyle.italic);
    // Hai dòng liền nhau là một đoạn.
    expect(_span(tester, ' nối dòng.').style?.fontWeight, isNull);

    expect(find.text('•'), findsNWidgets(2));
    expect(find.text('chấm hai', findRichText: true), findsOneWidget);
    expect(find.text('1.'), findsOneWidget);
    expect(find.text('2.'), findsOneWidget);
    expect(find.text('số hai', findRichText: true), findsOneWidget);

    // Ảnh hợp lệ hiện kèm chú thích, nguồn, giấy phép; id lạ bị bỏ qua.
    expect(built, [9]);
    expect(find.text('Mặt trước'), findsOneWidget);
    expect(find.text('Nguồn: Bảo tàng · Giấy phép: CC BY'), findsOneWidget);
    expect(find.text('Lạ'), findsNothing);
    expect(find.textContaining('media:'), findsNothing);
    expect(
      find.text('#không phải tiêu đề', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('xem trước chỉ có trường và ảnh công khai', (tester) async {
    final built = <Object?>[];
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: ArtifactPublicView(
            artifact: _detail(
              summary: 'Trống đồng thời Đông Sơn.',
              description: 'Bài\n\n![Kho](media:10)',
            ),
            audioBuilder: (media) => const Text('trình phát'),
            imageBuilder: (media, width, height) {
              built.add(media['id']);
              return SizedBox(width: width, height: height);
            },
          ),
        ),
      ),
    );
    expect(find.text('Trống đồng'), findsOneWidget);
    expect(find.text('Cao 60 cm'), findsOneWidget);
    expect(find.text('Trống đồng thời Đông Sơn.'), findsOneWidget);
    expect(find.text('Kho A'), findsNothing);
    expect(find.text('Tốt'), findsNothing);
    expect(find.text('Kho'), findsNothing);
    expect(find.text('Ảnh kho'), findsNothing);
    expect(built, [9]);
  });

  testWidgets('chỉ hiện khung nghe khi thuyết minh Công khai', (tester) async {
    Future<void> show(String visibility) => _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: ArtifactPublicView(
            artifact: {
              'name': 'Trống đồng',
              'media': [
                {
                  'id': 20,
                  'type': 'AUDIO',
                  'visibility': visibility,
                  'source': 'Giọng đọc AI',
                  'license': 'Apache 2.0',
                },
              ],
            },
            audioBuilder: (media) => Text('phát ${media['id']}'),
            imageBuilder: (media, width, height) => const SizedBox(),
          ),
        ),
      ),
    );
    await show('INTERNAL');
    expect(find.text('Nghe thuyết minh'), findsNothing);
    await show('PUBLIC');
    expect(find.text('Nghe thuyết minh'), findsOneWidget);
    expect(find.text('phát 20'), findsOneWidget);
    expect(
      find.text('Nguồn: Giọng đọc AI · Giấy phép: Apache 2.0'),
      findsOneWidget,
    );
  });

  group('trang biên tập', () {
    testWidgets('thanh công cụ chèn đúng cú pháp rồi lưu', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ContentEditorPage(id: 5, api: _api(sent), session: await _as('EDITOR')),
      );
      expect(find.text('KN-0001'), findsOneWidget);
      expect(find.text('Cao 60 cm'), findsOneWidget);
      expect(find.text('Chưa có Biên tập viên phụ trách'), findsOneWidget);
      final body = _field(tester, _bodyLabel).controller!;

      Future<void> tool(String tooltip, String text, TextSelection at) async {
        body.value = TextEditingValue(text: text, selection: at);
        await tester.tap(find.byTooltip(tooltip));
        await tester.pump();
      }

      await tool(
        'Đậm',
        'Trống đồng',
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(body.text, '**Trống** đồng');
      await tool('Nghiêng', 'ab', const TextSelection.collapsed(offset: 1));
      expect(body.text, 'a**b');
      expect(body.selection, const TextSelection.collapsed(offset: 2));
      await tool(
        'Tiêu đề',
        'x\nMở đầu',
        const TextSelection.collapsed(offset: 4),
      );
      expect(body.text, 'x\n## Mở đầu');
      await tool(
        'Danh sách chấm',
        'a\nb',
        const TextSelection(baseOffset: 0, extentOffset: 3),
      );
      expect(body.text, '- a\n- b');
      await tool(
        'Danh sách số',
        'a\nb\nc',
        const TextSelection(baseOffset: 1, extentOffset: 3),
      );
      expect(body.text, '1. a\n2. b\nc');

      body.value = const TextEditingValue(
        text: 'Đầu bài',
        selection: TextSelection.collapsed(offset: 7),
      );
      await tester.tap(find.byTooltip('Chèn ảnh'));
      await tester.pumpAndSettle();
      // Chỉ ảnh Công khai được chọn.
      expect(find.text('Ảnh kho'), findsNothing);
      await tester.tap(find.text('Mặt trống'));
      await tester.pumpAndSettle();
      expect(body.text, 'Đầu bài\n![Mặt trống](media:9)\n');

      await tester.tap(find.text('Xem trước'));
      await tester.pumpAndSettle();
      expect(find.text('Đầu bài', findRichText: true), findsOneWidget);

      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      final put = sent.singleWhere((r) => r.method == 'PUT');
      expect(put.url.path, '/api/v1/artifacts/5/public-description');
      expect(jsonDecode(put.body), {
        'summary': '',
        'publicDescription': 'Đầu bài\n![Mặt trống](media:9)',
      });
    });

    testWidgets('tóm tắt quá 200 ký tự bị chặn', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ContentEditorPage(id: 5, api: _api(sent), session: await _as('EDITOR')),
      );
      final summary = find.widgetWithText(TextFormField, 'Tóm tắt');
      await tester.enterText(summary, 'a' * 250);
      await tester.pump();
      expect(_field(tester, 'Tóm tắt').controller!.text, 'a' * 200);
      expect(find.text('200/200'), findsOneWidget);

      // Chữ có dấu tổ hợp: 150 chữ hiển thị nhưng 300 code point.
      await tester.enterText(summary, 'é' * 150);
      await tester.pump();
      expect(
        find.text('Tóm tắt tối đa 200 ký tự (đang có 300)'),
        findsOneWidget,
      );
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(sent.where((r) => r.method == 'PUT'), isEmpty);
    });

    testWidgets('gửi duyệt: thiếu tóm tắt thì báo, đủ thì lưu rồi gửi', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ContentEditorPage(
          id: 5,
          api: _api(
            sent,
            detail: _detail(
              editorId: 1,
              editorName: 'Người thử',
              rejectReason: 'Thiếu nguồn ảnh',
              description: 'Bài',
            ),
          ),
          session: await _as('EDITOR'),
        ),
      );
      expect(find.text('Quản lý đã từ chối: Thiếu nguồn ảnh'), findsOneWidget);
      await tester.tap(find.text('Gửi duyệt'));
      await tester.pumpAndSettle();
      expect(find.text('Cần có tóm tắt trước khi gửi duyệt'), findsOneWidget);
      expect(sent.where((r) => r.method != 'GET'), isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tóm tắt'),
        'Tóm tắt',
      );
      await tester.tap(find.text('Gửi duyệt'));
      await tester.pumpAndSettle();
      expect(
        [
          for (final r in sent.where((r) => r.method != 'GET'))
            '${r.method} ${r.url.path}',
        ],
        [
          'PUT /api/v1/artifacts/5/public-description',
          'POST /api/v1/contents/artifact/5/submit',
        ],
      );
    });

    testWidgets('đã xuất bản: hỏi trước khi lưu về Nháp', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ContentEditorPage(
          id: 5,
          api: _api(sent, detail: _detail(status: 'PUBLISHED', editorId: 1)),
          session: await _as('EDITOR'),
        ),
      );
      expect(find.text('Gửi duyệt'), findsNothing);
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(find.textContaining('tạm ẩn khỏi cổng công khai'), findsOneWidget);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(sent.where((r) => r.method == 'PUT'), isEmpty);
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu và về Nháp'));
      await tester.pumpAndSettle();
      expect(sent.where((r) => r.method == 'PUT'), hasLength(1));
    });

    testWidgets('Chờ duyệt thì khóa sửa; màn 360 px không tràn', (
      tester,
    ) async {
      await _pump(
        tester,
        ContentEditorPage(
          id: 5,
          api: _api([], detail: _detail(status: 'PENDING', editorId: 1)),
          session: await _as('EDITOR'),
        ),
        size: const Size(360, 2400),
      );
      expect(find.textContaining('đang chờ Quản lý duyệt'), findsOneWidget);
      expect(_field(tester, 'Tóm tắt').readOnly, isTrue);
      expect(_field(tester, _bodyLabel).readOnly, isTrue);
      expect(find.text('Lưu'), findsNothing);
      expect(find.text('Gửi duyệt'), findsNothing);
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.format_bold),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('hiện vật của Biên tập viên khác chỉ xem', (tester) async {
      await _pump(
        tester,
        ContentEditorPage(
          id: 5,
          api: _api([], detail: _detail(editorId: 2, editorName: 'Lan')),
          session: await _as('EDITOR'),
        ),
      );
      expect(find.text('Phụ trách: Lan'), findsOneWidget);
      expect(
        find.textContaining('Biên tập viên Lan phụ trách'),
        findsOneWidget,
      );
      expect(_field(tester, _bodyLabel).readOnly, isTrue);
      expect(find.text('Lưu'), findsNothing);
    });
  });

  testWidgets('Nội dung của tôi: lọc theo trạng thái, hiện lý do từ chối', (
    tester,
  ) async {
    final sent = <http.Request>[];
    await _pump(
      tester,
      MyContentsPage(
        api: _api(
          sent,
          reply: (request) => _json({
            'items': [
              {
                'type': 'artifact',
                'id': 5,
                'title': 'Trống đồng',
                'code': 'KN-0001',
                'status': 'DRAFT',
                'summary': '',
                'rejectReason': 'Thiếu nguồn ảnh',
                'editorName': 'Người thử',
                'submittedAt': null,
                'updatedAt': '2026-03-05T12:00:00Z',
              },
            ],
            'total': 1,
          }),
        ),
      ),
    );
    expect(sent.last.url.toString(), '/api/v1/contents/mine');
    expect(find.text('KN-0001 · Trống đồng'), findsOneWidget);
    expect(find.text('Bị từ chối: Thiếu nguồn ảnh'), findsOneWidget);
    expect(find.text('Hiện vật · Cập nhật 05/03/2026'), findsOneWidget);
    expect(find.text('Chọn hiện vật để viết'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Chờ duyệt'));
    await tester.pumpAndSettle();
    expect(sent.last.url.queryParameters, {'status': 'PENDING'});
  });

  group('duyệt nội dung', () {
    testWidgets('Duyệt gọi đúng endpoint; bản xem trước không lộ Nội bộ', (
      tester,
    ) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ReviewPage(
          id: 5,
          api: _api(
            sent,
            detail: _detail(status: 'PENDING', editorName: 'Lan'),
          ),
        ),
      );
      expect(
        find.text('Biên tập viên: Lan · Gửi ngày 06/03/2026'),
        findsOneWidget,
      );
      expect(find.text('Kho A'), findsNothing);
      expect(sent.where((r) => r.url.path == '/api/v1/media/10/file'), isEmpty);

      await tester.tap(find.text('Duyệt'));
      await tester.pumpAndSettle();
      final post = sent.singleWhere((r) => r.method == 'POST');
      expect(post.url.path, '/api/v1/contents/artifact/5/approve');
    });

    testWidgets('Từ chối thiếu lý do không gửi', (tester) async {
      final sent = <http.Request>[];
      await _pump(
        tester,
        ReviewPage(
          id: 5,
          api: _api(sent, detail: _detail(status: 'PENDING')),
        ),
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Từ chối'));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, 'Từ chối');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Không được để trống'), findsOneWidget);
      expect(sent.where((r) => r.method == 'POST'), isEmpty);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lý do từ chối *'),
        ' Thiếu nguồn ảnh ',
      );
      await tester.tap(submit);
      await tester.pumpAndSettle();
      final post = sent.singleWhere((r) => r.method == 'POST');
      expect(post.url.path, '/api/v1/contents/artifact/5/reject');
      expect(jsonDecode(post.body), {'reason': 'Thiếu nguồn ảnh'});
    });

    testWidgets('danh sách chờ duyệt', (tester) async {
      await _pump(
        tester,
        PendingContentsPage(
          api: _api(
            [],
            reply: (request) => _json({
              'items': [
                {
                  'type': 'artifact',
                  'id': 5,
                  'title': 'Trống đồng',
                  'code': 'KN-0001',
                  'status': 'PENDING',
                  'editorName': 'Lan',
                  'submittedAt': '2026-03-06T12:00:00Z',
                  'updatedAt': '2026-03-06T12:00:00Z',
                },
              ],
              'total': 1,
            }),
          ),
        ),
      );
      expect(find.text('KN-0001 · Trống đồng'), findsOneWidget);
      expect(find.text('Hiện vật · Lan · Gửi ngày 06/03/2026'), findsOneWidget);
    });
  });

  group('hồ sơ hiện vật', () {
    testWidgets('Quản lý gỡ nội dung đã xuất bản, có hỏi lại', (tester) async {
      final sent = <http.Request>[];
      final me = await _as('MANAGER');
      await _pump(
        tester,
        ArtifactPage(
          id: 5,
          api: _api(
            sent,
            detail: _detail(
              status: 'PUBLISHED',
              editorId: 2,
              editorName: 'Lan',
            ),
          ),
          session: me,
        ),
      );
      expect(find.text('Biên tập viên phụ trách: Lan'), findsOneWidget);
      expect(find.text('Viết bài giới thiệu'), findsNothing);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Gỡ nội dung'));
      await tester.pumpAndSettle();
      expect(find.text('Gỡ nội dung KN-0001?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Gỡ nội dung'));
      await tester.pumpAndSettle();
      expect(
        sent.singleWhere((r) => r.method == 'POST').url.path,
        '/api/v1/contents/artifact/5/unpublish',
      );
    });

    testWidgets('Biên tập viên thấy nút viết bài; Chuyên viên không thấy', (
      tester,
    ) async {
      await _pump(
        tester,
        ArtifactPage(
          id: 5,
          api: _api([], detail: _detail(rejectReason: 'Thiếu nguồn')),
          session: await _as('EDITOR'),
        ),
      );
      expect(find.text('Viết bài giới thiệu'), findsOneWidget);
      expect(find.text('Quản lý đã từ chối: Thiếu nguồn'), findsOneWidget);
      expect(find.text('Gỡ nội dung'), findsNothing);

      await _pump(
        tester,
        ArtifactPage(
          key: UniqueKey(),
          id: 5,
          api: _api([], detail: _detail(rejectReason: 'Thiếu nguồn')),
          session: await _as('CURATOR'),
        ),
      );
      expect(find.text('Chưa có Biên tập viên phụ trách'), findsOneWidget);
      expect(find.text('Viết bài giới thiệu'), findsNothing);
      expect(find.text('Quản lý đã từ chối: Thiếu nguồn'), findsNothing);
    });
  });
}
