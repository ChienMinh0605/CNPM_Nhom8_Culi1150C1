import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/pick_files.dart';
import '../../core/session.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'artifacts_page.dart';
import 'content_editor_page.dart';
import 'settings_section.dart';

const _path = '/api/v1/artifacts';

/// Các ô chữ của hồ sơ: khóa JSON, nhãn, bắt buộc không, số dòng.
const _textFields = [
  ('name', 'Tên hiện vật', true, 1),
  ('dating', 'Niên đại', true, 1),
  ('yearFrom', 'Năm bắt đầu trên dòng thời gian', false, 1),
  ('yearTo', 'Năm kết thúc (trống là cùng năm bắt đầu)', false, 1),
  ('material', 'Chất liệu', true, 1),
  ('dimensions', 'Kích thước', false, 1),
  ('discoveryPlace', 'Nơi phát hiện', false, 1),
  ('conservationStatus', 'Tình trạng bảo quản', false, 1),
  ('storageLocation', 'Vị trí lưu giữ', false, 1),
  ('expertDescription', 'Mô tả chuyên môn', false, 6),
];

/// Hai ô năm để xếp dòng thời gian (FR48): số nguyên, âm là trước Công nguyên.
const _yearFields = {'yearFrom', 'yearTo'};

/// US05 – Hồ sơ hiện vật (FR09–FR12) và ảnh, video của nó (US06). Không có
/// [id] là tạo mới. Chỉ Chuyên viên sưu tập sửa; Quản lý và Biên tập viên xem.
/// Khối bài giới thiệu: Biên tập viên mở trang viết, Quản lý gỡ (US08, US10).
class ArtifactPage extends StatefulWidget {
  const ArtifactPage({
    super.key,
    this.id,
    this.api,
    this.session,
    this.pickFiles = pickImages,
    this.pickNarration = pickAudio,
  });

  final int? id;
  final ApiClient? api;
  final Session? session;
  final PickFiles pickFiles;
  final PickFiles pickNarration;

  @override
  State<ArtifactPage> createState() => _ArtifactPageState();
}

class _ArtifactPageState extends State<ArtifactPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late final Session _session = widget.session ?? defaultSession;
  late final bool _canEdit = _session.role == 'CURATOR';
  final _formKey = GlobalKey<FormState>();
  final _controllers = {
    for (final (key, _, _, _) in _textFields) key: TextEditingController(),
  };
  late Future<void> _loading = _load();
  List<Item> _zones = [];
  Item? _artifact;
  int? _zoneId;
  bool _saving = false;
  String? _error;

  Future<void> _load() async {
    final results = await Future.wait([
      loadZones(_api),
      if (widget.id != null) _api.getJson('$_path/${widget.id}'),
    ]);
    _zones = results[0] as List<Item>;
    if (results.length > 1) _fill(results[1] as Item);
  }

  void _fill(Item artifact) {
    _artifact = artifact;
    _zoneId = artifact['zoneId'] as int?;
    for (final MapEntry(:key, :value) in _controllers.entries) {
      value.text = '${artifact[key] ?? ''}';
    }
  }

  int? _year(String key) => int.tryParse(_controllers[key]!.text.trim());

  String? _validateYear(String key) {
    final text = _controllers[key]!.text.trim();
    final from = _year('yearFrom');
    if (text.isEmpty) {
      return key == 'yearFrom' && _controllers['yearTo']!.text.trim().isNotEmpty
          ? 'Nhập năm bắt đầu'
          : null;
    }
    final year = _year(key);
    if (year == null || year == 0) {
      return 'Nhập số nguyên, trước Công nguyên ghi số âm (ví dụ -300)';
    }
    return key == 'yearTo' && from != null && year < from
        ? 'Năm kết thúc không được trước năm bắt đầu'
        : null;
  }

  /// Sau khi đổi ảnh: chỉ lấy lại ảnh và trạng thái, giữ chữ đang gõ dở.
  Future<void> _reloadMedia() async {
    try {
      final artifact = await _api.getJson('$_path/${_artifact!['id']}');
      if (mounted) setState(() => _artifact = artifact);
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final status = _artifact?['status'];
    if (status == 'PUBLISHED' || status == 'UNPUBLISHED') {
      // FR11: sửa hồ sơ đã xuất bản thì máy chủ đưa về Nháp.
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Lưu thay đổi?'),
          content: Text(
            'Hồ sơ đang ở trạng thái «${artifactStatusLabels[status]}». Sau '
            'khi lưu, hồ sơ về Nháp và phải gửi duyệt lại.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Lưu và về Nháp'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = {
      'zoneId': _zoneId,
      for (final MapEntry(:key, :value) in _controllers.entries)
        if (!_yearFields.contains(key)) key: value.text.trim(),
      'yearFrom': _year('yearFrom'),
      'yearTo': _year('yearTo') ?? _year('yearFrom'),
    };
    final isNew = _artifact == null;
    try {
      final saved = isNew
          ? await _api.send('POST', _path, body)
          : await _api.send('PUT', '$_path/${_artifact!['id']}', body);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fill(saved);
      });
      messenger.showSnackBar(
        SnackBar(content: Text('Đã lưu hồ sơ ${saved['code']}')),
      );
      if (isNew) router?.go('/quan-tri/hien-vat/${saved['id']}');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorText(error);
      });
    }
  }

  Future<void> _unpublish() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Gỡ nội dung ${_artifact!['code']}?'),
        content: const Text(
          'Hiện vật sẽ ẩn khỏi cổng công khai. Biên tập viên sửa và gửi duyệt '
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
    if (confirmed != true) return;
    try {
      await _api.send(
        'POST',
        '/api/v1/contents/artifact/${_artifact!['id']}/unpublish',
      );
      await _reloadMedia();
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã gỡ nội dung khỏi cổng công khai')),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(error))));
    }
  }

  /// Trạng thái bài giới thiệu và người phụ trách, mọi vai trò được xem đều
  /// thấy. Lý do từ chối chỉ Quản lý và Biên tập viên phụ trách thấy.
  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final artifact = _artifact!;
    final role = _session.role;
    final editorId = artifact['editorId'];
    final mine = editorId == null || editorId == _session.account?['id'];
    final editorName = artifact['editorName'] as String?;
    final rejectReason = artifact['rejectReason'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bài giới thiệu công chúng',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                artifactStatusBadge(artifact['status']),
                Text(
                  editorName == null
                      ? 'Chưa có Biên tập viên phụ trách'
                      : 'Biên tập viên phụ trách: $editorName',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            if (rejectReason != null &&
                (role == 'MANAGER' || (role == 'EDITOR' && mine))) ...[
              const SizedBox(height: 12),
              noticeBox(
                context,
                'Quản lý đã từ chối: $rejectReason',
                error: true,
                icon: Icons.error_outline,
              ),
            ],
            if (role == 'EDITOR') ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    GoRouter.maybeOf(context)
                        ?.go('/quan-tri/hien-vat/${artifact['id']}/bien-tap'),
                icon: const Icon(Icons.edit_note_outlined, size: 18),
                label: Text(
                  mine ? 'Viết bài giới thiệu' : 'Xem bài giới thiệu',
                ),
              ),
            ],
            if (role == 'MANAGER' && artifact['status'] == 'PUBLISHED') ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _unpublish,
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: const Text('Gỡ nội dung'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _delete() {
    final router = GoRouter.maybeOf(context);
    confirmDelete(
      context,
      api: _api,
      path: '$_path/${_artifact!['id']}',
      title: 'Xóa hồ sơ ${_artifact!['code']}?',
      message: 'Hồ sơ cùng toàn bộ ảnh, video bị xóa, không khôi phục được.',
      onDone: () => router?.go('/quan-tri/hien-vat'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return AdminShell(
      title: widget.id == null ? 'Thêm hiện vật' : 'Hồ sơ hiện vật',
      path: '/quan-tri/hien-vat',
      body: FutureBuilder<void>(
        future: _loading,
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
                      _loading = _load();
                    }),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }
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
                      onPressed: () =>
                          GoRouter.maybeOf(context)?.go('/quan-tri/hien-vat'),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Danh sách hiện vật'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _form(context),
                  if (_artifact != null) ...[
                    const SizedBox(height: 16),
                    _content(context),
                    const SizedBox(height: 16),
                    MediaSection(
                      api: _api,
                      artifact: _artifact!,
                      canEdit: _canEdit,
                      pickFiles: widget.pickFiles,
                      pickNarration: widget.pickNarration,
                      onChanged: _reloadMedia,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _form(BuildContext context) {
    final theme = Theme.of(context);
    final artifact = _artifact;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          // Lỗi tự mất khi người dùng sửa lại trường, không phải bấm Lưu lần nữa.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (artifact != null) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    artifactStatusBadge(artifact['status']),
                    Text(
                      'Cập nhật ${formatDate(DateTime.parse(artifact['updatedAt'] as String).toLocal())}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: ValueKey(artifact?['code']),
                initialValue: artifact?['code'] as String? ?? '',
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Mã hiện vật',
                  hintText: 'Hệ thống tự cấp khi lưu',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _zoneId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Khu trưng bày *'),
                items: [
                  for (final zone in _zones)
                    DropdownMenuItem(
                      value: zone['id'] as int,
                      child: Text('${zone['code']} · ${zone['name']}'),
                    ),
                ],
                onChanged: _canEdit
                    ? (value) => setState(() => _zoneId = value)
                    : null,
                validator: (value) =>
                    value == null ? 'Chọn khu trưng bày' : null,
              ),
              for (final (key, label, required, lines) in _textFields)
                // Biên tập viên không được xem hai trường này nên máy chủ
                // không trả khóa của chúng.
                if (artifact == null || artifact.containsKey(key)) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _controllers[key],
                    readOnly: !_canEdit,
                    minLines: lines,
                    maxLines: lines == 1 ? 1 : null,
                    decoration: InputDecoration(
                      labelText: required ? '$label *' : label,
                      alignLabelWithHint: lines > 1,
                      helperText: key == 'yearFrom'
                          ? 'Trước Công nguyên ghi số âm. Để trống thì hiện '
                                'vật không lên dòng thời gian.'
                          : null,
                      helperMaxLines: 3,
                    ),
                    validator: _yearFields.contains(key)
                        ? (_) => _validateYear(key)
                        : required
                        ? requiredText
                        : null,
                  ),
                ],
              if (_canEdit) ...[
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Đang lưu…' : 'Lưu hồ sơ'),
                    ),
                    if (artifact?['status'] == 'DRAFT')
                      OutlinedButton(
                        onPressed: _delete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        child: const Text('Xóa hồ sơ'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
