import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import '../features/admin/accounts_page.dart';
import '../features/admin/admin_home_page.dart';
import '../features/admin/artifact_page.dart';
import '../features/admin/artifacts_page.dart';
import '../features/admin/assistant_questions_page.dart';
import '../features/admin/content_editor_page.dart';
import '../features/admin/content_pages.dart';
import '../features/admin/exhibition_editor_page.dart';
import '../features/admin/exhibitions_page.dart';
import '../features/admin/reports_page.dart';
import '../features/admin/ticket_settings_page.dart';
import '../features/admin/zones_page.dart';
import '../features/auth/forgot_password_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/reset_password_page.dart';
import '../features/checkin/check_in_page.dart';
import '../features/portal/home_page.dart';
import '../features/portal/my_tickets_page.dart';
import '../features/portal/payment_result_page.dart';
import '../features/portal/portal_routes.dart';
import '../features/portal/ticket_purchase_page.dart';
import 'session.dart';

/// Vai trò được mở từng trang (ma trận phân quyền). Trang không có ở đây thì
/// ai cũng mở được. Đoạn `:id` khớp mọi giá trị; đường dẫn khớp đúng từng chữ
/// được ưu tiên (`/moi` trước `/:id`). Đây chỉ là ẩn trang; máy chủ vẫn tự
/// kiểm tra quyền (NFR03).
const pageRoles = <String, Set<String>>{
  '/quan-tri': {'MANAGER', 'CURATOR', 'EDITOR'},
  '/quan-tri/hien-vat': {'MANAGER', 'CURATOR', 'EDITOR'},
  '/quan-tri/hien-vat/moi': {'CURATOR'},
  '/quan-tri/hien-vat/:id': {'MANAGER', 'CURATOR', 'EDITOR'},
  '/quan-tri/hien-vat/:id/bien-tap': {'EDITOR'},
  '/quan-tri/noi-dung': {'EDITOR'},
  '/quan-tri/duyet': {'MANAGER'},
  '/quan-tri/duyet/hien-vat/:id': {'MANAGER'},
  '/quan-tri/trien-lam': {'MANAGER', 'EDITOR'},
  '/quan-tri/trien-lam/moi': {'EDITOR'},
  // Quản lý xem triển lãm qua trang duyệt bên dưới, không vào trang soạn.
  '/quan-tri/trien-lam/:id': {'EDITOR'},
  '/quan-tri/duyet/trien-lam/:id': {'MANAGER'},
  '/quan-tri/cau-hoi': {'MANAGER', 'CURATOR', 'EDITOR'},
  '/quan-tri/khu-trung-bay': {'CURATOR'},
  '/quan-tri/ve': {'MANAGER'},
  '/quan-tri/tai-khoan': {'ADMIN'},
  '/quan-tri/bao-cao': {'MANAGER'},
  '/soat-ve': {'TICKET_STAFF'},
  '/ve-cua-toi': {'MEMBER'},
};

/// Trang phải chuyển tới khi người có vai trò [role] (null: chưa đăng nhập)
/// mở [uri]; null nếu được vào.
///
/// Chưa đăng nhập mà mở trang cần đăng nhập thì sang trang đăng nhập, kèm
/// `tiep` để đăng nhập xong quay lại đúng trang đó. Đăng nhập rồi mà mở trang
/// không đúng vai trò thì về trang đầu của vai trò mình (FR07).
String? guard(Uri uri, String? role) {
  if (uri.path == '/dang-nhap' || uri.path == '/dang-ky') {
    if (role == null) return null;
    final next = uri.queryParameters['tiep'];
    if (next != null &&
        next.startsWith('/') &&
        guard(Uri.parse(next), role) == null) {
      return next;
    }
    return homeFor(role);
  }
  final roles = pageRoles[uri.path] ?? _patternRoles(uri.path);
  if (roles == null || roles.contains(role)) return null;
  if (role == null) {
    return Uri(
      path: '/dang-nhap',
      queryParameters: {'tiep': uri.toString()},
    ).toString();
  }
  return homeFor(role);
}

Set<String>? _patternRoles(String path) {
  final parts = path.split('/');
  bool matches(String pattern) {
    final keys = pattern.split('/');
    if (keys.length != parts.length) return false;
    for (var i = 0; i < keys.length; i++) {
      if (keys[i] == parts[i]) continue;
      if (!keys[i].startsWith(':') || parts[i].isEmpty) return false;
    }
    return true;
  }

  return pageRoles.entries.where((e) => matches(e.key)).firstOrNull?.value;
}

/// Ba khu vực giao diện: cổng công khai, trang quản trị, màn hình soát vé.
final GoRouter appRouter = GoRouter(
  refreshListenable: defaultSession,
  redirect: (context, state) => guard(state.uri, defaultSession.role),
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    ...portalRoutes,
    GoRoute(
      path: '/mua-ve',
      builder: (context, state) => const TicketPurchasePage(),
    ),
    // VNPay chuyển về đây kèm tham số vnp_* (VNPAY_RETURN_URL trong .env).
    GoRoute(
      path: '/ket-qua-thanh-toan',
      // VNPay có thể gắn tham số trước dấu # (…/?vnp_…#/ket-qua-thanh-toan)
      // thay vì sau, nên tìm cả ở đường dẫn thật của trình duyệt.
      builder: (context, state) => PaymentResultPage(
        query: state.uri.query.isNotEmpty ? state.uri.query : Uri.base.query,
      ),
    ),
    GoRoute(
      path: '/dang-nhap',
      builder: (context, state) =>
          LoginPage(next: state.uri.queryParameters['tiep']),
    ),
    GoRoute(
      path: '/dang-ky',
      builder: (context, state) =>
          RegisterPage(next: state.uri.queryParameters['tiep']),
    ),
    // Quên và đặt lại mật khẩu mở cho cả người đang đăng nhập: liên kết trong
    // email có thể được mở ở máy đang đăng nhập tài khoản khác.
    GoRoute(
      path: '/quen-mat-khau',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/dat-lai-mat-khau',
      builder: (context, state) =>
          ResetPasswordPage(token: state.uri.queryParameters['token']),
    ),
    GoRoute(
      path: '/ve-cua-toi',
      builder: (context, state) => const MyTicketsPage(),
    ),
    GoRoute(
      path: '/quan-tri',
      builder: (context, state) => const AdminHomePage(),
    ),
    GoRoute(
      path: '/quan-tri/hien-vat',
      builder: (context, state) => const ArtifactsPage(),
    ),
    // Phải đứng trước '/quan-tri/hien-vat/:id' để "moi" không bị coi là id.
    GoRoute(
      path: '/quan-tri/hien-vat/moi',
      builder: (context, state) => const ArtifactPage(),
    ),
    GoRoute(
      path: '/quan-tri/hien-vat/:id',
      builder: (context, state) => ArtifactPage(
        // Khóa theo đường dẫn: đổi id thì dựng trang mới, không giữ dữ liệu id cũ.
        key: ValueKey(state.uri.path),
        id: int.tryParse(state.pathParameters['id']!) ?? 0,
      ),
    ),
    GoRoute(
      path: '/quan-tri/hien-vat/:id/bien-tap',
      builder: (context, state) => ContentEditorPage(
        key: ValueKey(state.uri.path),
        id: int.tryParse(state.pathParameters['id']!) ?? 0,
      ),
    ),
    GoRoute(
      path: '/quan-tri/noi-dung',
      builder: (context, state) => const MyContentsPage(),
    ),
    GoRoute(
      path: '/quan-tri/duyet',
      builder: (context, state) => const PendingContentsPage(),
    ),
    GoRoute(
      path: '/quan-tri/duyet/hien-vat/:id',
      builder: (context, state) => ReviewPage(
        key: ValueKey(state.uri.path),
        id: int.tryParse(state.pathParameters['id']!) ?? 0,
      ),
    ),
    GoRoute(
      path: '/quan-tri/duyet/trien-lam/:id',
      builder: (context, state) => ReviewPage(
        key: ValueKey(state.uri.path),
        type: 'exhibition',
        id: int.tryParse(state.pathParameters['id']!) ?? 0,
      ),
    ),
    GoRoute(
      path: '/quan-tri/trien-lam',
      builder: (context, state) => const ExhibitionsPage(),
    ),
    // Phải đứng trước '/quan-tri/trien-lam/:id' để "moi" không bị coi là id.
    GoRoute(
      path: '/quan-tri/trien-lam/moi',
      builder: (context, state) =>
          ExhibitionEditorPage(key: ValueKey(state.uri.path)),
    ),
    GoRoute(
      path: '/quan-tri/trien-lam/:id',
      builder: (context, state) => ExhibitionEditorPage(
        key: ValueKey(state.uri.path),
        id: int.tryParse(state.pathParameters['id']!) ?? 0,
      ),
    ),
    GoRoute(
      path: '/quan-tri/cau-hoi',
      builder: (context, state) => const AssistantQuestionsPage(),
    ),
    GoRoute(
      path: '/quan-tri/khu-trung-bay',
      builder: (context, state) => const ZonesPage(),
    ),
    GoRoute(
      path: '/quan-tri/ve',
      builder: (context, state) => const TicketSettingsPage(),
    ),
    GoRoute(
      path: '/quan-tri/bao-cao',
      builder: (context, state) => const ReportsPage(),
    ),
    GoRoute(
      path: '/quan-tri/tai-khoan',
      builder: (context, state) => const AccountsPage(),
    ),
    GoRoute(path: '/soat-ve', builder: (context, state) => const CheckInPage()),
  ],
);
