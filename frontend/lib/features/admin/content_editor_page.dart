import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/session.dart';
import '../portal/artifact_public_view.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'artifacts_page.dart';
import 'settings_section.dart';

const maxSummaryChars = 200;
const maxDescriptionChars = 20000;

/// Đoạn đường dẫn trang quản trị của từng loại nội dung.
const _routeSegments = {'artifact': 'hien-vat', 'exhibition': 'trien-lam'};

/// Bài hiện vật soạn ở trang con của hồ sơ; triển lãm có trang riêng.
String editorPath(Item item) => item['type'] == 'exhibition'
    ? '/quan-tri/trien-lam/${item['id']}'
    : '/quan-tri/hien-vat/${item['id']}/bien-tap';

String reviewPath(Item item) =>
    '/quan-tri/duyet/${_routeSegments[item['type']]}/${item['id']}';

/// Ngày dd/mm/yyyy từ chuỗi ISO của máy chủ; rỗng nếu không có.
String isoDate(Object? iso) =>
    iso == null ? '' : formatDate(DateTime.parse(iso as String).toLocal());

/// Ảnh trong quản trị phải tải kèm token.
MediaImageBuilder authImageBuilder(ApiClient api) =>
    (media, width, height) => AuthImage(
      key: ValueKey(media['id']),
      api: api,
      path: '/api/v1/media/${media['id']}/file',
      width: width,
      height: height,
    );

/// Khung báo nổi bật: lý do bị từ chối, lý do không sửa được.
Widget noticeBox(
  BuildContext context,
  String text, {
  bool error = false,
  IconData icon = Icons.info_outline,
}) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: error ? scheme.errorContainer : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: error ? scheme.onErrorContainer : null),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: error ? scheme.onErrorContainer : null),
          ),
        ),
      ],
    ),
  );
}

/// US08, US09 – Biên tập viên viết tóm tắt và bài giới thiệu công chúng cho
/// một hiện vật (FR17, FR18), lưu nháp và gửi duyệt (FR19, FR20).
class ContentEditorPage extends StatefulWidget {
  const ContentEditorPage({
    super.key,
    required this.id,
    this.api,
    this.session,
  });

  final int id;
  final ApiClient? api;
  final Session? session;

  @override
  State<ContentEditorPage> createState() => _ContentEditorPageState();
}

class _ContentEditorPageState extends State<ContentEditorPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late final Session _session = widget.session ?? defaultSession;
  final _formKey = GlobalKey<FormState>();
  final _summary = TextEditingController();
  final _body = TextEditingController();
  final _bodyFocus = FocusNode();
  late Future<void> _loading = _load();
  late Item _artifact;
  bool _preview = false;
  bool _busy = false;

  /// Gửi duyệt thì tóm tắt và bài không được rỗng; lưu nháp thì được.
  bool _forSubmit = false;
  String? _error;

  String get _path => '/api/v1/artifacts/${widget.id}';

  Future<void> _load() async {
    _artifact = await _api.getJson(_path);
    _summary.text = _artifact['summary'] as String? ?? '';
    _body.text = _artifact['publicDescription'] as String? ?? '';
  }

  @override
  void dispose() {
    _summary.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  /// Lý do không sửa được; null là sửa được.
  String? get _lockReason {
    final editorId = _artifact['editorId'];
    if (editorId != null && editorId != _session.account?['id']) {
      return 'Hiện vật này do Biên tập viên ${_artifact['editorName']} phụ '
          'trách. Bạn chỉ xem được, không sửa được.';
    }
    if (_artifact['status'] == 'PENDING') {
      return 'Nội dung đang chờ Quản lý duyệt nên chưa sửa được. Khi được '
          'duyệt hoặc bị từ chối, bạn mới sửa tiếp.';
    }
    return null;
  }

  String? _checkLength(String? value, int max, String name, String empty) {
    // Máy chủ đếm theo code point, không theo chữ hiển thị.
    final count = (value ?? '').trim().runes.length;
    if (count > max) return '$name tối đa $max ký tự (đang có $count)';
    if (_forSubmit && count == 0) return empty;
    return null;
  }

  Future<void> _save({bool submit = false}) async {
    _forSubmit = submit;
    if (!_formKey.currentState!.validate()) {
      // Đang xem trước thì quay về khung soạn để thấy lỗi.
      setState(() => _preview = false);
      return;
    }
    final status = _artifact['status'];
    if (status == 'PUBLISHED' || status == 'UNPUBLISHED') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Lưu thay đổi?'),
          content: Text(
            'Nội dung đang ở trạng thái «${artifactStatusLabels[status]}». '
            'Sau khi lưu, nội dung về Nháp và tạm ẩn khỏi cổng công khai cho '
            'đến khi Quản lý duyệt lại.',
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
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Gửi duyệt cũng lưu trước, để Quản lý duyệt đúng bản đang thấy.
      _artifact = await _api.send('PUT', '$_path/public-description', {
        'summary': _summary.text.trim(),
        'publicDescription': _body.text.trim(),
      });
      if (submit) {
        await _api.send(
          'POST',
          '/api/v1/contents/artifact/${widget.id}/submit',
        );
        _artifact = await _api.getJson(_path);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            submit
                ? 'Đã gửi duyệt, chờ Quản lý duyệt'
                : 'Đã lưu bài giới thiệu',
          ),
        ),
      );
    } catch (error) {
      _error = errorText(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  // Bấm nút trên thanh công cụ làm ô soạn mất con trỏ; trả lại con trỏ để gõ
  // tiếp ngay vào giữa cặp dấu vừa chèn.
  void _edit(TextEditingValue Function(TextEditingValue value) change) {
    _body.value = change(_body.value);
    _bodyFocus.requestFocus();
  }

  Future<void> _insertImage() async {
    final images = publicImages(_artifact);
    final media = await showDialog<Item>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Chèn ảnh Công khai'),
        children: [
          if (images.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'Hiện vật chưa có ảnh Công khai. Nhờ Chuyên viên sưu tập chuyển '
                'ảnh sang Công khai (kèm nguồn và giấy phép).',
              ),
            ),
          for (final media in images)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(media),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: authImageBuilder(_api)(media, 64, 48),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${media['title'] ?? ''}'.isEmpty
                          ? 'Ảnh #${media['id']}'
                          : '${media['title']}',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (media == null) return;
    // Bỏ ký tự làm vỡ cú pháp ảnh.
    final caption = '${media['title'] ?? ''}'.replaceAll(
      RegExp(r'[\[\]\n]'),
      '',
    );
    _edit((value) => _insertBlock(value, '![$caption](media:${media['id']})'));
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return AdminShell(
      title: 'Biên tập bài giới thiệu',
      path: '/quan-tri/noi-dung',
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
          final lock = _lockReason;
          final rejectReason = _artifact['rejectReason'] as String?;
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
                          GoRouter.maybeOf(context)?.go('/quan-tri/noi-dung'),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Nội dung của tôi'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _info(context),
                  if (rejectReason != null) ...[
                    const SizedBox(height: 16),
                    noticeBox(
                      context,
                      'Quản lý đã từ chối: $rejectReason',
                      error: true,
                      icon: Icons.error_outline,
                    ),
                  ],
                  if (lock != null) ...[
                    const SizedBox(height: 16),
                    noticeBox(context, lock, icon: Icons.lock_outline),
                  ],
                  const SizedBox(height: 16),
                  _editor(context, lock == null),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Thông tin chuyên môn do Chuyên viên nhập, Biên tập viên chỉ xem (FR18).
  Widget _info(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final editorName = _artifact['editorName'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _artifact['name'] as String,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                artifactStatusBadge(_artifact['status']),
                Text(
                  editorName == null
                      ? 'Chưa có Biên tập viên phụ trách'
                      : 'Phụ trách: $editorName',
                  style: TextStyle(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                for (final (key, label) in const [
                  ('code', 'Mã'),
                  ('dating', 'Niên đại'),
                  ('material', 'Chất liệu'),
                  ('dimensions', 'Kích thước'),
                ])
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      Text(
                        '${_artifact[key] ?? ''}'.isEmpty
                            ? '—'
                            : '${_artifact[key]}',
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _editor(BuildContext context, bool canEdit) {
    final theme = Theme.of(context);
    final tools = [
      (Icons.format_bold, 'Đậm', (TextEditingValue v) => _wrap(v, '**')),
      (Icons.format_italic, 'Nghiêng', (TextEditingValue v) => _wrap(v, '*')),
      (
        Icons.title,
        'Tiêu đề',
        (TextEditingValue v) => _prefix(v, (_) => '## '),
      ),
      (
        Icons.format_list_bulleted,
        'Danh sách chấm',
        (TextEditingValue v) => _prefix(v, (_) => '- '),
      ),
      (
        Icons.format_list_numbered,
        'Danh sách số',
        (TextEditingValue v) => _prefix(v, (i) => '${i + 1}. '),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Soạn'),
                      icon: Icon(Icons.edit_outlined),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Xem trước'),
                      icon: Icon(Icons.visibility_outlined),
                    ),
                  ],
                  selected: {_preview},
                  onSelectionChanged: (value) =>
                      setState(() => _preview = value.first),
                ),
              ),
              const SizedBox(height: 16),
              // Giữ ô nhập trong Form khi xem trước để Lưu vẫn kiểm được lỗi.
              Offstage(
                offstage: _preview,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _summary,
                      readOnly: !canEdit,
                      maxLength: maxSummaryChars,
                      minLines: 2,
                      maxLines: null,
                      decoration: const InputDecoration(
                        labelText: 'Tóm tắt',
                        alignLabelWithHint: true,
                        helperText: 'Một hai câu hiện ở danh sách hiện vật',
                      ),
                      validator: (value) => _checkLength(
                        value,
                        maxSummaryChars,
                        'Tóm tắt',
                        'Cần có tóm tắt trước khi gửi duyệt',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      children: [
                        for (final (icon, tooltip, change) in tools)
                          IconButton(
                            icon: Icon(icon),
                            tooltip: tooltip,
                            onPressed: canEdit ? () => _edit(change) : null,
                          ),
                        IconButton(
                          icon: const Icon(Icons.image_outlined),
                          tooltip: 'Chèn ảnh',
                          onPressed: canEdit ? _insertImage : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _body,
                      focusNode: _bodyFocus,
                      readOnly: !canEdit,
                      minLines: 12,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        labelText: 'Bài giới thiệu (Markdown)',
                        alignLabelWithHint: true,
                        helperText:
                            '# Tiêu đề, **đậm**, *nghiêng*, - danh sách, '
                            '1. danh sách số',
                        helperMaxLines: 2,
                      ),
                      validator: (value) => _checkLength(
                        value,
                        maxDescriptionChars,
                        'Bài giới thiệu',
                        'Cần có bài giới thiệu trước khi gửi duyệt',
                      ),
                    ),
                  ],
                ),
              ),
              if (_preview)
                ArtifactPublicView(
                  artifact: {
                    ..._artifact,
                    'summary': _summary.text.trim(),
                    'publicDescription': _body.text,
                  },
                  imageBuilder: authImageBuilder(_api),
                  audioBuilder: (media) =>
                      AuthAudio(api: _api, mediaId: media['id'] as int),
                ),
              if (canEdit) ...[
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
                      onPressed: _busy ? null : _save,
                      child: Text(_busy ? 'Đang lưu…' : 'Lưu'),
                    ),
                    if (_artifact['status'] == 'DRAFT')
                      OutlinedButton(
                        onPressed: _busy ? null : () => _save(submit: true),
                        child: const Text('Gửi duyệt'),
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

/// Vùng chọn hiện tại; ô chưa từng có con trỏ thì coi như ở cuối.
TextSelection _selection(TextEditingValue value) => value.selection.isValid
    ? value.selection
    : TextSelection.collapsed(offset: value.text.length);

/// Bọc đoạn đang chọn bằng [mark]; không chọn gì thì để con trỏ giữa cặp mark.
TextEditingValue _wrap(TextEditingValue value, String mark) {
  final selection = _selection(value);
  return TextEditingValue(
    text:
        selection.textBefore(value.text) +
        mark +
        selection.textInside(value.text) +
        mark +
        selection.textAfter(value.text),
    selection: TextSelection(
      baseOffset: selection.start + mark.length,
      extentOffset: selection.end + mark.length,
    ),
  );
}

/// Thêm [prefix] vào đầu mọi dòng có trong vùng chọn.
TextEditingValue _prefix(
  TextEditingValue value,
  String Function(int index) prefix,
) {
  final text = value.text;
  final selection = _selection(value);
  final from = selection.start == 0
      ? 0
      : text.lastIndexOf('\n', selection.start - 1) + 1;
  // Chọn trọn dòng (kể cả dấu xuống dòng cuối) thì không kéo theo dòng sau.
  final end = selection.end > selection.start && text[selection.end - 1] == '\n'
      ? selection.end - 1
      : selection.end;
  var to = text.indexOf('\n', end);
  if (to < 0) to = text.length;
  final block = [
    for (final (index, line) in text.substring(from, to).split('\n').indexed)
      '${prefix(index)}$line',
  ].join('\n');
  return TextEditingValue(
    text: text.replaceRange(from, to, block),
    selection: TextSelection.collapsed(offset: from + block.length),
  );
}

/// Chèn [block] thành một dòng riêng tại con trỏ (ảnh phải đứng riêng dòng).
TextEditingValue _insertBlock(TextEditingValue value, String block) {
  final selection = _selection(value);
  final before = selection.textBefore(value.text);
  final after = selection.textAfter(value.text);
  final inserted =
      '${before.isEmpty || before.endsWith('\n') ? '' : '\n'}$block'
      '${after.startsWith('\n') ? '' : '\n'}';
  return TextEditingValue(
    text: before + inserted + after,
    selection: TextSelection.collapsed(offset: before.length + inserted.length),
  );
}
