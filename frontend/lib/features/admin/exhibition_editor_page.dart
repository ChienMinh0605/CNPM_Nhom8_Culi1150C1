import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/pick_files.dart';
import '../portal/exhibition_public_view.dart';
import 'admin_shell.dart';
import 'artifact_media.dart';
import 'artifacts_page.dart';
import 'content_editor_page.dart';
import 'settings_section.dart';

const maxTitleChars = 200;
const maxCaptionChars = 2000;
const maxExhibitionItems = 100;

/// Ngày gửi máy chủ: YYYY-MM-DD.
String _ymd(DateTime date) => date.toIso8601String().substring(0, 10);

/// Một hiện vật trong triển lãm: thông tin để hiển thị và ô lời dẫn.
class _Entry {
  _Entry(this.info) : caption = TextEditingController(text: info['caption']);

  Item info;
  final TextEditingController caption;
}

/// US11 – Biên tập viên tạo và soạn triển lãm (FR25–FR27): thông tin, ảnh
/// bìa, danh sách hiện vật kèm lời dẫn, lưu nháp và gửi duyệt (FR19, FR20).
class ExhibitionEditorPage extends StatefulWidget {
  const ExhibitionEditorPage({
    super.key,
    this.id,
    this.api,
    this.pickFiles = pickImages,
  });

  /// Null: tạo triển lãm mới.
  final int? id;
  final ApiClient? api;
  final PickFiles pickFiles;

  @override
  State<ExhibitionEditorPage> createState() => _ExhibitionEditorPageState();
}

class _ExhibitionEditorPageState extends State<ExhibitionEditorPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  final _formKey = GlobalKey<FormState>();
  final _startKey = GlobalKey<FormFieldState<String>>();
  final _endKey = GlobalKey<FormFieldState<String>>();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _description = TextEditingController();
  final _startText = TextEditingController();
  final _endText = TextEditingController();
  final _items = <_Entry>[];
  DateTime? _start;
  DateTime? _end;
  Item? _exhibition;
  late Future<void> _loading = _load();
  bool _preview = false;
  bool _busy = false;
  String? _error;

  /// Tăng sau mỗi lần đổi ảnh bìa để ảnh được tải lại.
  int _coverVersion = 0;

  String get _path => '/api/v1/exhibitions/${_exhibition!['id']}';

  Future<void> _load() async {
    if (widget.id == null) return;
    final exhibition = await _api.getJson('/api/v1/exhibitions/${widget.id}');
    _exhibition = exhibition;
    _title.text = exhibition['title'] as String? ?? '';
    _summary.text = exhibition['summary'] as String? ?? '';
    _description.text = exhibition['description'] as String? ?? '';
    _setDate(true, DateTime.parse(exhibition['startDate'] as String));
    _setDate(false, DateTime.parse(exhibition['endDate'] as String));
    for (final entry in _items) {
      entry.caption.dispose();
    }
    _items
      ..clear()
      ..addAll([
        for (final item in exhibition['items'] as List) _Entry(item as Item),
      ]);
  }

  /// Sau khi lưu: giữ nguyên các ô đang soạn, chỉ cập nhật trạng thái.
  void _apply(Item exhibition) {
    _exhibition = exhibition;
    final infos = {
      for (final item in exhibition['items'] as List? ?? const [])
        (item as Item)['artifactId']: item,
    };
    for (final entry in _items) {
      entry.info = infos[entry.info['artifactId']] ?? entry.info;
    }
  }

  void _setDate(bool start, DateTime date) {
    if (start) {
      _start = date;
      _startText.text = formatDate(date);
    } else {
      _end = date;
      _endText.text = formatDate(date);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _title,
      _summary,
      _description,
      _startText,
      _endText,
      for (final entry in _items) entry.caption,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _locked => _exhibition?['status'] == 'PENDING';

  String? _checkLength(String? value, int max, String name) {
    // Máy chủ đếm theo code point, không theo chữ hiển thị.
    final count = (value ?? '').trim().runes.length;
    return count > max ? '$name tối đa $max ký tự (đang có $count)' : null;
  }

  Future<void> _pickDate(bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          (start ? _start : _end) ??
          _start ??
          DateUtils.dateOnly(DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: start ? 'Chọn ngày bắt đầu' : 'Chọn ngày kết thúc',
    );
    if (picked == null) return;
    setState(() => _setDate(start, picked));
    // Kiểm ngay cả hai ngày để lỗi hiện cạnh trường (NFR10).
    _startKey.currentState?.validate();
    if (_end != null) _endKey.currentState?.validate();
  }

  /// Đã xuất bản hoặc Đã gỡ thì lưu sẽ về Nháp: hỏi trước (FR20).
  Future<bool> _confirmBackToDraft() async {
    final status = _exhibition?['status'];
    if (status != 'PUBLISHED' && status != 'UNPUBLISHED') return true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lưu thay đổi?'),
        content: Text(
          'Triển lãm đang ở trạng thái «${artifactStatusLabels[status]}». '
          'Sau khi lưu, triển lãm về Nháp và tạm ẩn khỏi cổng công khai cho '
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
    return confirmed == true;
  }

  Future<void> _save({bool submit = false}) async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _preview = false);
      return;
    }
    if (!await _confirmBackToDraft() || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.maybeOf(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final body = {
        'title': _title.text.trim(),
        'summary': _summary.text.trim(),
        'description': _description.text.trim(),
        'startDate': _ymd(_start!),
        'endDate': _ymd(_end!),
        'items': [
          for (final entry in _items)
            {
              'artifactId': entry.info['artifactId'],
              'caption': entry.caption.text.trim(),
            },
        ],
      };
      _apply(
        _exhibition == null
            ? await _api.send('POST', '/api/v1/exhibitions', body)
            : await _api.send('PUT', _path, body),
      );
      // Gửi duyệt cũng lưu trước, để Quản lý duyệt đúng bản đang thấy.
      if (submit) {
        await _api.send(
          'POST',
          '/api/v1/contents/exhibition/${_exhibition!['id']}/submit',
        );
        _apply(await _api.getJson(_path));
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            submit ? 'Đã gửi duyệt, chờ Quản lý duyệt' : 'Đã lưu triển lãm',
          ),
        ),
      );
      // Lưu lần đầu xong thì sang đường dẫn có id, lần sau là sửa (PUT).
      if (widget.id == null) {
        router?.go('/quan-tri/trien-lam/${_exhibition!['id']}');
      }
    } catch (error) {
      _error = errorText(error);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _uploadCover() async {
    final files = await widget.pickFiles();
    if (files.isEmpty || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final invalid = checkImageFile(files.first);
    if (invalid != null) {
      messenger.showSnackBar(SnackBar(content: Text(invalid)));
      return;
    }
    if (!await _confirmBackToDraft() || !mounted) return;
    setState(() => _busy = true);
    try {
      _apply(
        await _api.sendMultipart('PUT', '$_path/cover', 'file', [files.first]),
      );
      _coverVersion++;
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã cập nhật ảnh bìa')),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(error))));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _addArtifacts() async {
    final picked = await showDialog<List<Item>>(
      context: context,
      builder: (context) => _ArtifactPicker(
        api: _api,
        chosen: {for (final entry in _items) entry.info['artifactId'] as int},
        room: maxExhibitionItems - _items.length,
      ),
    );
    if (picked == null || picked.isEmpty) return;
    setState(() {
      _items.addAll([
        for (final artifact in picked)
          _Entry({
            'artifactId': artifact['id'],
            'caption': '',
            for (final key in const [
              'code',
              'name',
              'zoneName',
              'dating',
              'status',
              'coverMediaId',
            ])
              key: artifact[key],
          }),
      ]);
    });
  }

  void _move(int index, int offset) =>
      setState(() => _items.insert(index + offset, _items.removeAt(index)));

  void _remove(int index) {
    final entry = _items[index];
    setState(() => _items.removeAt(index));
    // Ô lời dẫn còn gắn với controller đến hết khung hình này.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => entry.caption.dispose(),
    );
  }

  Widget _cover(double width, double height) => AuthImage(
    key: ValueKey(_coverVersion),
    api: _api,
    path: '$_path/cover',
    width: width,
    height: height,
  );

  /// Bản xem trước theo những gì đang soạn, chưa cần lưu (FR22).
  Item _draft() {
    final today = DateUtils.dateOnly(DateTime.now());
    return {
      ...?_exhibition,
      'title': _title.text.trim(),
      'summary': _summary.text.trim(),
      'description': _description.text,
      'startDate': _start == null ? null : _ymd(_start!),
      'endDate': _end == null ? null : _ymd(_end!),
      'phase': _start == null || _end == null
          ? null
          : today.isBefore(_start!)
          ? 'UPCOMING'
          : today.isAfter(_end!)
          ? 'PAST'
          : 'CURRENT',
      'items': [
        for (final entry in _items)
          {...entry.info, 'caption': entry.caption.text.trim()},
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return AdminShell(
      title: widget.id == null ? 'Tạo triển lãm' : 'Biên tập triển lãm',
      path: '/quan-tri/trien-lam',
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
          final status = _exhibition?['status'] as String?;
          final rejectReason = _exhibition?['rejectReason'] as String?;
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
                          GoRouter.maybeOf(context)?.go('/quan-tri/trien-lam'),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Danh sách triển lãm'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      artifactStatusBadge(status ?? 'DRAFT'),
                      SegmentedButton<bool>(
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
                    ],
                  ),
                  if (rejectReason != null) ...[
                    const SizedBox(height: 16),
                    noticeBox(
                      context,
                      'Quản lý đã từ chối: $rejectReason',
                      error: true,
                      icon: Icons.error_outline,
                    ),
                  ],
                  if (_locked) ...[
                    const SizedBox(height: 16),
                    noticeBox(
                      context,
                      'Triển lãm đang chờ Quản lý duyệt nên chưa sửa được. Khi '
                      'được duyệt hoặc bị từ chối, bạn mới sửa tiếp.',
                      icon: Icons.lock_outline,
                    ),
                  ] else if (status == 'PUBLISHED' ||
                      status == 'UNPUBLISHED') ...[
                    const SizedBox(height: 16),
                    noticeBox(
                      context,
                      'Triển lãm đang ở trạng thái '
                      '«${artifactStatusLabels[status]}». Lưu thay đổi (kể cả '
                      'đổi ảnh bìa) sẽ đưa về Nháp và tạm ẩn khỏi cổng công '
                      'khai cho đến khi Quản lý duyệt lại.',
                    ),
                  ],
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    // Giữ ô nhập trong Form khi xem trước để Lưu vẫn kiểm lỗi.
                    child: Offstage(offstage: _preview, child: _form(context)),
                  ),
                  if (_preview)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: ExhibitionPublicView(
                          exhibition: _draft(),
                          imageBuilder: authImageBuilder(_api),
                          coverBuilder: _cover,
                        ),
                      ),
                    ),
                  if (!_locked) ..._actions(context),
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
    final canEdit = !_locked;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final dateWidth = narrow ? double.infinity : 240.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Thông tin triển lãm', style: theme.textTheme.titleMedium),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _title,
                  readOnly: !canEdit,
                  maxLength: maxTitleChars,
                  decoration: const InputDecoration(
                    labelText: 'Tên triển lãm *',
                  ),
                  validator: (value) =>
                      requiredText(value) ??
                      _checkLength(value, maxTitleChars, 'Tên triển lãm'),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final (start, key, controller, label) in [
                      (true, _startKey, _startText, 'Ngày bắt đầu *'),
                      (false, _endKey, _endText, 'Ngày kết thúc *'),
                    ])
                      SizedBox(
                        width: dateWidth,
                        child: TextFormField(
                          key: key,
                          controller: controller,
                          readOnly: true,
                          onTap: canEdit ? () => _pickDate(start) : null,
                          decoration: InputDecoration(
                            labelText: label,
                            hintText: 'dd/mm/yyyy',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                            ),
                            errorMaxLines: 2,
                          ),
                          validator: (_) => start ? _checkStart() : _checkEnd(),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _summary,
                  readOnly: !canEdit,
                  maxLength: maxSummaryChars,
                  minLines: 2,
                  maxLines: null,
                  decoration: const InputDecoration(
                    labelText: 'Giới thiệu ngắn',
                    alignLabelWithHint: true,
                    helperText: 'Một hai câu hiện ở danh sách triển lãm',
                  ),
                  validator: (value) =>
                      _checkLength(value, maxSummaryChars, 'Giới thiệu ngắn'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  readOnly: !canEdit,
                  maxLength: maxDescriptionChars,
                  minLines: 10,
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
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _coverCard(context, canEdit),
        const SizedBox(height: 16),
        _itemsCard(context, canEdit),
      ],
    );
  }

  String? _checkStart() => _start == null ? 'Chọn ngày bắt đầu' : null;

  String? _checkEnd() {
    if (_end == null) return 'Chọn ngày kết thúc';
    if (_start != null && !_end!.isAfter(_start!)) {
      return 'Ngày kết thúc phải sau ngày bắt đầu';
    }
    return null;
  }

  Widget _coverCard(BuildContext context, bool canEdit) {
    final theme = Theme.of(context);
    final hasCover = _exhibition?['hasCover'] == true;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ảnh bìa', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_exhibition == null)
              Text(
                'Lưu triển lãm lần đầu rồi mới tải ảnh bìa được.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              )
            else ...[
              if (hasCover)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _cover(240, 135),
                )
              else
                Text(
                  'Chưa có ảnh bìa. Cần ảnh bìa trước khi gửi duyệt.',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              if (canEdit) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _uploadCover,
                  icon: const Icon(Icons.upload_outlined, size: 18),
                  label: Text(hasCover ? 'Đổi ảnh bìa' : 'Tải ảnh bìa'),
                ),
                const SizedBox(height: 4),
                Text(
                  'JPG, PNG hoặc WEBP, tối đa 10 MB.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemsCard(BuildContext context, bool canEdit) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hiện vật trưng bày (${_items.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Thứ tự ở đây là thứ tự khách xem. Chỉ chọn được hiện vật Đã '
              'xuất bản, tối đa $maxExhibitionItems hiện vật.',
              style: TextStyle(color: muted),
            ),
            for (final (index, entry) in _items.indexed) ...[
              const SizedBox(height: 12),
              _itemTile(context, index, entry, canEdit),
            ],
            if (canEdit) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _items.length >= maxExhibitionItems
                      ? null
                      : _addArtifacts,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm hiện vật'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemTile(
    BuildContext context,
    int index,
    _Entry entry,
    bool canEdit,
  ) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final info = entry.info;
    final cover = info['coverMediaId'];
    return Container(
      key: ValueKey(info['artifactId']),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: cover is int
                    ? authImageBuilder(_api)({'id': cover}, 64, 48)
                    : Container(
                        width: 64,
                        height: 48,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.image_outlined, color: muted),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}. ${info['name'] ?? ''}',
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      [
                        info['code'],
                        info['zoneName'],
                        info['dating'],
                      ].where((v) => '${v ?? ''}'.isNotEmpty).join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (info['status'] != 'PUBLISHED') ...[
            const SizedBox(height: 8),
            noticeBox(
              context,
              'Hiện vật này không còn Đã xuất bản nên cổng công khai đang tự '
              'ẩn nó. Bỏ hiện vật khỏi triển lãm thì mới lưu được.',
              error: true,
              icon: Icons.warning_amber_outlined,
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: entry.caption,
            readOnly: !canEdit,
            maxLength: maxCaptionChars,
            minLines: 2,
            maxLines: null,
            decoration: const InputDecoration(
              labelText: 'Lời dẫn',
              alignLabelWithHint: true,
              helperText: 'Hiện dưới hiện vật trong triển lãm',
            ),
            validator: (value) =>
                _checkLength(value, maxCaptionChars, 'Lời dẫn'),
          ),
          if (canEdit)
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: 'Lên trên',
                  onPressed: index == 0 ? null : () => _move(index, -1),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_downward),
                  tooltip: 'Xuống dưới',
                  onPressed: index == _items.length - 1
                      ? null
                      : () => _move(index, 1),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Bỏ khỏi triển lãm',
                  color: theme.colorScheme.error,
                  onPressed: () => _remove(index),
                ),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final theme = Theme.of(context);
    final status = _exhibition?['status'];
    return [
      if (_error != null) ...[
        const SizedBox(height: 16),
        noticeBox(context, _error!, error: true, icon: Icons.error_outline),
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
          if (status == null || status == 'DRAFT')
            OutlinedButton(
              onPressed: _busy ? null : () => _save(submit: true),
              child: const Text('Gửi duyệt'),
            ),
          if (status == 'DRAFT')
            TextButton(
              onPressed: _busy
                  ? null
                  : () => confirmDelete(
                      context,
                      api: _api,
                      path: _path,
                      title: 'Xóa triển lãm?',
                      message:
                          'Triển lãm «${_title.text.trim()}» sẽ bị xóa hẳn, '
                          'không khôi phục được.',
                      onDone: () =>
                          GoRouter.maybeOf(context)?.go('/quan-tri/trien-lam'),
                    ),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              child: const Text('Xóa'),
            ),
        ],
      ),
    ];
  }
}

/// Hộp chọn hiện vật Đã xuất bản để thêm vào triển lãm: tìm theo tên, lọc
/// theo khu, chọn nhiều. Hiện vật đã có trong triển lãm thì không chọn lại.
class _ArtifactPicker extends StatefulWidget {
  const _ArtifactPicker({
    required this.api,
    required this.chosen,
    required this.room,
  });

  final ApiClient api;
  final Set<int> chosen;

  /// Số hiện vật còn thêm được.
  final int room;

  @override
  State<_ArtifactPicker> createState() => _ArtifactPickerState();
}

class _ArtifactPickerState extends State<_ArtifactPicker> {
  late final Future<List<Item>> _zones = loadZones(widget.api);
  final _query = TextEditingController();
  int? _zoneId;
  late Future<Item> _result = _load();
  final _picked = <int, Item>{};

  // shortcut: chỉ lấy 50 kết quả đầu, không phân trang; nhiều hơn thì tìm
  // hoặc lọc khu để thu hẹp.
  Future<Item> _load() => widget.api.getJson(
    Uri(
      path: '/api/v1/artifacts',
      queryParameters: {
        'status': 'PUBLISHED',
        if (_query.text.trim().isNotEmpty) 'q': _query.text.trim(),
        if (_zoneId != null) 'zoneId': '$_zoneId',
        'pageSize': '50',
      },
    ).toString(),
  );

  void _search() => setState(() {
    _result = _load();
  });

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AlertDialog(
      title: const Text('Thêm hiện vật'),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
        width: 560,
        height: 480,
        child: Column(
          children: [
            TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Tìm theo mã hoặc tên',
                isDense: true,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Tìm',
                  onPressed: _search,
                ),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<Item>>(
              future: _zones,
              builder: (context, snapshot) => DropdownButtonFormField<int?>(
                initialValue: _zoneId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Khu trưng bày',
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Tất cả khu'),
                  ),
                  for (final zone in snapshot.data ?? <Item>[])
                    DropdownMenuItem(
                      value: zone['id'] as int,
                      child: Text(zone['name'] as String),
                    ),
                ],
                onChanged: (value) {
                  _zoneId = value;
                  _search();
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<Item>(
                future: _result,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(errorText(snapshot.error!)));
                  }
                  final items = (snapshot.data!['items'] as List).cast<Item>();
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        'Không có hiện vật Đã xuất bản nào khớp.',
                        style: TextStyle(color: muted),
                      ),
                    );
                  }
                  return ListView(
                    children: [
                      for (final artifact in items) _row(context, artifact),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _picked.isEmpty
              ? null
              : () => Navigator.of(context).pop(_picked.values.toList()),
          child: Text('Thêm (${_picked.length})'),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, Item artifact) {
    final theme = Theme.of(context);
    final id = artifact['id'] as int;
    final already = widget.chosen.contains(id);
    final picked = _picked.containsKey(id);
    final full = !picked && _picked.length >= widget.room;
    final cover = artifact['coverMediaId'];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: !already && !full,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: cover is int
            ? authImageBuilder(widget.api)({'id': cover}, 56, 42)
            : Container(
                width: 56,
                height: 42,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.image_outlined),
              ),
      ),
      title: Text(artifact['name'] as String? ?? ''),
      subtitle: Text(
        [
          artifact['code'],
          artifact['zoneName'],
          artifact['dating'],
        ].where((v) => '${v ?? ''}'.isNotEmpty).join(' · '),
      ),
      trailing: already
          ? const Text('Đã có')
          : Checkbox(
              value: picked,
              onChanged: full ? null : (_) => _toggle(artifact),
            ),
      onTap: () => _toggle(artifact),
    );
  }

  void _toggle(Item artifact) => setState(() {
    final id = artifact['id'] as int;
    if (_picked.remove(id) == null) _picked[id] = artifact;
  });
}
