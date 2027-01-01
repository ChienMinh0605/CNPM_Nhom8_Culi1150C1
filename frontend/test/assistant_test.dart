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

Future<void> _open(
  WidgetTester tester,
  Future<http.Response> Function(Map<String, dynamic> body) reply, {
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiClient(
    baseUrl: '',
    session: Session(),
    httpClient: MockClient((request) {
      expect(request.url.path, '/api/v1/public/questions');
      return reply(jsonDecode(request.body) as Map<String, dynamic>);
    }),
  );
  await tester.pumpWidget(
    MaterialApp.router(
      key: UniqueKey(),
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => showAssistant(context, api: api),
                child: const Text('mở khung'),
              ),
            ),
          ),
          GoRoute(
            path: '/hien-vat/:code',
            builder: (_, state) => Text('bài ${state.pathParameters['code']}'),
          ),
        ],
      ),
    ),
  );
  await tester.tap(find.text('mở khung'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(assistantTurns.clear);

  testWidgets('hỏi, chờ, trả lời kèm nguồn; câu sau gửi lịch sử', (
    tester,
  ) async {
    final sent = <Map<String, dynamic>>[];
    final first = Completer<http.Response>();
    await _open(tester, (body) {
      sent.add(body);
      return sent.length == 1
          ? first.future
          : Future.value(_json({'answer': 'Ở Hà Nam.', 'sources': []}));
    });
    await tester.tap(find.text('Trống đồng Ngọc Lũ có gì đặc biệt?'));
    await tester.pump();
    expect(find.text('Đang soạn câu trả lời…'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'chen ngang');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(sent, hasLength(1));

    first.complete(
      _json({
        'answer': 'Trống có **ngôi sao** 14 cánh.',
        'sources': [
          {'code': 'DCSV-KN-0002', 'name': 'Trống đồng Ngọc Lũ'},
        ],
      }),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ngôi sao 14', findRichText: true), findsOne);

    await tester.enterText(find.byType(TextField), 'Nó tìm thấy ở đâu?');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(sent.last, {
      'question': 'Nó tìm thấy ở đâu?',
      'history': [
        {
          'question': 'Trống đồng Ngọc Lũ có gì đặc biệt?',
          'answer': 'Trống có **ngôi sao** 14 cánh.',
        },
      ],
    });

    await tester.tap(find.widgetWithText(ActionChip, 'Trống đồng Ngọc Lũ'));
    await tester.pumpAndSettle();
    expect(find.text('bài DCSV-KN-0002'), findsOneWidget);
    expect(find.byType(AssistantPanel), findsNothing);
  });

  testWidgets('lỗi thì báo và thử lại được; màn hẹp không tràn', (
    tester,
  ) async {
    var calls = 0;
    await _open(tester, (body) async {
      calls++;
      return calls == 1
          ? _json({
              'error': {'code': 'AI_UNAVAILABLE', 'message': 'Trợ lý đang bận'},
            }, 503)
          : _json({'answer': 'Chào bạn', 'sources': []});
    }, size: const Size(360, 640));
    await tester.enterText(find.byType(TextField), '  Xin chào  ');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý đang bận'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Trợ lý đang bận'), findsNothing);
    expect(find.text('Chào bạn', findRichText: true), findsOneWidget);
    expect(find.text('Xin chào'), findsOneWidget);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('mở khung'));
    await tester.pumpAndSettle();
    expect(find.text('Xin chào'), findsOneWidget);
    await tester.tap(find.byTooltip('Cuộc trò chuyện mới'));
    await tester.pumpAndSettle();
    expect(find.text('Giá vé và giờ vào cửa thế nào?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
