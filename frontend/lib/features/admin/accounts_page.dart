import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import '../auth/auth_card.dart';
import '../auth/validators.dart';
import 'admin_shell.dart';
import 'settings_section.dart';

const _path = '/api/v1/accounts';

/// US03 – Quản lý tài khoản nhân viên và vai trò (FR05, FR06). Chỉ Quản trị
/// viên mở được. Tài khoản Thành viên không hiện ở đây (phần Phát triển sau).
class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key, this.api, this.session});

  final ApiClient? api;
  final Session? session;

  @override
  Widget build(BuildContext context) {
    final api = this.api ?? ApiClient();
    final myId = (session ?? defaultSession).account?['id'];
    return AdminShell(
      title: 'Tài khoản nhân viên',
      path: '/quan-tri/tai-khoan',
      body: SettingsSection(
        api: api,
        path: _path,
        title: 'Tài khoản nhân viên',
        description:
            'Mỗi tài khoản có một vai trò. Tài khoản bị khóa không đăng nhập '
            'được và bị đăng xuất ngay.',
        addLabel: 'Thêm tài khoản',
        emptyText: 'Chưa có tài khoản nhân viên nào.',
        onAdd: (context) => _showAccountDialog(context, api),
        rowBuilder: (context, item, reload) {
          final locked = item['locked'] as bool;
          final isMe = item['id'] == myId;
          return SettingsRow(
            title: isMe ? '${item['fullName']} (bạn)' : item['fullName'],
            subtitle:
                '${item['email']} · ${roleLabels[item['role']] ?? item['role']}',
            dimmed: locked,
            badge: StatusBadge(
              label: locked ? 'Đã khóa' : 'Đang hoạt động',
              active: !locked,
            ),
            trailing: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Sửa',
                onPressed: () async {
                  if (await _showAccountDialog(context, api, item, isMe) ==
                      true) {
                    reload();
                  }
                },
              ),
              // Không tự khóa mình, để không mất Quản trị viên cuối cùng.
              if (!isMe)
                IconButton(
                  icon: Icon(
                    locked ? Icons.lock_open_outlined : Icons.lock_outline,
                  ),
                  tooltip: locked ? 'Mở khóa' : 'Khóa',
                  onPressed: () =>
                      _toggleLock(context, api, item).then((_) => reload()),
                ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _toggleLock(BuildContext context, ApiClient api, Item item) async {
  final locked = item['locked'] as bool;
  final messenger = ScaffoldMessenger.of(context);
  if (!locked) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Khóa tài khoản «${item['fullName']}»?'),
        content: const Text(
          'Người này bị đăng xuất ngay và không đăng nhập được cho tới khi '
          'được mở khóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Khóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  try {
    await api.send(
      'POST',
      '$_path/${item['id']}/${locked ? 'unlock' : 'lock'}',
    );
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(errorText(error))));
  }
}

Future<bool?> _showAccountDialog(
  BuildContext context,
  ApiClient api, [
  Item? item,
  bool isMe = false,
]) {
  final name = TextEditingController(text: item?['fullName'] as String? ?? '');
  final email = TextEditingController(text: item?['email'] as String? ?? '');
  final password = TextEditingController();
  var role = item?['role'] as String? ?? 'EDITOR';
  return showDialog<bool>(
    context: context,
    builder: (context) => FormDialog(
      title: item == null ? 'Thêm tài khoản nhân viên' : 'Sửa tài khoản',
      fields: [
        TextFormField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Họ tên'),
          validator: requiredText,
        ),
        TextFormField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
          validator: validateEmail,
        ),
        DropdownButtonFormField<String>(
          initialValue: role,
          decoration: InputDecoration(
            labelText: 'Vai trò',
            helperText: isMe ? 'Không tự đổi vai trò của chính mình' : null,
          ),
          items: [
            for (final r in staffRoles)
              DropdownMenuItem(value: r, child: Text(roleLabels[r]!)),
          ],
          onChanged: isMe ? null : (value) => role = value!,
        ),
        // shortcut: Quản trị viên đặt mật khẩu đầu tiên rồi báo cho nhân viên;
        // khi có US02 thì gửi email để nhân viên tự đặt.
        if (item == null)
          PasswordField(
            controller: password,
            label: 'Mật khẩu ban đầu',
            newPassword: true,
            validator: validatePassword,
          ),
      ],
      onSubmit: () {
        final body = {
          'fullName': name.text.trim(),
          'email': email.text.trim(),
          'role': role,
          if (item == null) 'password': password.text,
        };
        return item == null
            ? api.send('POST', _path, body)
            : api.send('PUT', '$_path/${item['id']}', body);
      },
    ),
  );
}
