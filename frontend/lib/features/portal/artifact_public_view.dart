import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/portal_theme.dart';

/// Dựng một ảnh từ bản ghi media. Quản trị dùng AuthImage (kèm token), cổng
/// công khai dùng đường dẫn công khai.
typedef MediaImageBuilder = Widget Function(
  Map<String, dynamic> media,
  double width,
  double height,
);

/// Ảnh Công khai của hiện vật: chỉ những ảnh này được hiện ra ngoài.
List<Map<String, dynamic>> publicImages(Map<String, dynamic> artifact) => [
  for (final media in (artifact['media'] as List? ?? const []))
    if (media['type'] == 'IMAGE' && media['visibility'] == 'PUBLIC')
      media as Map<String, dynamic>,
];

/// Video YouTube Công khai của hiện vật.
List<Map<String, dynamic>> publicVideos(Map<String, dynamic> artifact) => [
  for (final media in (artifact['media'] as List? ?? const []))
    if (media['type'] == 'VIDEO' &&
        media['visibility'] == 'PUBLIC' &&
        '${media['youtubeId'] ?? ''}'.isNotEmpty)
      media as Map<String, dynamic>,
];

/// Bản thuyết minh Công khai của hiện vật (US25), null nếu chưa có.
Map<String, dynamic>? publicNarration(Map<String, dynamic> artifact) {
  for (final media in (artifact['media'] as List? ?? const [])) {
    if (media['type'] == 'AUDIO' && media['visibility'] == 'PUBLIC') {
      return media as Map<String, dynamic>;
    }
  }
  return null;
}

String _credit(Map<String, dynamic> media) =>
    'Nguồn: ${media['source'] ?? ''} · Giấy phép: ${media['license'] ?? ''}';

void _zoom(
  BuildContext context,
  List<Map<String, dynamic>> images,
  int index,
  MediaImageBuilder imageBuilder,
) => showDialog<void>(
  context: context,
  builder: (context) =>
      _ImageViewer(images: images, initial: index, imageBuilder: imageBuilder),
);

/// Trang hiện vật như khách thấy (FR22), xếp liền một cột: dùng cho bản xem trước
/// trong quản trị. Cổng công khai đặt [ArtifactStage] trên nền then và
/// [ArtifactStory] trên nền giấy.
class ArtifactPublicView extends StatelessWidget {
  const ArtifactPublicView({
    super.key,
    required this.artifact,
    required this.imageBuilder,
    required this.audioBuilder,
    this.fullImageBuilder,
  });

  final Map<String, dynamic> artifact;
  final MediaImageBuilder imageBuilder;

  /// Trình phát bản thuyết minh; quản trị tải file kèm token.
  final Widget Function(Map<String, dynamic> media) audioBuilder;

  /// Ảnh giữ trọn tỉ lệ; mặc định dùng [imageBuilder].
  final MediaImageBuilder? fullImageBuilder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ArtifactStage(
        artifact: artifact,
        imageBuilder: fullImageBuilder ?? imageBuilder,
        audioBuilder: audioBuilder,
      ),
      const SizedBox(height: 32),
      ArtifactStory(
        artifact: artifact,
        imageBuilder: imageBuilder,
        fullImageBuilder: fullImageBuilder,
      ),
    ],
  );
}

/// Phần đầu trang hiện vật: ảnh lớn giữ trọn hiện vật, tên, tóm tắt, thuyết minh và
/// nhãn thông tin. Chỉ dùng các trường công khai.
class ArtifactStage extends StatelessWidget {
  const ArtifactStage({
    super.key,
    required this.artifact,
    required this.imageBuilder,
    required this.audioBuilder,
  });

  final Map<String, dynamic> artifact;
  final MediaImageBuilder imageBuilder;
  final Widget Function(Map<String, dynamic> media) audioBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final images = publicImages(artifact);
    final narration = publicNarration(artifact);
    final summary = artifact['summary'] as String? ?? '';
    final cover = max(0, images.indexWhere((m) => m['isCover'] == true));
    final facts = [
      ('Khu trưng bày', artifact['zoneName']),
      ('Niên đại', artifact['dating']),
      ('Chất liệu', artifact['material']),
      ('Kích thước', artifact['dimensions']),
      ('Nơi phát hiện', artifact['discoveryPlace']),
      ('Mã', artifact['code']),
    ].where((fact) => '${fact.$2 ?? ''}'.isNotEmpty);

    Widget picture(double width, double height) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: 'Phóng to',
          child: InkWell(
            onTap: () => _zoom(context, images, cover, imageBuilder),
            child: imageBuilder(images[cover], width, height),
          ),
        ),
        const SizedBox(height: 10),
        if ('${images[cover]['title'] ?? ''}'.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${images[cover]['title']}',
              style: TextStyle(color: scheme.onSurface),
            ),
          ),
        Text(
          _credit(images[cover]),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        if (images.length > 1)
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () => _zoom(context, images, cover, imageBuilder),
            child: Text('Xem ảnh (1/${images.length})'),
          ),
      ],
    );

    Widget label(bool large) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            artifact['name'] as String? ?? '',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: scheme.onSurface,
              fontSize: large ? 46 : 32,
              height: 1.15,
            ),
          ),
        ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            summary,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurface,
              fontSize: 17,
              height: 1.6,
            ),
          ),
        ],
        if (narration != null) ...[
          const SizedBox(height: 24),
          _Narration(media: narration, player: audioBuilder(narration)),
        ],
        const SizedBox(height: 24),
        for (final (name, value) in facts)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    name,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
                Expanded(
                  child: Text(
                    '$value',
                    style: TextStyle(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < 860) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (images.isNotEmpty) ...[
                picture(width, min(width * 1.1, 520)),
                const SizedBox(height: 24),
              ],
              label(false),
            ],
          );
        }
        final photo = (width - 56) * 0.56;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty) ...[
              SizedBox(
                width: photo,
                child: picture(
                  photo,
                  // Vừa một màn hình để thấy trọn hiện vật, không phải cuộn.
                  (MediaQuery.sizeOf(context).height - 200).clamp(420.0, 760.0),
                ),
              ),
              const SizedBox(width: 56),
            ],
            Expanded(child: label(width > 1100)),
          ],
        );
      },
    );
  }
}

/// Câu chuyện của hiện vật: bài giới thiệu, thư viện ảnh và video.
class ArtifactStory extends StatelessWidget {
  const ArtifactStory({
    super.key,
    required this.artifact,
    required this.imageBuilder,
    this.fullImageBuilder,
  });

  final Map<String, dynamic> artifact;
  final MediaImageBuilder imageBuilder;
  final MediaImageBuilder? fullImageBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final images = publicImages(artifact);
    final videos = publicVideos(artifact);
    final description = artifact['publicDescription'] as String? ?? '';
    void zoom(int index) =>
        _zoom(context, images, index, fullImageBuilder ?? imageBuilder);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (description.trim().isEmpty)
          Text('Chưa có bài giới thiệu.', style: TextStyle(color: muted))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 17, height: 1.75),
              child: MarkdownView(
                source: description,
                images: {for (final media in images) media['id'] as int: media},
                imageBuilder: imageBuilder,
                onOpenImage: (media) => zoom(images.indexOf(media)),
              ),
            ),
          ),
        if (images.length > 1) ...[
          const SizedBox(height: 56),
          Text(
            'Thư viện hình ảnh (${images.length})',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            children: [
              for (final (index, media) in images.indexed)
                SizedBox(
                  width: 320,
                  child: InkWell(
                    onTap: () => zoom(index),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        imageBuilder(media, 320, 214),
                        const SizedBox(height: 10),
                        if ('${media['title'] ?? ''}'.isNotEmpty)
                          Text('${media['title']}'),
                        Text(
                          _credit(media),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (videos.isNotEmpty) ...[
          const SizedBox(height: 56),
          Text('Video', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 20),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            children: [for (final video in videos) _VideoCard(video)],
          ),
        ],
      ],
    );
  }
}

/// Phần nghe thuyết minh, đặt ngay dưới tóm tắt để khách thấy khi vừa mở trang.
class _Narration extends StatelessWidget {
  const _Narration({required this.media, required this.player});

  final Map<String, dynamic> media;
  final Widget player;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nghe thuyết minh',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        player,
        const SizedBox(height: 6),
        Text(
          _credit(media),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Video YouTube (không tải ảnh thu nhỏ ngoài để tránh lỗi CORS trên web), bấm mở
/// video ở tab mới.
class _VideoCard extends StatelessWidget {
  const _VideoCard(this.video);

  final Map<String, dynamic> video;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = '${video['title'] ?? ''}';
    return SizedBox(
      width: 420,
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          onTap: () => launchUrl(
            Uri.https('www.youtube.com', '/watch', {'v': video['youtubeId']}),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.play_circle_outline,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.isEmpty ? 'Video YouTube' : title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      const Text('Xem trên YouTube'),
                      Text(
                        _credit(video),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Xem ảnh toàn màn hình: kéo, thu phóng, chuyển ảnh trước/sau, kèm tiêu
/// đề, nguồn và giấy phép (NFR13).
class _ImageViewer extends StatefulWidget {
  const _ImageViewer({
    required this.images,
    required this.initial,
    required this.imageBuilder,
  });

  final List<Map<String, dynamic>> images;
  final int initial;
  final MediaImageBuilder imageBuilder;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  late int _index = widget.initial;

  @override
  Widget build(BuildContext context) {
    final media = widget.images[_index];
    final count = widget.images.length;
    final title = '${media['title'] ?? ''}';
    const light = TextStyle(color: Colors.white);
    return Dialog.fullscreen(
      backgroundColor: lacquer,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 16),
              Expanded(child: Text('${_index + 1}/$count', style: light)),
              IconButton(
                tooltip: 'Đóng',
                color: Colors.white,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Expanded(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Ảnh trước',
                  color: Colors.white,
                  icon: const Icon(Icons.chevron_left, size: 36),
                  onPressed: _index > 0 ? () => setState(() => _index--) : null,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => InteractiveViewer(
                      key: ValueKey(media['id']),
                      maxScale: 5,
                      child: widget.imageBuilder(
                        media,
                        constraints.maxWidth,
                        constraints.maxHeight,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Ảnh sau',
                  color: Colors.white,
                  icon: const Icon(Icons.chevron_right, size: 36),
                  onPressed: _index < count - 1
                      ? () => setState(() => _index++)
                      : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (title.isNotEmpty)
                  Text(title, style: light, textAlign: TextAlign.center),
                Text(
                  _credit(media),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final _heading = RegExp(r'^(#{1,3}) (.+)$');
final _image = RegExp(r'^!\[([^\]]*)\]\(media:(\d+)\)$');
final _bullet = RegExp(r'^- (.+)$');
final _numbered = RegExp(r'^\d+\. (.+)$');
final _inline = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');

/// Hiển thị đúng tập con Markdown của bài giới thiệu (FR17): tiêu đề `#` đến
/// `###`, đoạn văn, `**đậm**`, `*nghiêng*`, danh sách `- ` và `1. `, ảnh
/// `![chú thích](media:ID)` đứng riêng một dòng. Cú pháp khác hiện nguyên chữ.
class MarkdownView extends StatelessWidget {
  const MarkdownView({
    super.key,
    required this.source,
    required this.images,
    required this.imageBuilder,
    this.onOpenImage,
  });

  final String source;

  /// Ảnh được phép hiện, theo id. Id không có ở đây thì bỏ qua (ảnh đã bị xóa
  /// hoặc chuyển về Nội bộ sau khi chèn).
  final Map<int, Map<String, dynamic>> images;
  final MediaImageBuilder imageBuilder;

  /// Bấm vào ảnh trong bài; null thì ảnh không bấm được.
  final void Function(Map<String, dynamic> media)? onOpenImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final blocks = <Widget>[];
    final paragraph = <String>[];
    final items = <String>[];
    var ordered = false;

    void flush() {
      if (paragraph.isNotEmpty) {
        blocks.add(Text.rich(TextSpan(children: _spans(paragraph.join(' ')))));
        paragraph.clear();
      }
      if (items.isNotEmpty) {
        blocks.add(_list([...items], ordered));
        items.clear();
      }
    }

    for (final raw in source.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
        continue;
      }
      if (_heading.firstMatch(line) case final match?) {
        flush();
        final style = switch (match[1]!.length) {
          1 => theme.textTheme.headlineSmall,
          2 => theme.textTheme.titleLarge,
          _ => theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        };
        blocks.add(Text(match[2]!, style: style));
        continue;
      }
      if (_image.firstMatch(line) case final match?) {
        flush();
        if (images[int.parse(match[2]!)] case final media?) {
          blocks.add(_figure(theme, media, match[1]!));
        }
        continue;
      }
      final item = _bullet.firstMatch(line) ?? _numbered.firstMatch(line);
      if (item != null) {
        final isNumbered = item.pattern == _numbered;
        if (paragraph.isNotEmpty ||
            (items.isNotEmpty && ordered != isNumbered)) {
          flush();
        }
        ordered = isNumbered;
        items.add(item[1]!);
        continue;
      }
      if (items.isNotEmpty) flush();
      paragraph.add(line);
    }
    flush();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, block) in blocks.indexed) ...[
          if (index > 0) const SizedBox(height: 12),
          block,
        ],
      ],
    );
  }

  Widget _list(List<String> items, bool ordered) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, item) in items.indexed)
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 24, child: Text(ordered ? '${index + 1}.' : '•')),
              Expanded(child: Text.rich(TextSpan(children: _spans(item)))),
            ],
          ),
        ),
    ],
  );

  Widget _figure(ThemeData theme, Map<String, dynamic> media, String caption) {
    final title = caption.isNotEmpty ? caption : '${media['title'] ?? ''}';
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = min(constraints.maxWidth, 640.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onOpenImage == null ? null : () => onOpenImage!(media),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageBuilder(media, width, width * 0.6),
              ),
            ),
            const SizedBox(height: 4),
            if (title.isNotEmpty) Text(title),
            Text(
              _credit(media),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Chữ thường, đậm và nghiêng; đậm có thể chứa nghiêng.
List<InlineSpan> _spans(String text, [TextStyle style = const TextStyle()]) {
  final spans = <InlineSpan>[];
  var start = 0;
  for (final match in _inline.allMatches(text)) {
    if (match.start > start) {
      spans.add(
        TextSpan(text: text.substring(start, match.start), style: style),
      );
    }
    spans.addAll(
      match[1] != null
          ? _spans(match[1]!, style.copyWith(fontWeight: FontWeight.w600))
          : _spans(match[2]!, style.copyWith(fontStyle: FontStyle.italic)),
    );
    start = match.end;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: text.substring(start), style: style));
  }
  return spans;
}
