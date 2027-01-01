import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../portal/artifact_public_view.dart';
import '../portal/exhibition_public_view.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'artifacts_page.dart';
import 'content_editor_page.dart';
import 'settings_section.dart';

const _typeLabels = {'artifact': 'Hiện vật', 'exhibition': 'Triển lãm'};

/// "Mã · Tên"; triển lãm không có mã thì chỉ tên.
String _rowTitle(Item item) => [
  item['code'],
  item['title'],
].where((value) => '${value ?? ''}'.isNotEmpty).join(' · ');

/// US09 – Nội dung của tôi (FR21): bài Biên tập viên đang phụ trách, lọc theo
/// trạng thái, kèm lý do bị từ chối.
class MyContentsPage extends StatefulWidget {
  const MyContentsPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<MyContentsPage> createState() => _MyContentsPageState();
}

class _MyContentsPageState extends State<MyContentsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  String? _status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdminShell(
      title: 'Nội dung của tôi',
      path: '/quan-tri/noi-dung',
      body: SettingsSection(
        // Đổi bộ lọc thì dựng lại để tải danh sách mới.
        key: ValueKey(_status),
        api: _api,
        path:
            '/api/v1/contents/mine${_status == null ? '' : '?status=$_status'}',
        title: 'Nội dung của tôi',
        description:
            'Bài giới thiệu hiện vật và triển lãm bạn đang phụ trách. Bị từ '
            'chối thì sửa theo lý do rồi gửi duyệt lại. Muốn viết cho hiện vật '
            'khác, chọn hiện vật trong danh sách rồi bấm «Viết bài giới '
            'thiệu».',
        addLabel: 'Chọn hiện vật để viết',
        onAdd: (context) async {
          GoRouter.maybeOf(context)?.go('/quan-tri/hien-vat');
          return false;
        },
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed: () =>
                  GoRouter.maybeOf(context)?.go('/quan-tri/trien-lam/moi'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tạo triển lãm'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label) in [
                  (null, 'Tất cả'),
                  for (final MapEntry(:key, :value)
                      in artifactStatusLabels.entries)
                    (key, value),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _status == value,
                    onSelected: (_) => setState(() => _status = value),
                  ),
              ],
            ),
          ],
        ),
        emptyText: 'Chưa có nội dung nào.',
        rowBuilder: (context, item, reload) => InkWell(
          onTap: () => GoRouter.maybeOf(context)?.go(editorPath(item)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsRow(
                title: _rowTitle(item),
                subtitle:
                    '${_typeLabels[item['type']]} · Cập nhật '
                    '${isoDate(item['updatedAt'])}',
                badge: artifactStatusBadge(item['status']),
                trailing: const [Icon(Icons.chevron_right)],
              ),
              if (item['rejectReason'] case final String reason)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                    'Bị từ chối: $reason',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// US10 – Danh sách chờ duyệt của Quản lý (FR22), cũ nhất ở trên.
class PendingContentsPage extends StatelessWidget {
  const PendingContentsPage({super.key, this.api});

  final ApiClient? api;

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      title: 'Chờ duyệt',
      path: '/quan-tri/duyet',
      body: SettingsSection(
        api: api ?? ApiClient(),
        path: '/api/v1/contents/pending',
        title: 'Nội dung chờ duyệt',
        description:
            'Nội dung Biên tập viên đã gửi, gửi trước ở trên. Mở từng mục để '
            'xem trước như trên cổng công khai rồi duyệt hoặc từ chối.',
        emptyText: 'Không có nội dung nào đang chờ duyệt.',
        rowBuilder: (context, item, reload) => InkWell(
          onTap: () => GoRouter.maybeOf(context)?.go(reviewPath(item)),
          child: SettingsRow(
            title: _rowTitle(item),
            subtitle:
                '${_typeLabels[item['type']]} · ${item['editorName'] ?? ''} · '
                'Gửi ngày ${isoDate(item['submittedAt'])}',
            trailing: const [Icon(Icons.chevron_right)],
          ),
        ),
      ),
    );
  }
}

/// US10 – Quản lý xem trước nội dung rồi duyệt hoặc từ chối (FR22, FR23).
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    this.type = 'artifact',
    required this.id,
    this.api,
  });

  final String type;
  final int id;
  final ApiClient? api;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Item> _content = _api.getJson(_path);
  bool _busy = false;
  String? _error;

  bool get _exhibition => widget.type == 'exhibition';

  String get _path => _exhibition
      ? '/api/v1/exhibitions/${widget.id}'
      : '/api/v1/artifacts/${widget.id}';

  String get _base => '/api/v1/contents/${widget.type}/${widget.id}';

  void _back(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    GoRouter.maybeOf(context)?.go('/quan-tri/duyet');
  }

  Future<void> _approve() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.send('POST', '$_base/approve');
      if (mounted) _back('Đã duyệt, nội dung hiện trên cổng công khai');
    } catch (error) {
      _error = errorText(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _reject() async {
    final reason = TextEditingController();
    final done = await showDialog<bool>(
      context: context,
      builder: (context) => FormDialog(
        title: 'Từ chối nội dung',
        submitLabel: 'Từ chối',
        fields: [
          TextFormField(
            controller: reason,
            autofocus: true,
            minLines: 3,
            maxLines: null,
            decoration: const InputDecoration(
              labelText: 'Lý do từ chối *',
              helperText: 'Biên tập viên thấy lý do này để sửa lại',
              alignLabelWithHint: true,
            ),
            validator: requiredText,
          ),
        ],
        onSubmit: () =>
            _api.send('POST', '$_base/reject', {'reason': reason.text.trim()}),
      ),
    );
    if (done == true && mounted) _back('Đã từ chối, nội dung về Nháp');
  }

  /// Quản lý xem triển lãm Đã xuất bản từ danh sách triển lãm thì gỡ được ở
  /// đây; hiện vật thì gỡ ở hồ sơ hiện vật.
  Future<void> _unpublish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gỡ nội dung?'),
        content: const Text(
          'Nội dung sẽ ẩn khỏi cổng công khai. Biên tập viên sửa và gửi duyệt '
          'lại thì mới hiện trở lại.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Gỡ nội dung'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _api.send('POST', '$_base/unpublish');
      _content = _api.getJson(_path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gỡ nội dung khỏi cổng công khai')),
        );
      }
    } catch (error) {
      _error = errorText(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final theme = Theme.of(context);
    return AdminShell(
      title: 'Duyệt nội dung',
      path: '/quan-tri/duyet',
      body: FutureBuilder<Item>(
        future: _content,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorText(snapshot.error!)),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _content = _api.getJson(_path);
                    }),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }
          final content = snapshot.data!;
          final pending = content['status'] == 'PENDING';
          // Triển lãm không chờ duyệt thường được mở từ danh sách triển lãm.
          final (backPath, backLabel) = _exhibition && !pending
              ? ('/quan-tri/trien-lam', 'Danh sách triển lãm')
              : ('/quan-tri/duyet', 'Danh sách chờ duyệt');
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: EdgeInsets.all(narrow ? 16 : 32),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => GoRouter.maybeOf(context)?.go(backPath),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(backLabel),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              artifactStatusBadge(content['status']),
                              Text(
                                'Biên tập viên: ${content['editorName'] ?? '—'}'
                                '${content['submittedAt'] == null ? '' : ' · Gửi ngày ${isoDate(content['submittedAt'])}'}',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_exhibition && content['status'] == 'PUBLISHED')
                            OutlinedButton(
                              onPressed: _busy ? null : _unpublish,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                              ),
                              child: const Text('Gỡ'),
                            )
                          else if (!pending)
                            noticeBox(
                              context,
                              'Nội dung này không còn chờ duyệt.',
                            )
                          else
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                FilledButton(
                                  onPressed: _busy ? null : _approve,
                                  child: const Text('Duyệt'),
                                ),
                                OutlinedButton(
                                  onPressed: _busy ? null : _reject,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: theme.colorScheme.error,
                                  ),
                                  child: const Text('Từ chối'),
                                ),
                              ],
                            ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bản xem trước như trên cổng công khai',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _exhibition
                          ? ExhibitionPublicView(
                              exhibition: content,
                              imageBuilder: authImageBuilder(_api),
                              coverBuilder: (width, height) => AuthImage(
                                api: _api,
                                path: '$_path/cover',
                                width: width,
                                height: height,
                              ),
                            )
                          : ArtifactPublicView(
                              artifact: content,
                              imageBuilder: authImageBuilder(_api),
                              audioBuilder: (media) => AuthAudio(
                                api: _api,
                                mediaId: media['id'] as int,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
