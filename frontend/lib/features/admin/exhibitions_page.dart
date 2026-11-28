import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/session.dart';
import '../portal/exhibition_public_view.dart';
import 'admin_shell.dart';
import 'artifacts_page.dart';
import 'settings_section.dart';

/// US11 – Danh sách triển lãm (FR25). Biên tập viên thấy triển lãm của mình
/// và tạo mới; Quản lý thấy mọi triển lãm, mở ra để duyệt hoặc gỡ.
class ExhibitionsPage extends StatefulWidget {
  const ExhibitionsPage({super.key, this.api, this.session});

  final ApiClient? api;
  final Session? session;

  @override
  State<ExhibitionsPage> createState() => _ExhibitionsPageState();
}

class _ExhibitionsPageState extends State<ExhibitionsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late final bool _editor = (widget.session ?? defaultSession).role == 'EDITOR';
  String? _status;

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      title: 'Triển lãm',
      path: '/quan-tri/trien-lam',
      body: SettingsSection(
        key: ValueKey(_status),
        api: _api,
        path: '/api/v1/exhibitions${_status == null ? '' : '?status=$_status'}',
        title: _editor ? 'Triển lãm của tôi' : 'Mọi triển lãm',
        description: _editor
            ? 'Triển lãm bạn tạo. Soạn xong thì gửi duyệt; Quản lý duyệt thì '
                  'triển lãm hiện trên cổng công khai.'
            : 'Triển lãm của mọi Biên tập viên. Mở một triển lãm để xem trước, '
                  'duyệt khi Chờ duyệt hoặc gỡ khi Đã xuất bản.',
        addLabel: 'Tạo triển lãm',
        onAdd: _editor
            ? (context) async {
                GoRouter.maybeOf(context)?.go('/quan-tri/trien-lam/moi');
                return false;
              }
            : null,
        header: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in [
              (null, 'Tất cả'),
              for (final MapEntry(:key, :value) in artifactStatusLabels.entries)
                (key, value),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _status == value,
                onSelected: (_) => setState(() => _status = value),
              ),
          ],
        ),
        emptyText: 'Chưa có triển lãm nào.',
        rowBuilder: (context, item, reload) => InkWell(
          onTap: () => GoRouter.maybeOf(context)?.go(
            _editor
                ? '/quan-tri/trien-lam/${item['id']}'
                : '/quan-tri/duyet/trien-lam/${item['id']}',
          ),
          child: SettingsRow(
            title: item['title'] as String,
            subtitle: [
              exhibitionDates(item),
              phaseLabels[item['phase']] ?? '',
              '${item['artifactCount']} hiện vật',
              if (!_editor) item['editorName'] ?? '',
            ].where((part) => '$part'.isNotEmpty).join(' · '),
            badge: artifactStatusBadge(item['status']),
            trailing: const [Icon(Icons.chevron_right)],
          ),
        ),
      ),
    );
  }
}
