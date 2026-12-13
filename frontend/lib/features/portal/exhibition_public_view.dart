import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasCover || firstCover != null) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = min(width * 0.45, 380.0);
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: hasCover
                    ? coverBuilder(width, height)
                    : imageBuilder({'id': firstCover}, width, height),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: switch (exhibition['phase']) {
                  'CURRENT' => dcsvJade,
                  'UPCOMING' => dcsvGold,
                  _ => dcsvInkMuted,
                },
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                phaseLabels[exhibition['phase']] ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              exhibitionDates(exhibition),
              style: TextStyle(color: muted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          exhibition['title'] as String? ?? '',
          style: serifHeading(
            theme.textTheme.headlineMedium,
            color: dcsvInk,
          ),
        ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Text(
              summary,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
          ),
        ],
        if (description.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          const HeritageDivider(),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: MarkdownView(
              source: description,
              images: const {},
              imageBuilder: imageBuilder,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Hiện vật trưng bày (${items.length})',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text('Triển lãm chưa có hiện vật.', style: TextStyle(color: muted)),
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: 12),
          Card(
            child: InkWell(
              onTap: onOpenArtifact == null
                  ? null
                  : () => onOpenArtifact!(item),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item['coverMediaId'] is int
                          ? imageBuilder({'id': item['coverMediaId']}, 112, 84)
                          : Container(
                              width: 112,
                              height: 84,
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
                            item['name'] as String? ?? '',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            [
                              item['code'],
                              item['zoneName'],
                              item['dating'],
                            ].where((v) => '${v ?? ''}'.isNotEmpty).join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                          if ('${item['caption'] ?? ''}'.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('${item['caption']}'),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
