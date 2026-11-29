import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/auth/forgot_password_page.dart';
import 'package:dcsv_frontend/features/auth/reset_password_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

ApiClient _api(List<String> sent, http.Response Function() reply) => ApiClient(
  baseUrl: '',
  session: Session(),
  httpClient: MockClient((request) async {
    sent.add('${request.method} ${request.url.path} ${request.body}');
    return reply();
  }),
);

Future<void> _pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1200, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('quên mật khẩu: email sai dạng thì báo ngay, đúng thì gửi và '
      'báo trung tính', (tester) async {
    final sent = <String>[];
    await _pumpPage(
      tester,
      ForgotPasswordPage(api: _api(sent, () => _json({'message': 'ok'}))),
    );

    await tester.enterText(find.byType(TextFormField), 'an@gmail');
    await tester.tap(find.text('Gửi liên kết'));
    await tester.pumpAndSettle();
    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextFormField), ' an@x.vn ');
    await tester.tap(find.text('Gửi liên kết'));
    await tester.pumpAndSettle();
    expect(
      sent.single,
      'POST /api/v1/auth/forgot-password {"email":"an@x.vn"}',
    );
    expect(find.textContaining('Nếu email này có tài khoản'), findsOneWidget);
    expect(find.text('Quay lại đăng nhập'), findsOneWidget);
  });

  testWidgets('đặt lại: nhập lại không khớp thì báo, đúng thì gửi kèm token', (
    tester,
  ) async {
    final sent = <String>[];
    await _pumpPage(
      tester,
      ResetPasswordPage(
        token: 'tok123',
        api: _api(sent, () => _json({'message': 'ok'})),
      ),
    );
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), 'matkhau1');
    await tester.enterText(fields.at(1), 'matkhau2');
    await tester.tap(find.text('Đặt mật khẩu mới'));
    await tester.pumpAndSettle();
    expect(find.text('Hai mật khẩu chưa giống nhau'), findsOneWidget);
    expect(sent, isEmpty);

    await tester.enterText(fields.at(1), 'matkhau1');
    await tester.tap(find.text('Đặt mật khẩu mới'));
    await tester.pumpAndSettle();
    expect(
      sent.single,
      'POST /api/v1/auth/reset-password '
      '{"token":"tok123","password":"matkhau1"}',
    );
    expect(find.text('Đã đặt lại mật khẩu'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
  });

  testWidgets('liên kết hết hạn thì hiện lời máy chủ và mời gửi lại', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      ResetPasswordPage(
        token: 'cu',
        api: _api(
          [],
          () => _json({
            'error': {
              'code': 'INVALID_TOKEN',
              'message': 'Liên kết đã hết hạn hoặc đã được dùng',
            },
          }, 400),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'matkhau1');
    await tester.enterText(fields.at(1), 'matkhau1');
    await tester.tap(find.text('Đặt mật khẩu mới'));
    await tester.pumpAndSettle();
    expect(find.text('Liên kết đã hết hạn hoặc đã được dùng'), findsOneWidget);
    expect(find.text('Gửi lại liên kết'), findsOneWidget);
  });

  testWidgets('thiếu token thì báo liên kết không hợp lệ', (tester) async {
    await _pumpPage(tester, const ResetPasswordPage(token: null));
    expect(find.text('Liên kết không hợp lệ'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });
}
