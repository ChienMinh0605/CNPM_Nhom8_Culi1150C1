import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import 'auth_card.dart';
import 'validators.dart';

/// US04 – Đăng ký tài khoản Thành viên (FR08). Đăng ký xong là đăng nhập
/// luôn, router chuyển về [next] (thường là trang mua vé) hoặc trang chủ.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.next, this.api, this.session});

  final String? next;
  final ApiClient? api;
  final Session? session;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final json = await _api.send('POST', '/api/v1/auth/register', {
        'fullName': _name.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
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
        title: 'Đăng ký Thành viên',
        subtitle: 'Tạo tài khoản để mua vé tham quan online',
        children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            autofillHints: const [AutofillHints.name],
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Họ tên'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Cần nhập họ tên' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validateEmail,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: const InputDecoration(labelText: 'Số điện thoại'),
            validator: validatePhone,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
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
            label: 'Nhập lại mật khẩu',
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
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_busy ? 'Đang tạo tài khoản…' : 'Đăng ký'),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Đã có tài khoản?'),
              TextButton(
                onPressed: () => context.go(
                  Uri(
                    path: '/dang-nhap',
                    queryParameters: next == null ? null : {'tiep': next},
                  ).toString(),
                ),
                child: const Text('Đăng nhập'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
