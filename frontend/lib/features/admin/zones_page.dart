import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/pick_files.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'settings_section.dart';

const _path = '/api/v1/zones';

/// US07 – Năm khu trưng bày theo dòng thời gian (FR15, FR16). Chỉ Chuyên
/// viên sưu tập mở được. Mã khu cố định nên không có nút thêm.
class ZonesPage extends StatelessWidget {
  const ZonesPage({super.key, this.api, this.pickFiles = pickImages});

  final ApiClient? api;
  final PickFiles pickFiles;

  @override
  Widget build(BuildContext context) {
    final api = this.api ?? ApiClient();
    return AdminShell(
      title: 'Khu trưng bày',
      path: '/quan-tri/khu-trung-bay',
      body: SettingsSection(
        api: api,
        path: _path,
        title: 'Khu trưng bày',
        description:
            'Các khu xếp theo dòng thời gian. Mã khu cố định vì đã dùng trong '
            'mã hiện vật. Khu còn hiện vật thì không xóa được.',
        emptyText: 'Chưa có khu trưng bày nào.',
        rowBuilder: (context, item, reload) => SettingsRow(
          title: '${item['code']} · ${item['name']}',
          subtitle:
              '${item['periodRange']} · ${item['artifactCount']} hiện vật',
          trailing: [
            if (item['hasCover'] == true)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AuthImage(
                  // Mỗi lần tải lại danh sách là map mới, nên ảnh bìa vừa đổi
                  // được tải lại; dựng lại bình thường thì không.
                  key: ValueKey(item),
                  api: api,
                  path: '/api/v1/public/zones/${item['id']}/cover',
                  width: 64,
                  height: 40,
                ),
              ),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Thao tác',
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: () async {
                    if (await _showZoneDialog(context, api, item) == true) {
                      reload();
                    }
                  },
                  child: const Text('Sửa'),
                ),
                PopupMenuItem(
                  value: () => _changeCover(context, api, item, reload),
                  child: const Text('Đổi ảnh bìa'),
                ),
                PopupMenuItem(
                  value: () => confirmDelete(
                    context,
                    api: api,
                    path: '$_path/${item['id']}',
                    title: 'Xóa khu «${item['name']}»?',
                    message: 'Chỉ xóa được khu không còn hiện vật nào.',
                    onDone: reload,
                  ),
                  child: Text(
                    'Xóa',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeCover(
    BuildContext context,
    ApiClient api,
    Item item,
    VoidCallback reload,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    final files = await pickFiles();
    if (files.isEmpty) return;
    if (checkImageFile(files.first) case final problem?) return show(problem);
    try {
      await api.sendMultipart('PUT', '$_path/${item['id']}/cover', 'file', [
        files.first,
      ]);
      reload();
    } catch (error) {
      show(errorText(error));
    }
  }
}

Future<bool?> _showZoneDialog(BuildContext context, ApiClient api, Item item) {
  final name = TextEditingController(text: item['name'] as String);
  final period = TextEditingController(text: item['periodRange'] as String);
  final description = TextEditingController(
    text: item['description'] as String? ?? '',
  );
  return showDialog<bool>(
    context: context,
    builder: (context) => FormDialog(
      title: 'Sửa khu ${item['code']}',
      fields: [
        TextFormField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Tên khu'),
          validator: requiredText,
        ),
        TextFormField(
          controller: period,
          decoration: const InputDecoration(labelText: 'Khoảng niên đại'),
          validator: requiredText,
        ),
        TextFormField(
          controller: description,
          minLines: 3,
          maxLines: null,
          decoration: const InputDecoration(labelText: 'Mô tả'),
        ),
      ],
      onSubmit: () => api.send('PUT', '$_path/${item['id']}', {
        'name': name.text.trim(),
        'periodRange': period.text.trim(),
        'description': description.text.trim(),
      }),
    ),
  );
}
