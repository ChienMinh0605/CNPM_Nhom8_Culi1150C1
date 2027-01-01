import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';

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

/// Trang hiện vật như khách thấy (FR22): chỉ các trường công khai. Dùng cho
/// bản xem trước trong quản trị và trang chi tiết công khai.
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

  /// Ảnh khi bấm phóng to; mặc định dùng [imageBuilder].
  final MediaImageBuilder? fullImageBuilder;

  void _zoom(
    BuildContext context,
    List<Map<String, dynamic>> images,
    int index,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => _ImageViewer(
        images: images,
        initial: index,
        imageBuilder: fullImageBuilder ?? imageBuilder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final images = publicImages(artifact);
    final videos = publicVideos(artifact);
    final narration = publicNarration(artifact);
    final summary = artifact['summary'] as String? ?? '';
    final description = artifact['publicDescription'] as String? ?? '';
    final code = '${artifact['code'] ?? ''}';
    final coverIdx = images.isEmpty
        ? -1
        : max(0, images.indexWhere((m) => m['isCover'] == true));
    final facts = [
      ('Mã', artifact['code']),
      ('Khu trưng bày', artifact['zoneName']),
      ('Niên đại', artifact['dating']),
      ('Chất liệu', artifact['material']),
      ('Kích thước', artifact['dimensions']),
      ('Nơi phát hiện', artifact['discoveryPlace']),
    ].where((fact) => '${fact.$2 ?? ''}'.isNotEmpty);

    final factsBox = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dcsvSurfaceWarm,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dcsvBorder),
      ),
      child: Wrap(
        spacing: 28,
        runSpacing: 14,
        children: [
          for (final (label, value) in facts)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: dcsvCrimson,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$value',
                  style: const TextStyle(
                    color: dcsvInk,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
        ],
      ),
    );

    Widget heroMedia(double maxWidth) {
      final media = images[coverIdx];
      final imgWidth = maxWidth;
      final imgHeight = min(maxWidth * 0.72, 380.0);
      final title = '${media['title'] ?? ''}';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: 'Phóng to',
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _zoom(context, images, coverIdx),
              child: Container(
                decoration: BoxDecoration(
                  color: dcsvSurfaceWarm,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: dcsvGold.withValues(alpha: 0.45)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    imageBuilder(media, imgWidth, imgHeight),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: dcsvTimber.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.zoom_in,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              images.length > 1
                                  ? 'Xem ảnh (1/${images.length})'
                                  : 'Xem toàn màn hình',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (title.isNotEmpty)
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: dcsvInk,
              ),
            ),
          Text(
            _credit(media),
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (code.isNotEmpty) ...[
          ArtifactSealStamp(code: code),
          const SizedBox(height: 10),
        ],
        Text(
          artifact['name'] as String? ?? '',
          style: serifHeading(
            theme.textTheme.headlineMedium,
            color: dcsvInk,
          ),
        ),
        const SizedBox(height: 18),
        if (narration != null) ...[
          _NarrationCard(media: narration, player: audioBuilder(narration)),
          const SizedBox(height: 18),
        ],
        if (coverIdx >= 0)
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              if (wide) {
                final photoWidth = min(constraints.maxWidth * 0.46, 460.0);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: photoWidth, child: heroMedia(photoWidth)),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          factsBox,
                          if (summary.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              summary,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heroMedia(constraints.maxWidth),
                  const SizedBox(height: 16),
                  factsBox,
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      summary,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              );
            },
          )
        else ...[
          factsBox,
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Text(
                summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 20),
        const HeritageDivider(),
        const SizedBox(height: 18),
        if (description.trim().isEmpty)
          Text('Chưa có bài giới thiệu.', style: TextStyle(color: muted))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: MarkdownView(
              source: description,
              images: {for (final media in images) media['id'] as int: media},
              imageBuilder: imageBuilder,
              onOpenImage: (media) =>
                  _zoom(context, images, images.indexOf(media)),
            ),
          ),
        if (images.length > 1) ...[
          const SizedBox(height: 28),
          Text(
            'Thư viện hình ảnh (${images.length})',
            style: serifHeading(theme.textTheme.titleMedium, fontSize: 19),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 16.0;
              final cols = max(1, (constraints.maxWidth + gap) ~/ (280 + gap));
              final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (index, media) in images.indexed)
                    SizedBox(
                      width: cardWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: dcsvSurfaceWarm,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: dcsvBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _zoom(context, images, index),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              imageBuilder(media, cardWidth, 185),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if ('${media['title'] ?? ''}'.isNotEmpty) ...[
                                      Text(
                                        '${media['title']}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: dcsvInk,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                    ],
                                    Text(
                                      _credit(media),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: muted,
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
                ],
              );
            },
          ),
        ],
        if (videos.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            'Video',
            style: serifHeading(theme.textTheme.titleMedium, fontSize: 19),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [for (final video in videos) _VideoCard(video)],
          ),
        ],
      ],
    );
  }
}

/// Khung nghe thuyết minh, đặt ngay dưới tên để khách thấy ngay khi mở trang.
class _NarrationCard extends StatelessWidget {
  const _NarrationCard({required this.media, required this.player});

  final Map<String, dynamic> media;
  final Widget player;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 820),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dcsvSurfaceWarm,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dcsvGold.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.headphones, color: dcsvCrimson, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Nghe thuyết minh',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: dcsvInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          player,
          const SizedBox(height: 8),
          Text(
            _credit(media),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ video YouTube: thiết kế khung tư liệu bảo tàng (không tải thumbnail
/// ngoài để tránh lỗi CORS trên web), bấm mở video ở tab mới.
class _VideoCard extends StatelessWidget {
  const _VideoCard(this.video);

  final Map<String, dynamic> video;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = '${video['youtubeId']}';
    final title = '${video['title'] ?? ''}';
    return SizedBox(
      width: 300,
      child: Container(
        decoration: BoxDecoration(
          color: dcsvSurfaceWarm,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: dcsvBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              launchUrl(Uri.https('www.youtube.com', '/watch', {'v': id})),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 300,
                height: 162,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [dcsvTimber, dcsvCrimsonDeep],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned(
                        right: -24,
                        bottom: -24,
                        child: DongSonWatermark(size: 130, opacity: 0.14),
                      ),
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: dcsvCrimson.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          border: Border.all(color: dcsvGoldLight, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.ondemand_video,
                                size: 13,
                                color: dcsvGoldLight,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Xem trên YouTube',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty ? 'Video YouTube' : title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: dcsvInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _credit(video),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
      backgroundColor: Colors.black,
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
          _ => theme.textTheme.titleMedium,
        };
        blocks.add(
          Text(match[2]!, style: style?.copyWith(fontWeight: FontWeight.w600)),
        );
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
