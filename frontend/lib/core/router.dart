import 'package:go_router/go_router.dart';

import '../features/admin/accounts_page.dart';
import '../features/admin/admin_home_page.dart';
import '../features/admin/ticket_settings_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/checkin/check_in_page.dart';
import '../features/portal/home_page.dart';
import '../features/portal/payment_result_page.dart';
import '../features/portal/ticket_purchase_page.dart';
import 'session.dart';

/// Vai trò được mở từng trang (ma trận phân quyền). Trang không có ở đây thì
/// ai cũng mở được. Đây chỉ là ẩn trang; máy chủ vẫn tự kiểm tra quyền (NFR03).
const pageRoles = <String, Set<String>>{
  '/quan-tri': {'MANAGER', 'CURATOR', 'EDITOR'},
  '/quan-tri/ve': {'MANAGER'},
  '/quan-tri/tai-khoan': {'ADMIN'},
  '/soat-ve': {'TICKET_STAFF'},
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
  final roles = pageRoles[uri.path];
  if (roles == null || roles.contains(role)) return null;
  if (role == null) {
    return Uri(
      path: '/dang-nhap',
      queryParameters: {'tiep': uri.toString()},
    ).toString();
  }
  return homeFor(role);
}

/// Ba khu vực giao diện: cổng công khai, trang quản trị, màn hình soát vé.
final GoRouter appRouter = GoRouter(
  refreshListenable: defaultSession,
  redirect: (context, state) => guard(state.uri, defaultSession.role),
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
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
    GoRoute(
      path: '/quan-tri',
      builder: (context, state) => const AdminHomePage(),
    ),
    GoRoute(
      path: '/quan-tri/ve',
      builder: (context, state) => const TicketSettingsPage(),
    ),
    GoRoute(
      path: '/quan-tri/tai-khoan',
      builder: (context, state) => const AccountsPage(),
    ),
    GoRoute(path: '/soat-ve', builder: (context, state) => const CheckInPage()),
  ],
);
