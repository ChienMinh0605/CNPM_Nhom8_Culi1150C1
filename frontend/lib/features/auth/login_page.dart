import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import 'auth_card.dart';

/// US01 – Đăng nhập (FR01, FR02). Đăng nhập xong thì router tự chuyển trang:
/// về [next] nếu có, không thì về trang đầu của vai trò (xem guard).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.next, this.api, this.session});

  /// Trang muốn mở trước khi bị chuyển sang đăng nhập.
  final String? next;
  final ApiClient? api;
  final Session? session;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final json = await _api.send('POST', '/api/v1/auth/login', {
        'email': _email.text.trim(),
        'password': _password.text,
      });
      await (widget.session ?? defaultSession).signIn(json);
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    return Form(
      key: _formKey,
      child: AuthCard(
        title: 'Đăng nhập',
        subtitle: 'Dùng email và mật khẩu của bạn',
        children: [
          TextFormField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Cần nhập email' : null,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            onSubmitted: _submit,
            validator: (value) =>
                (value ?? '').isEmpty ? 'Cần nhập mật khẩu' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              // shortcut: chưa có US02 (quên mật khẩu), làm ở Sprint 2.
              onPressed: null,
              child: const Text('Quên mật khẩu? (sắp có)'),
            ),
          ),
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
            child: Text(_busy ? 'Đang đăng nhập…' : 'Đăng nhập'),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Chưa có tài khoản?'),
              TextButton(
                onPressed: () => context.go(
                  Uri(
                    path: '/dang-ky',
                    queryParameters: next == null ? null : {'tiep': next},
                  ).toString(),
                ),
                child: const Text('Đăng ký Thành viên'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
