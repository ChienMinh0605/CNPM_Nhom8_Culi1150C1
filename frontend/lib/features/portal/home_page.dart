import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';
import 'exhibition_public_view.dart';
import 'exhibitions_page.dart';
import 'portal_shell.dart';
import 'public_image.dart';
import 'zones_page.dart';

/// Trang chủ cổng công khai (US12, FR28): banner di sản toàn chiều ngang,
/// 5 khu trưng bày theo dòng lịch sử, triển lãm đang diễn ra và hiện vật nổi bật.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.api});

  final ApiClient? api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _home = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson('/api/v1/public/home');

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _home,
      builder: (context, snapshot) {
        final data = snapshot.connectionState == ConnectionState.done &&
                snapshot.error == null
            ? snapshot.data
            : null;
        final featuredList =
            (data?['featuredArtifacts'] as List? ?? const [])
                .cast<Map<String, dynamic>>();
        final zoneCount = (data?['zones'] as List? ?? const []).length;

        return PortalShell(
          fullWidthTop: _Hero(
            featured: featuredList,
            zoneCount: zoneCount,
          ),
          body: Loaded(
            future: _home,
            onRetry: () => setState(() {
              _home = _load();
            }),
            builder: (home) {
              List<Map<String, dynamic>> list(String key) =>
                  (home[key] as List? ?? const []).cast();
              final exhibitions = list('currentExhibitions');
              final zones = list('zones');
              final featured = list('featuredArtifacts');
              final muted = Theme.of(context).colorScheme.onSurfaceVariant;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sectionTitle(
                    context,
                    'Khu trưng bày',
                    subtitle:
                        'Hành trình qua các thời kỳ lịch sử dân tộc từ Tiền sử đến triều Nguyễn',
                    action: TextButton(
                      onPressed: () => context.go('/khu-trung-bay'),
                      child: const Text('Xem tất cả'),
                    ),
                  ),
                  CardGrid(
                    minWidth: 205,
                    children: [for (final z in zones) zoneCard(context, z)],
                  ),
                  const SizedBox(height: 36),
                  const HeritageDivider(),
                  const SizedBox(height: 28),
                  sectionTitle(
                    context,
                    'Triển lãm đang diễn ra',
                    subtitle: 'Các chuyên đề trưng bày và tuyển chọn hiện vật nổi bật',
                    action: TextButton(
                      onPressed: () => context.go('/trien-lam'),
                      child: const Text('Xem tất cả'),
                    ),
                  ),
                  if (exhibitions.isEmpty)
                    Text(
                      'Hiện chưa có triển lãm đang diễn ra',
                      style: TextStyle(color: muted),
                    )
                  else
                    _ExhibitionsShowcase(exhibitions: exhibitions),
                  if (featured.isNotEmpty) ...[
                    const SizedBox(height: 36),
                    const HeritageDivider(),
                    const SizedBox(height: 28),
                    sectionTitle(
                      context,
                      'Hiện vật nổi bật',
                      subtitle:
                          'Những cổ vật tiêu biểu phản ánh nghệ thuật và đời sống người Việt qua nhiều thời đại',
                      action: TextButton(
                        onPressed: () => context.go('/tim-kiem'),
                        child: const Text('Tìm hiện vật'),
                      ),
                    ),
                    CardGrid(
                      children: [
                        for (final a in featured) artifactCard(context, a),
                      ],
                    ),
                  ],
                  const SizedBox(height: 36),
                  const _VisitPlanBanner(),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Banner di sản toàn chiều ngang: nền chuyển sắc đỏ son Hoàng thành – nâu trầm,
/// hoa văn Trống đồng Đông Sơn chìm và khung trưng bày ảnh cổ vật tiêu biểu.
class _Hero extends StatelessWidget {
  const _Hero({required this.featured, required this.zoneCount});

  final List<Map<String, dynamic>> featured;
  final int zoneCount;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 720;
    final showVisual = width >= 920;
    final textTheme = Theme.of(context).textTheme;
    final coverIds = featured
        .map((a) => a['coverMediaId'])
        .whereType<int>()
        .take(2)
        .toList();

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [dcsvCrimson, dcsvCrimsonDeep, dcsvTimber],
          stops: [0.0, 0.56, 1.0],
        ),
        border: Border(bottom: BorderSide(color: dcsvGold, width: 3)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: narrow ? -90 : 40,
            top: narrow ? -60 : -40,
            child: DongSonWatermark(
              size: narrow ? 280 : 400,
              color: dcsvGoldLight,
              opacity: 0.13,
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: narrow ? 16 : 24,
                  vertical: narrow ? 32 : 48,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: dcsvGoldLight.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: dcsvGoldLight.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              zoneCount > 0
                                  ? '$zoneCount thời kỳ lịch sử · Không gian di sản số Việt Nam'
                                  : 'Không gian di sản số lịch sử dân tộc Việt Nam',
                              style: const TextStyle(
                                color: dcsvGoldLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            museumName,
                            style: serifHeading(
                              narrow
                                  ? textTheme.headlineMedium
                                  : textTheme.displaySmall,
                              color: const Color(0xFFFFF9F0),
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: const Text(
                              'Hành trình qua các thời kỳ lịch sử Việt Nam qua hiện vật nguyên bản, triển lãm chuyên đề và vé tham quan trực tuyến.',
                              style: TextStyle(
                                color: Color(0xFFE9DCC9),
                                fontSize: 15,
                                height: 1.55,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: dcsvGold,
                                  foregroundColor: const Color(0xFF1F140A),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () => context.go('/mua-ve'),
                                icon: const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 18,
                                ),
                                label: const Text('Mua vé'),
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFFFF9F0),
                                  side: BorderSide(
                                    color: const Color(
                                      0xFFFFF9F0,
                                    ).withValues(alpha: 0.6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () => context.go('/tham-quan'),
                                child: const Text('Thông tin tham quan'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (showVisual) ...[
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 5,
                        child: _HeroArtifactFrame(coverIds: coverIds),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroArtifactFrame extends StatelessWidget {
  const _HeroArtifactFrame({required this.coverIds});

  final List<int> coverIds;

  @override
  Widget build(BuildContext context) {
    if (coverIds.isEmpty) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: dcsvTimber.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: dcsvGoldLight.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: const Center(
          child: DongSonEmblem(size: 88, backgroundColor: dcsvCrimsonDeep),
        ),
      );
    }

    if (coverIds.length == 1) {
      return _framedPhoto(coverIds.first, aspectRatio: 4 / 3);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _framedPhoto(coverIds[0], aspectRatio: 1)),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: _framedPhoto(coverIds[1], aspectRatio: 1),
          ),
        ),
      ],
    );
  }

  Widget _framedPhoto(int mediaId, {required double aspectRatio}) => Container(
    decoration: BoxDecoration(
      color: dcsvTimber,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: dcsvGoldLight.withValues(alpha: 0.6),
        width: 1.5,
      ),
    ),
    padding: const EdgeInsets.all(6),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: publicImage('/media/$mediaId/file'),
      ),
    ),
  );
}

/// Hiển thị triển lãm trên trang chủ: nếu chỉ có 1 hoặc 2 triển lãm trên màn rộng,
/// triển lãm đầu tiên nổi bật dạng thẻ ngang kiểu tạp chí bảo tàng.
class _ExhibitionsShowcase extends StatelessWidget {
  const _ExhibitionsShowcase({required this.exhibitions});

  final List<Map<String, dynamic>> exhibitions;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 860;
    if (!wide || exhibitions.length != 1) {
      return CardGrid(
        minWidth: 320,
        children: [for (final e in exhibitions) exhibitionCard(context, e)],
      );
    }
    final e = exhibitions.first;
    final imagePath = e['hasCover'] == true
        ? '/exhibitions/${e['id']}/cover'
        : switch (e['artifactCoverMediaId']) {
            final int id => '/media/$id/file',
            _ => null,
          };
    final summary = '${e['summary'] ?? ''}';
    return Card(
      child: InkWell(
        onTap: () => context.go('/trien-lam/${e['id']}'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 420,
              height: 250,
              child: imagePath == null
                  ? const ZoneFallbackArtwork(code: 'RB')
                  : publicImage(imagePath),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: dcsvJade,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Chuyên đề nổi bật',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      e['title'] as String? ?? '',
                      style: serifHeading(
                        Theme.of(context).textTheme.headlineSmall,
                        fontSize: 22,
                      ),
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        summary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: dcsvInkMuted,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      '${exhibitionDates(e)} · ${e['artifactCount'] ?? 0} hiện vật',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: dcsvCrimson,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisitPlanBanner extends StatelessWidget {
  const _VisitPlanBanner();

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 680;
    return Container(
      padding: EdgeInsets.all(narrow ? 20 : 28),
      decoration: BoxDecoration(
        color: dcsvSurfaceWarm,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: dcsvBorder),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lên kế hoạch tham quan bảo tàng',
                  style: serifHeading(
                    Theme.of(context).textTheme.titleLarge,
                    color: dcsvCrimson,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Chọn khung giờ vào cửa, thanh toán trực tuyến qua VNPay và nhận vé mã QR tức thì qua email.',
                  style: TextStyle(color: dcsvInkMuted, height: 1.5),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: () => context.go('/mua-ve'),
                child: const Text('Đặt vé ngay'),
              ),
              OutlinedButton(
                onPressed: () => context.go('/tham-quan'),
                child: const Text('Xem giá vé & giờ mở cửa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
