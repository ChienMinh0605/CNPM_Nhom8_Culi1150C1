import 'dart:math';

import 'package:material_ui/material_ui.dart';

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

String _credit(Map<String, dynamic> media) =>
    'Nguồn: ${media['source'] ?? ''} · Giấy phép: ${media['license'] ?? ''}';

/// Trang hiện vật như khách thấy (FR22): chỉ các trường công khai. Dùng cho
/// bản xem trước trong quản trị và trang chi tiết công khai.
class ArtifactPublicView extends StatelessWidget {
  const ArtifactPublicView({
    super.key,
    required this.artifact,
    required this.imageBuilder,
  });

  final Map<String, dynamic> artifact;
  final MediaImageBuilder imageBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final images = publicImages(artifact);
    final summary = artifact['summary'] as String? ?? '';
    final description = artifact['publicDescription'] as String? ?? '';
    final facts = [
      ('Mã', artifact['code']),
      ('Khu trưng bày', artifact['zoneName']),
      ('Niên đại', artifact['dating']),
      ('Chất liệu', artifact['material']),
      ('Kích thước', artifact['dimensions']),
    ].where((fact) => '${fact.$2 ?? ''}'.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          artifact['name'] as String? ?? '',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            for (final (label, value) in facts)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
                  ),
                  Text('$value'),
                ],
              ),
          ],
        ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(summary, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 16),
        if (description.trim().isEmpty)
          Text('Chưa có bài giới thiệu.', style: TextStyle(color: muted))
        else
          MarkdownView(
            source: description,
            images: {for (final media in images) media['id'] as int: media},
            imageBuilder: imageBuilder,
          ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Hình ảnh', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final media in images)
                SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: imageBuilder(media, 200, 140),
                      ),
                      const SizedBox(height: 4),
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
            ],
          ),
        ],
      ],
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
  });

  final String source;

  /// Ảnh được phép hiện, theo id. Id không có ở đây thì bỏ qua (ảnh đã bị xóa
  /// hoặc chuyển về Nội bộ sau khi chèn).
  final Map<int, Map<String, dynamic>> images;
  final MediaImageBuilder imageBuilder;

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
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageBuilder(media, width, width * 0.6),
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
