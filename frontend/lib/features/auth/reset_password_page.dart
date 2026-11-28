import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import 'auth_card.dart';
import 'validators.dart';

/// US02 – Đặt lại mật khẩu (FR04) từ liên kết trong email
/// (`/dat-lai-mat-khau?token=...`).
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.token, this.api});

  final String? token;
  final ApiClient? api;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _done = false;
  String? _error;

  /// Liên kết sai, đã dùng hoặc hết hạn: mời gửi lại liên kết mới.
  bool _badToken = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _badToken = false;
    });
    try {
      await _api.send('POST', '/api/v1/auth/reset-password', {
        'token': widget.token,
        'password': _password.text,
      });
      if (mounted) setState(() => _done = true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = errorText(error);
          _badToken = error is ApiException && error.code == 'INVALID_TOKEN';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resend = TextButton(
      onPressed: () => context.go('/quen-mat-khau'),
      child: const Text('Gửi lại liên kết'),
    );
    final login = FilledButton(
      onPressed: () => context.go('/dang-nhap'),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: const Text('Đăng nhập'),
    );
    if ((widget.token ?? '').isEmpty) {
      return AuthCard(
        title: 'Liên kết không hợp lệ',
        subtitle: 'Liên kết đặt lại mật khẩu thiếu mã xác nhận',
        children: [resend],
      );
    }
    if (_done) {
      return AuthCard(
        title: 'Đã đặt lại mật khẩu',
        subtitle: 'Đăng nhập bằng mật khẩu mới của bạn',
        children: [login],
      );
    }
    return Form(
      key: _formKey,
      child: AuthCard(
        title: 'Đặt lại mật khẩu',
        subtitle: 'Chọn mật khẩu mới cho tài khoản',
        children: [
          PasswordField(
            controller: _password,
            label: 'Mật khẩu mới',
            newPassword: true,
            validator: validatePassword,
          ),
          const SizedBox(height: 4),
          Text(
            'Tối thiểu 8 ký tự, có cả chữ và số.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _confirm,
            label: 'Nhập lại mật khẩu mới',
            newPassword: true,
            onSubmitted: _submit,
            validator: (value) =>
                value == _password.text ? null : 'Hai mật khẩu chưa giống nhau',
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            if (_badToken) resend,
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_busy ? 'Đang lưu…' : 'Đặt mật khẩu mới'),
          ),
        ],
      ),
    );
  }
}
