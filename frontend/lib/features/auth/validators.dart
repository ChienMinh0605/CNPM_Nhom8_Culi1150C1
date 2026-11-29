/// Cùng quy tắc với máy chủ (AccountRules, Password): kiểm tra ngay khi nhập
/// để khỏi chờ máy chủ báo lỗi. Máy chủ vẫn kiểm tra lại.
String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Cần nhập email';
  return RegExp(r'^[^@\s]+@[^@\s.]+(\.[^@\s.]+)+$').hasMatch(email)
      ? null
      : 'Email không hợp lệ';
}

String? validatePhone(String? value) =>
    RegExp(r'^0[0-9]{9}$').hasMatch((value ?? '').trim())
    ? null
    : 'Số điện thoại gồm 10 chữ số, bắt đầu bằng 0';

/// NFR02: tối thiểu 8 ký tự, có chữ và số.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.length < 8) return 'Mật khẩu tối thiểu 8 ký tự';
  if (!RegExp(r'[0-9]').hasMatch(password) ||
      !RegExp(r'\p{L}', unicode: true).hasMatch(password)) {
    return 'Mật khẩu cần có cả chữ và số';
  }
  return null;
}
