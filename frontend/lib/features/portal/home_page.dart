import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import 'exhibitions_page.dart';
import 'portal_shell.dart';
import 'public_image.dart';
import 'zones_page.dart';

/// Trang chủ cổng công khai (US12, FR28): ảnh bìa, triển lãm đang diễn ra,
/// các khu trưng bày và hiện vật nổi bật.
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
    return PortalShell(
      body: Loaded(
        future: _home,
        onRetry: () => setState(() { _home = _load(); }),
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
              _Hero(coverMediaId: featured.firstOrNull?['coverMediaId']),
              const SizedBox(height: 32),
              sectionTitle(
                context,
                'Triển lãm đang diễn ra',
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
                CardGrid(
                  minWidth: 300,
                  children: [
                    for (final e in exhibitions) exhibitionCard(context, e),
                  ],
                ),
              const SizedBox(height: 32),
              sectionTitle(context, 'Khu trưng bày'),
              CardGrid(
                minWidth: 200,
                children: [for (final z in zones) zoneCard(context, z)],
              ),
              if (featured.isNotEmpty) ...[
                const SizedBox(height: 32),
                sectionTitle(
                  context,
                  'Hiện vật nổi bật',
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
            ],
          );
        },
      ),
    );
  }
}

/// Ảnh bìa lớn: ảnh đại diện của hiện vật nổi bật đầu tiên, phủ lớp tối cho
/// chữ trắng dễ đọc; không có ảnh thì nền navy.
class _Hero extends StatelessWidget {
  const _Hero({required this.coverMediaId});

  final Object? coverMediaId;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final textTheme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      // Cao tối thiểu cố định, chữ dài (màn hẹp) thì khung tự cao thêm.
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: narrow ? 260 : 380),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            const Positioned.fill(child: ColoredBox(color: dcsvNavy)),
            if (coverMediaId != null)
              Positioned.fill(child: publicImage('/media/$coverMediaId/file')),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0xCC000000)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(narrow ? 20 : 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    museumName,
                    style:
                        (narrow
                                ? textTheme.headlineSmall
                                : textTheme.displaySmall)
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Hành trình qua các thời kỳ lịch sử Việt Nam qua hiện vật và triển lãm.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: dcsvAmber,
                        ),
                        onPressed: () => context.go('/mua-ve'),
                        child: const Text('Mua vé'),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => context.go('/tham-quan'),
                        child: const Text('Thông tin tham quan'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
