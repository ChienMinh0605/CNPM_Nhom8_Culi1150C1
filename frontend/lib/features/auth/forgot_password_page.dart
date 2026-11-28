import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import 'auth_card.dart';
import 'validators.dart';

/// US02 – Quên mật khẩu (FR04): gửi email có liên kết đặt lại. Máy chủ trả
/// cùng một câu dù email có tài khoản hay không, nên trang cũng chỉ báo
/// chung chung để không lộ email nào đã đăng ký.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.send('POST', '/api/v1/auth/forgot-password', {
        'email': _email.text.trim(),
      });
      if (mounted) setState(() => _sent = true);
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backToLogin = TextButton(
      onPressed: () => context.go('/dang-nhap'),
      child: const Text('Quay lại đăng nhập'),
    );
    if (_sent) {
      return AuthCard(
        title: 'Kiểm tra hộp thư',
        subtitle: _email.text.trim(),
        children: [
          const Text(
            'Nếu email này có tài khoản, chúng tôi đã gửi liên kết đặt lại '
            'mật khẩu, hạn 30 phút. Kiểm tra hộp thư (cả thư rác).',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          backToLogin,
        ],
      );
    }
    return Form(
      key: _formKey,
      child: AuthCard(
        title: 'Quên mật khẩu',
        subtitle: 'Nhập email đăng ký để nhận liên kết đặt lại mật khẩu',
        children: [
          TextFormField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validateEmail,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_busy ? 'Đang gửi…' : 'Gửi liên kết'),
          ),
          const SizedBox(height: 12),
          backToLogin,
        ],
      ),
    );
  }
}
