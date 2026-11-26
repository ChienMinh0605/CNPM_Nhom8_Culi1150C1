import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api_client.dart';
import '../../core/pick_files.dart';
import '../../core/theme.dart';
import 'settings_section.dart';

const maxImageBytes = 10 * 1024 * 1024;

/// Cùng quy tắc với máy chủ (JPG, PNG, WEBP, ≤ 10 MB) để báo ngay khi chọn
/// file. Máy chủ vẫn kiểm lại theo nội dung file.
String? checkImageFile(PickedFile file) {
  final dot = file.name.lastIndexOf('.');
  final ext = dot < 0 ? '' : file.name.substring(dot + 1).toLowerCase();
  if (!const {'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
    return '${file.name}: chỉ nhận ảnh JPG, PNG hoặc WEBP';
  }
  if (file.bytes.length > maxImageBytes) {
    return '${file.name}: lớn hơn 10 MB';
  }
  return null;
}

/// Ảnh tải qua [ApiClient] kèm token, vì ảnh Nội bộ không mở được bằng
/// đường dẫn trần như Image.network.
class AuthImage extends StatefulWidget {
  const AuthImage({
    super.key,
    required this.api,
    required this.path,
    required this.width,
    required this.height,
  });

  final ApiClient api;
  final String path;
  final double width;
  final double height;

  @override
  State<AuthImage> createState() => _AuthImageState();
}

class _AuthImageState extends State<AuthImage> {
  late Future<Uint8List> _bytes = widget.api.getBytes(widget.path);

  @override
  void didUpdateWidget(AuthImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _bytes = widget.api.getBytes(widget.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.image_outlined,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: FutureBuilder<Uint8List>(
        future: _bytes,
        builder: (context, snapshot) => snapshot.hasData
            ? Image.memory(
                snapshot.data!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => placeholder,
              )
            : placeholder,
      ),
    );
  }
}

/// Khu ảnh và video trong hồ sơ hiện vật (US06). Chỉ Chuyên viên sưu tập
/// thêm, sửa, xóa, sắp thứ tự; vai trò khác chỉ xem.
class MediaSection extends StatefulWidget {
  const MediaSection({
    super.key,
    required this.api,
    required this.artifact,
    required this.canEdit,
    required this.pickFiles,
    required this.onChanged,
  });

  final ApiClient api;
  final Item artifact;
  final bool canEdit;
  final PickFiles pickFiles;

  /// Tải lại hồ sơ sau mỗi thay đổi (trạng thái có thể đã về Nháp).
  final VoidCallback onChanged;

  @override
  State<MediaSection> createState() => _MediaSectionState();
}

class _MediaSectionState extends State<MediaSection> {
  bool _busy = false;
  String? _error;

  String get _base => '/api/v1/artifacts/${widget.artifact['id']}';
  List<Item> get _media => (widget.artifact['media'] as List).cast<Item>();

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      widget.onChanged();
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _upload() async {
    final files = await widget.pickFiles(multiple: true);
    if (files.isEmpty) return;
    final errors = [for (final file in files) ?checkImageFile(file)];
    if (errors.isNotEmpty) {
      // Như máy chủ: có một file sai thì không tải file nào.
      setState(() => _error = 'Chưa tải ảnh nào lên.\n${errors.join('\n')}');
      return;
    }
    await _run(
      () => widget.api.sendMultipart('POST', '$_base/media', 'files', files),
    );
  }

  Future<void> _order(List<Item> media, Object? coverId) => _run(
    () => widget.api.send('PUT', '$_base/media-order', {
      'ids': [for (final item in media) item['id']],
      'coverId': coverId,
    }),
  );

  Object? get _coverId =>
      _media.where((item) => item['isCover'] == true).firstOrNull?['id'];

  void _move(int index, int delta) {
    final media = [..._media];
    final item = media.removeAt(index);
    media.insert(index + delta, item);
    _order(media, _coverId);
  }

  Future<void> _addVideo() async {
    final url = TextEditingController();
    final title = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => FormDialog(
        title: 'Thêm video YouTube',
        fields: [
          TextFormField(
            controller: url,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Đường dẫn YouTube',
              hintText: 'https://www.youtube.com/watch?v=…',
            ),
            validator: requiredText,
          ),
          TextFormField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Tiêu đề'),
          ),
        ],
        onSubmit: () => widget.api.send('POST', '$_base/videos', {
          'url': url.text.trim(),
          'title': title.text.trim(),
        }),
      ),
    );
    if (saved == true) widget.onChanged();
  }

  Future<void> _edit(Item item) async {
    final title = TextEditingController(text: item['title'] as String? ?? '');
    final source = TextEditingController(text: item['source'] as String? ?? '');
    final license = TextEditingController(
      text: item['license'] as String? ?? '',
    );
    var visibility = item['visibility'] as String;
    // NFR13: chỉ bắt buộc khi để Công khai.
    String? requiredIfPublic(String? value, String message) =>
        visibility == 'PUBLIC' && (value ?? '').trim().isEmpty ? message : null;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => FormDialog(
        title: item['type'] == 'VIDEO' ? 'Sửa video' : 'Sửa ảnh',
        fields: [
          TextFormField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Tiêu đề'),
          ),
          DropdownButtonFormField<String>(
            initialValue: visibility,
            decoration: const InputDecoration(labelText: 'Chế độ'),
            items: const [
              DropdownMenuItem(value: 'INTERNAL', child: Text('Nội bộ')),
              DropdownMenuItem(value: 'PUBLIC', child: Text('Công khai')),
            ],
            onChanged: (value) => visibility = value!,
          ),
          TextFormField(
            controller: source,
            decoration: const InputDecoration(labelText: 'Nguồn'),
            validator: (value) =>
                requiredIfPublic(value, 'Ảnh công khai phải ghi nguồn'),
          ),
          TextFormField(
            controller: license,
            decoration: const InputDecoration(labelText: 'Giấy phép'),
            validator: (value) =>
                requiredIfPublic(value, 'Ảnh công khai phải ghi giấy phép'),
          ),
        ],
        onSubmit: () => widget.api.send('PUT', '/api/v1/media/${item['id']}', {
          'title': title.text.trim(),
          'source': source.text.trim(),
          'license': license.text.trim(),
          'visibility': visibility,
        }),
      ),
    );
    if (saved == true) widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = _media;
    final status = widget.artifact['status'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Ảnh và video', style: theme.textTheme.titleMedium),
                if (widget.canEdit) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _upload,
                    icon: const Icon(Icons.upload_outlined, size: 18),
                    label: const Text('Tải ảnh lên'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _addVideo,
                    icon: const Icon(Icons.smart_display_outlined, size: 18),
                    label: const Text('Thêm video YouTube'),
                  ),
                ],
              ],
            ),
            if (widget.canEdit) ...[
              const SizedBox(height: 8),
              Text(
                'Ảnh JPG, PNG hoặc WEBP, tối đa 10 MB mỗi ảnh, chọn được nhiều '
                'ảnh một lần. Ảnh mới ở chế độ Nội bộ; ảnh Công khai phải ghi '
                'nguồn và giấy phép.'
                '${status == 'PUBLISHED' || status == 'UNPUBLISHED' ? ' Mọi thay đổi ở đây đưa hồ sơ về Nháp.' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            if (media.isEmpty)
              Text(
                'Chưa có ảnh hoặc video.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (index, item) in media.indexed)
                    _MediaCard(
                      key: ValueKey(item['id']),
                      api: widget.api,
                      item: item,
                      actions: !widget.canEdit
                          ? const []
                          : [
                              if (item['type'] == 'IMAGE')
                                _action(
                                  item['isCover'] == true
                                      ? Icons.star
                                      : Icons.star_outline,
                                  'Chọn làm ảnh đại diện',
                                  item['isCover'] == true
                                      ? null
                                      : () => _order(media, item['id']),
                                ),
                              _action(
                                Icons.arrow_back,
                                'Lên trước',
                                index == 0 ? null : () => _move(index, -1),
                              ),
                              _action(
                                Icons.arrow_forward,
                                'Xuống sau',
                                index == media.length - 1
                                    ? null
                                    : () => _move(index, 1),
                              ),
                              _action(
                                Icons.edit_outlined,
                                'Sửa',
                                () => _edit(item),
                              ),
                              _action(
                                Icons.delete_outline,
                                'Xóa',
                                () => confirmDelete(
                                  context,
                                  api: widget.api,
                                  path: '/api/v1/media/${item['id']}',
                                  title: item['type'] == 'VIDEO'
                                      ? 'Xóa video này?'
                                      : 'Xóa ảnh này?',
                                  message: 'Không khôi phục lại được.',
                                  onDone: widget.onChanged,
                                ),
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

  Widget _action(IconData icon, String tooltip, VoidCallback? onPressed) =>
      IconButton(
        icon: Icon(icon, size: 20),
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: _busy ? null : onPressed,
      );
}

class _MediaCard extends StatelessWidget {
  const _MediaCard({
    super.key,
    required this.api,
    required this.item,
    required this.actions,
  });

  static const _width = 184.0;

  final ApiClient api;
  final Item item;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final video = item['type'] == 'VIDEO';
    final title = item['title'] as String? ?? '';
    final source = item['source'] as String? ?? '';
    final youtube = Uri.https('www.youtube.com', '/watch', {
      'v': '${item['youtubeId']}',
    });
    return SizedBox(
      width: _width,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (video)
              InkWell(
                onTap: () => launchUrl(youtube),
                child: Container(
                  width: _width,
                  height: 120,
                  color: dcsvNavy,
                  child: const Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              )
            else
              AuthImage(
                api: api,
                path: '/api/v1/media/${item['id']}/file',
                width: _width,
                height: 120,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      StatusBadge(
                        label: item['visibility'] == 'PUBLIC'
                            ? 'Công khai'
                            : 'Nội bộ',
                        active: item['visibility'] == 'PUBLIC',
                      ),
                      if (item['isCover'] == true)
                        const StatusBadge(label: 'Đại diện', active: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title.isNotEmpty
                        ? title
                        : (video ? 'Video YouTube' : 'Chưa có tiêu đề'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (source.isNotEmpty)
                    Text(
                      'Nguồn: $source',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (video)
                    TextButton.icon(
                      onPressed: () => launchUrl(youtube),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Mở trên YouTube'),
                    ),
                ],
              ),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Wrap(children: actions),
              )
            else
              const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
