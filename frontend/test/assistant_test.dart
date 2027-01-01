import 'dart:async';
import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/portal/assistant_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

http.Response _reply(
  String answer, {
  List<int> sources = const [],
  List<String> followUps = const [],
  String? id,
}) => _json({
  'id': id,
  'answer': answer,
  'sources': [
    for (final n in sources)
      {
        'code': 'DCSV-KN-000$n',
        'name': 'Hiện vật $n',
        'dating': 'Thế kỷ $n',
        'coverMediaId': null,
      },
  ],
  'followUps': followUps,
});

/// Trang giả ở [location] có lớp trợ lý và một nút của trang phía sau.
Future<GoRouter> _open(
  WidgetTester tester,
  Future<http.Response> Function(Map<String, dynamic> body) reply, {
  String location = '/',
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiClient(
    baseUrl: '',
    session: Session(),
    httpClient: MockClient((request) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path != '/api/v1/public/questions') {
        rated.add((request.url.path, body['helpful'] as bool));
        return Future.value(http.Response('', rateStatus));
      }
      return reply(body);
    }),
  );
  Widget page(String path) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Column(
          children: [
            Text('trang $path'),
            TextButton(
              onPressed: () => pageTaps++,
              child: const Text('nút của trang'),
            ),
          ],
        ),
        Positioned.fill(
          child: AssistantDock(path: path, api: api),
        ),
      ],
    ),
  );
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(path: '/', builder: (_, _) => page('/')),
      GoRoute(
        path: '/hien-vat/:code',
        builder: (_, state) => page(state.uri.path),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(key: UniqueKey(), routerConfig: router),
  );
  await tester.pumpAndSettle();
  return router;
}

var pageTaps = 0;
final rated = <(String, bool)>[];
var rateStatus = 204;

void main() {
  setUp(() {
    assistantTurns.clear();
    assistantOpen.value = false;
    assistantQuestion.value = null;
    assistantLarge.value = false;
    pageTaps = 0;
    rated.clear();
    rateStatus = 204;
  });

  testWidgets('câu hỏi từ ô khác trên trang mở khung và gửi đúng một lần', (
    tester,
  ) async {
    for (final size in const [Size(1280, 900), Size(375, 812)]) {
      assistantTurns.clear();
      assistantOpen.value = false;
      final sent = <Map<String, dynamic>>[];
      await _open(tester, (body) {
        sent.add(body);
        return Future.value(_reply('Ấn Hoàng đế chi bảo.'));
      }, size: size);
      assistantQuestion.value = 'Ấn vàng nào nặng nhất?';
      await tester.pumpAndSettle();
      expect(sent.single['question'], 'Ấn vàng nào nặng nhất?');
      expect(find.text('Trợ lý bảo tàng'), findsOneWidget);
      expect(find.text('Ấn Hoàng đế chi bảo.'), findsOneWidget);
      expect(assistantQuestion.value, isNull);
    }
  });

  testWidgets('hỏi, chờ, trả lời kèm thẻ và gợi ý; câu sau gửi lịch sử', (
    tester,
  ) async {
    final sent = <Map<String, dynamic>>[];
    final first = Completer<http.Response>();
    await _open(tester, (body) {
      sent.add(body);
      return sent.length == 1 ? first.future : Future.value(_reply('Hà Nam.'));
    });
    await tester.tap(find.text('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trống đồng Ngọc Lũ có gì đặc biệt?'));
    await tester.pump();
    expect(find.textContaining('Đang tìm trong bài'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Đang soạn câu trả lời…'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'chen ngang');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(sent, hasLength(1));

    first.complete(
      _reply(
        'Trống có **ngôi sao** 14 cánh.',
        sources: [1, 2, 3, 4, 5],
        followUps: ['Nó ở đâu?'],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ngôi sao 14', findRichText: true), findsOne);
    expect(find.text('Hiện vật 3'), findsOneWidget);
    expect(find.text('Hiện vật 4'), findsNothing);
    await tester.ensureVisible(find.text('Xem thêm 2 hiện vật'));
    await tester.tap(find.text('Xem thêm 2 hiện vật'));
    await tester.pumpAndSettle();
    expect(find.text('Hiện vật 5'), findsOneWidget);

    await tester.ensureVisible(find.text('Nó ở đâu?'));
    await tester.tap(find.text('Nó ở đâu?'));
    await tester.pumpAndSettle();
    expect(sent.last, {
      'question': 'Nó ở đâu?',
      'history': [
        {
          'question': 'Trống đồng Ngọc Lũ có gì đặc biệt?',
          'answer': 'Trống có **ngôi sao** 14 cánh.',
          'codes': [for (var i = 1; i <= 5; i++) 'DCSV-KN-000$i'],
        },
      ],
    });
  });

  testWidgets('màn rộng: không che trang, biết hiện vật đang xem, sang trang '
      'khác khi đang chờ vẫn nhận câu trả lời', (tester) async {
    final sent = <Map<String, dynamic>>[];
    final answer = Completer<http.Response>();
    final router = await _open(tester, (body) {
      sent.add(body);
      return answer.future;
    }, location: '/hien-vat/DCSV-HT-0001');
    await tester.tap(find.text('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('nút của trang'));
    expect(pageTaps, 1);

    await tester.tap(find.text('Hiện vật này có gì đặc biệt?'));
    await tester.pump();
    expect(sent.single['artifactCode'], 'DCSV-HT-0001');

    router.go('/hien-vat/DCSV-KN-0002');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    answer.complete(_reply('Chín đỉnh đồng.', sources: [1]));
    await tester.pumpAndSettle();
    expect(find.text('trang /hien-vat/DCSV-KN-0002'), findsOneWidget);
    expect(find.text('Chín đỉnh đồng.', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Hiện vật 1'));
    await tester.pumpAndSettle();
    expect(find.text('trang /hien-vat/DCSV-KN-0001'), findsOneWidget);
    expect(find.byType(AssistantPanel), findsOneWidget);

    final before = tester.getSize(find.byType(AssistantPanel));
    await tester.tap(find.byTooltip('Phóng to'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AssistantPanel)).width,
      greaterThan(before.width),
    );
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantPanel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('câu trả lời dài hiện từ đầu', (tester) async {
    await _open(
      tester,
      (_) async =>
          _reply([for (var i = 0; i < 60; i++) '- dòng $i'].join('\n')),
    );
    await tester.tap(find.text('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kể dài');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    final panel = tester.getRect(find.byType(AssistantPanel));
    expect(panel.contains(tester.getCenter(find.text('kể dài'))), isTrue);
  });

  testWidgets('màn hẹp: lỗi thì thử lại được, mở lại còn nguyên, không tràn', (
    tester,
  ) async {
    var calls = 0;
    await _open(tester, (body) async {
      calls++;
      return calls == 1
          ? _json({
              'error': {'code': 'AI_UNAVAILABLE', 'message': 'Trợ lý đang bận'},
            }, 503)
          : _reply('Chào bạn', sources: [1]);
    }, size: const Size(360, 640));
    await tester.tap(find.byTooltip('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Xin chào  ');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý đang bận'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý đang bận'), findsNothing);
    expect(find.text('Chào bạn', findRichText: true), findsOneWidget);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    expect(find.text('Xin chào'), findsOneWidget);
    await tester.tap(find.text('Hiện vật 1'));
    await tester.pumpAndSettle();
    expect(find.text('trang /hien-vat/DCSV-KN-0001'), findsOneWidget);
    expect(find.byType(AssistantPanel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đánh giá câu trả lời; gửi lỗi thì bấm lại được', (tester) async {
    await _open(tester, (_) async => _reply('Năm 1057.', id: 'abc'));
    await tester.tap(find.text('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'năm nào?');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    rateStatus = 404;
    await tester.tap(find.byTooltip('Hữu ích'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.thumb_up), findsNothing);
    rateStatus = 204;
    await tester.tap(find.byTooltip('Chưa đúng'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.thumb_down), findsOneWidget);
    expect(rated.last, ('/api/v1/public/questions/abc/feedback', false));
  });

  testWidgets('từ 3 hiện vật trở lên thì xem lần lượt được', (tester) async {
    final router = await _open(
      tester,
      (_) async => _reply('Ba điểm', sources: [2, 1, 3]),
    );
    await tester.tap(find.text('Hỏi trợ lý'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'lộ trình');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Xem lần lượt 3 hiện vật'));
    await tester.tap(find.text('Xem lần lượt 3 hiện vật'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/hien-vat/DCSV-KN-0002?lo-trinh=DCSV-KN-0002,DCSV-KN-0001,DCSV-KN-0003',
    );
    expect(find.byType(AssistantPanel), findsNothing);
  });

  test('chữ hiện dần cắt ở cuối từ và không để lộ dấu đậm dở', () {
    const text = 'Trống có **ngôi sao** lớn';
    expect(revealedPart(text, 0), '');
    expect(revealedPart(text, 7), 'Trống');
    expect(revealedPart(text, 17), 'Trống có **ngôi**');
    expect(revealedPart(text, text.length), text);
  });

  test('gợi ý theo trang', () {
    expect(
      assistantSuggestions('/hien-vat/X').first,
      startsWith('Hiện vật này'),
    );
    expect(assistantSuggestions('/mua-ve').first, contains('vé'));
    expect(assistantSuggestions('/').first, contains('Ngọc Lũ'));
  });
}
