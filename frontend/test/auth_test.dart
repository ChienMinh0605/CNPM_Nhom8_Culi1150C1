import 'dart:convert';

import 'package:dcsv_frontend/core/api_client.dart';
import 'package:dcsv_frontend/core/router.dart';
import 'package:dcsv_frontend/core/session.dart';
import 'package:dcsv_frontend/features/admin/accounts_page.dart';
import 'package:dcsv_frontend/features/auth/login_page.dart';
import 'package:dcsv_frontend/features/auth/register_page.dart';
import 'package:dcsv_frontend/features/auth/validators.dart';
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

/// Máy chủ giả trả [reply] cho mọi yêu cầu và ghi lại yêu cầu vào [sent].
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('guard chặn trang theo vai trò', () {
    String? go(String path, String? role) => guard(Uri.parse(path), role);

    test('trang công khai ai cũng vào', () {
      expect(go('/', null), isNull);
      expect(go('/mua-ve', null), isNull);
      expect(go('/ket-qua-thanh-toan?vnp_TxnRef=A', null), isNull);
    });

    test('chưa đăng nhập thì sang đăng nhập, kèm trang muốn mở', () {
      expect(go('/quan-tri/ve', null), '/dang-nhap?tiep=%2Fquan-tri%2Fve');
      expect(go('/soat-ve', null), '/dang-nhap?tiep=%2Fsoat-ve');
    });

    test('sai vai trò thì về trang đầu của vai trò mình', () {
      expect(go('/quan-tri/ve', 'MANAGER'), isNull);
      expect(go('/quan-tri/tai-khoan', 'MANAGER'), '/quan-tri');
      expect(go('/quan-tri/ve', 'ADMIN'), '/quan-tri/tai-khoan');
      expect(go('/quan-tri', 'ADMIN'), '/quan-tri/tai-khoan');
      expect(go('/quan-tri', 'TICKET_STAFF'), '/soat-ve');
      expect(go('/soat-ve', 'MEMBER'), '/');
      expect(go('/quan-tri', 'MEMBER'), '/');
    });

    test('đã đăng nhập thì rời trang đăng nhập, về trang muốn mở nếu được', () {
      expect(go('/dang-nhap', null), isNull);
      expect(go('/dang-nhap?tiep=%2Fmua-ve', 'MEMBER'), '/mua-ve');
      expect(go('/dang-nhap', 'EDITOR'), '/quan-tri');
      // Trang muốn mở không đúng vai trò thì về trang đầu của vai trò.
      expect(
        go('/dang-nhap?tiep=%2Fquan-tri%2Fve', 'ADMIN'),
        '/quan-tri/tai-khoan',
      );
      expect(go('/dang-ky', 'MEMBER'), '/');
    });
  });

  test('quy tắc nhập giống máy chủ', () {
    expect(validateEmail('an@gmail.com'), isNull);
    expect(validateEmail('an@gmail'), isNotNull);
    expect(validatePhone('0912345678'), isNull);
    expect(validatePhone('912345678'), isNotNull);
    expect(validatePassword('matkhau1'), isNull);
    expect(validatePassword('mậtkhẩu9'), isNull);
    expect(validatePassword('matkhau'), isNotNull);
    expect(validatePassword('12345678'), isNotNull);
    expect(validatePassword('1234567!'), isNotNull);
  });

  testWidgets('đăng nhập sai thì hiện lời máy chủ, đúng thì lưu phiên', (
    tester,
  ) async {
    final sent = <String>[];
    var reply = _json({
      'error': {'code': 'ACCOUNT_LOCKED', 'message': 'Tài khoản đã bị khóa'},
    }, 403);
    final session = Session();
    await _pumpPage(
      tester,
      LoginPage(api: _api(sent, () => reply), session: session),
    );

    await tester.enterText(find.byType(TextFormField).at(0), ' an@x.vn ');
    await tester.enterText(find.byType(TextFormField).at(1), 'matkhau1');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(sent.single, contains('"email":"an@x.vn"'));
    expect(find.text('Tài khoản đã bị khóa'), findsOneWidget);
    expect(session.role, isNull);

    reply = _json({
      'token': 'abc',
      'account': {'id': 3, 'fullName': 'An', 'role': 'MANAGER'},
    });
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(session.role, 'MANAGER');
    expect(session.token, 'abc');
  });

  testWidgets('đăng ký: nhập sai thì báo ngay, không gửi máy chủ', (
    tester,
  ) async {
    final sent = <String>[];
    await _pumpPage(tester, RegisterPage(api: _api(sent, () => _json({}))));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Nguyễn An');
    await tester.enterText(fields.at(1), 'an@gmail.com');
    await tester.enterText(fields.at(2), '1234');
    await tester.enterText(fields.at(3), 'matkhau1');
    await tester.enterText(fields.at(4), 'matkhau2');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();

    expect(find.text('Số điện thoại gồm 10 chữ số, bắt đầu bằng 0'), findsOne);
    expect(find.text('Hai mật khẩu chưa giống nhau'), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('tài khoản: hiện vai trò, không có nút tự khóa mình', (
    tester,
  ) async {
    final sent = <String>[];
    final me = Session();
    await me.signIn({
      'token': 't',
      'account': {'id': 1, 'fullName': 'Quản trị', 'role': 'ADMIN'},
    });
    await _pumpPage(
      tester,
      AccountsPage(
        session: me,
        api: _api(
          sent,
          () => _json({
            'items': [
              {
                'id': 1,
                'fullName': 'Quản trị',
                'email': 'qtv@x.vn',
                'role': 'ADMIN',
                'locked': false,
              },
              {
                'id': 2,
                'fullName': 'Bình',
                'email': 'binh@x.vn',
                'role': 'TICKET_STAFF',
                'locked': false,
              },
            ],
            'total': 2,
          }),
        ),
      ),
    );

    expect(find.text('Quản trị (bạn)'), findsOneWidget);
    expect(find.text('binh@x.vn · Nhân viên quầy vé'), findsOneWidget);
    // Chỉ dòng của Bình có nút khóa.
    expect(find.byTooltip('Khóa'), findsOneWidget);

    await tester.tap(find.byTooltip('Khóa'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Khóa'));
    await tester.pumpAndSettle();
    expect(sent, contains('POST /api/v1/accounts/2/lock '));
  });
}
