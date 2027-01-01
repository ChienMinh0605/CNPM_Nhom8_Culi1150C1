import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import 'artifact_public_view.dart';

/// Tên giai đoạn của triển lãm theo `phase` máy chủ tính.
const phaseLabels = {
  'CURRENT': 'Đang diễn ra',
  'UPCOMING': 'Sắp diễn ra',
  'PAST': 'Đã kết thúc',
};

/// "dd/mm/yyyy – dd/mm/yyyy" từ startDate, endDate dạng YYYY-MM-DD.
String exhibitionDates(Map<String, dynamic> exhibition) {
  String date(Object? value) => value is String && value.isNotEmpty
      ? formatDate(DateTime.parse(value))
      : '';
  return '${date(exhibition['startDate'])} – ${date(exhibition['endDate'])}';
}

/// Triển lãm như khách thấy (FR33). Không tự gọi API: cổng công khai truyền
/// ảnh công khai, trang quản trị truyền ảnh kèm token để xem trước.
class ExhibitionPublicView extends StatelessWidget {
  const ExhibitionPublicView({
    super.key,
    required this.exhibition,
    required this.imageBuilder,
    required this.coverBuilder,
    this.onOpenArtifact,
  });

  final Map<String, dynamic> exhibition;
  final MediaImageBuilder imageBuilder;

  /// Ảnh bìa riêng của triển lãm, chỉ dùng khi `hasCover`.
  final Widget Function(double width, double height) coverBuilder;

  /// Bấm vào hiện vật; null thì danh sách chỉ để xem.
  final void Function(Map<String, dynamic> item)? onOpenArtifact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final items = [
      for (final item in (exhibition['items'] as List? ?? const []))
        item as Map<String, dynamic>,
    ];
    final firstCover = items
        .map((item) => item['coverMediaId'])
        .whereType<int>()
        .firstOrNull;
    final hasCover = exhibition['hasCover'] == true;
    final summary = exhibition['summary'] as String? ?? '';
    final description = exhibition['description'] as String? ?? '';
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasCover || firstCover != null) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = min(width * 0.5, 560.0);
              return hasCover
                  ? coverBuilder(width, height)
                  : imageBuilder({'id': firstCover}, width, height);
            },
          ),
          const SizedBox(height: 32),
        ],
        Semantics(
          header: true,
          child: Text(
            exhibition['title'] as String? ?? '',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: scheme.onSurface,
              fontSize: MediaQuery.sizeOf(context).width < 700 ? 34 : 54,
              height: 1.12,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${phaseLabels[exhibition['phase']] ?? ''}, '
          '${exhibitionDates(exhibition)}',
          style: TextStyle(color: scheme.primary, fontSize: 16),
        ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              summary,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                height: 1.6,
              ),
            ),
          ),
        ],
        if (description.trim().isNotEmpty) ...[
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 17, height: 1.75),
              child: MarkdownView(
                source: description,
                images: const {},
                imageBuilder: imageBuilder,
              ),
            ),
          ),
        ],
        const SizedBox(height: 64),
        Text(
          'Hiện vật trưng bày (${items.length})',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          Text('Triển lãm chưa có hiện vật.', style: TextStyle(color: muted)),
        for (final item in items)
          InkWell(
            onTap: onOpenArtifact == null ? null : () => onOpenArtifact!(item),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 700;
                  final width = wide ? 260.0 : 112.0;
                  final height = wide ? 200.0 : 112.0;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      item['coverMediaId'] is int
                          ? imageBuilder(
                              {'id': item['coverMediaId']},
                              width,
                              height,
                            )
                          : Container(
                              width: width,
                              height: height,
                              color: scheme.surfaceContainerHighest,
                              child: Icon(Icons.image_outlined, color: muted),
                            ),
                      SizedBox(width: wide ? 32 : 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] as String? ?? '',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: wide ? 26 : 19,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [item['zoneName'], item['dating']]
                                  .where((v) => '${v ?? ''}'.isNotEmpty)
                                  .join(', '),
                              style: TextStyle(color: muted),
                            ),
                            if ('${item['caption'] ?? ''}'.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 620,
                                ),
                                child: Text(
                                  '${item['caption']}',
                                  style: const TextStyle(height: 1.6),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
