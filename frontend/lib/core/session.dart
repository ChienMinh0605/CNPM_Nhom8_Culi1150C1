import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Account = Map<String, dynamic>;

/// Tên tiếng Việt của các vai trò (FR05) và Thành viên (FR08).
const roleLabels = {
  'ADMIN': 'Quản trị viên',
  'MANAGER': 'Quản lý bảo tàng',
  'CURATOR': 'Chuyên viên sưu tập',
  'EDITOR': 'Biên tập viên',
  'TICKET_STAFF': 'Nhân viên quầy vé',
  'MEMBER': 'Thành viên',
};

const staffRoles = {'ADMIN', 'MANAGER', 'CURATOR', 'EDITOR', 'TICKET_STAFF'};

/// Trang đầu tiên của mỗi vai trò sau khi đăng nhập (FR01): Thành viên về
/// trang chủ, Nhân viên quầy vé vào màn soát vé, Quản trị viên vào quản lý
/// tài khoản (chỉ có quyền đó), Chuyên viên sưu tập vào thẳng danh sách hiện
/// vật (việc chính hằng ngày), nhân viên khác vào trang quản trị.
String homeFor(String? role) => switch (role) {
  null || 'MEMBER' => '/',
  'TICKET_STAFF' => '/soat-ve',
  'ADMIN' => '/quan-tri/tai-khoan',
  'CURATOR' => '/quan-tri/hien-vat',
  _ => '/quan-tri',
};

/// Phiên đăng nhập hiện tại (US01). Lưu token và tài khoản vào bộ nhớ của
/// trình duyệt để tải lại trang (kể cả khi VNPay chuyển về) vẫn còn đăng
/// nhập. Router nghe [Session] để chuyển trang khi đăng nhập hoặc đăng xuất.
class Session extends ChangeNotifier {
  static const _tokenKey = 'dcsv.token';
  static const _accountKey = 'dcsv.account';

  String? _token;
  Account? _account;

  String? get token => _token;
  Account? get account => _account;
  String? get role => _account?['role'] as String?;
  bool get isStaff => staffRoles.contains(role);

  /// Đọc phiên đã lưu. Gọi một lần trước khi chạy app.
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final account = prefs.getString(_accountKey);
    if (token == null || account == null) return;
    _token = token;
    _account = jsonDecode(account) as Account;
  }

  /// [json] là kết quả của /auth/login hoặc /auth/register: { token, account }.
  Future<void> signIn(Map<String, dynamic> json) async {
    _token = json['token'] as String;
    _account = json['account'] as Account;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, _token!);
    await prefs.setString(_accountKey, jsonEncode(_account));
  }

  /// Cập nhật tài khoản (ví dụ sau khi /auth/me trả vai trò mới).
  Future<void> update(Account account) async {
    _account = account;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountKey, jsonEncode(account));
  }

  Future<void> clear() async {
    if (_token == null) return;
    _token = null;
    _account = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_accountKey);
  }
}

/// Phiên dùng chung cho cả app.
final defaultSession = Session();
