import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/admin/assistant_questions_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('nhân viên lọc và mở câu hỏi của khách, màn hẹp không tràn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final filters = <String?>[];
    final api = ApiClient(
      baseUrl: '',
      session: Session(),
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/assistant/questions');
        filters.add(request.url.queryParameters['filter']);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'items': [
                {
                  'id': 'a',
                  'askedAt': '2027-01-01T03:00:00Z',
                  'question': 'Lý Thường Kiệt là ai?',
                  'answer': 'Bảo tàng **chưa có** thông tin.',
                  'unanswered': true,
                  'helpful': false,
                },
              ],
              'total': 1,
            }),
          ),
          200,
        );
      }),
    );
    await tester.pumpWidget(
      MaterialApp(home: AssistantQuestionsPage(api: api)),
    );
    await tester.pumpAndSettle();
    expect(filters, ['unanswered']);
    expect(find.textContaining('Khách báo chưa đúng'), findsNWidgets(2));

    await tester.tap(find.text('Lý Thường Kiệt là ai?'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bảo tàng chưa có thông tin.', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tất cả'));
    await tester.pumpAndSettle();
    expect(filters.last, '');
    expect(tester.takeException(), isNull);
  });
}
