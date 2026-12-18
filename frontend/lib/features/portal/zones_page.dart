import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/heritage_ornaments.dart';
import '../../core/theme.dart';
import 'artifact_search_page.dart';
import 'portal_shell.dart';

/// Thẻ khu trưng bày mang bản sắc từng thời kỳ lịch sử (KN, GT, RB, VN, HT).
Widget zoneCard(BuildContext context, Map<String, dynamic> zone) {
  final code = '${zone['code'] ?? ''}';
  return PortalCard(
    imagePath: zone['hasCover'] == true ? '/zones/${zone['id']}/cover' : null,
    fallbackVisual: ZoneFallbackArtwork(code: code),
    badge: code.isEmpty ? null : EraSealBadge(code: code),
    title: zone['name'] as String? ?? '',
    lines: [
      zone['periodRange'] as String? ?? '',
      '${zone['artifactCount'] ?? 0} hiện vật',
    ],
    onTap: () => context.go('/khu-trung-bay/${zone['id']}'),
  );
}

/// Các khu trưng bày theo dòng thời gian (FR30).
class PublicZonesPage extends StatefulWidget {
  const PublicZonesPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<PublicZonesPage> createState() => _PublicZonesPageState();
}

class _PublicZonesPageState extends State<PublicZonesPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _zones = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson('/api/v1/public/zones');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sectionTitle(
            context,
            'Khu trưng bày',
            subtitle:
                '5 không gian trưng bày theo dòng lịch sử dân tộc Việt Nam',
          ),
          Loaded(
            future: _zones,
            onRetry: () => setState(() {
              _zones = _load();
            }),
            builder: (json) => CardGrid(
              minWidth: 260,
              children: [
                for (final zone
                    in (json['items'] as List).cast<Map<String, dynamic>>())
                  zoneCard(context, zone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Một khu trưng bày: giới thiệu và hiện vật của khu, có phân trang (FR30).
class PublicZonePage extends StatefulWidget {
  const PublicZonePage({super.key, required this.id, this.api});

  final int id;
  final ApiClient? api;

  @override
  State<PublicZonePage> createState() => _PublicZonePageState();
}

class _PublicZonePageState extends State<PublicZonePage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _zones = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson('/api/v1/public/zones');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PortalShell(
      body: Loaded(
        future: _zones,
        onRetry: () => setState(() {
          _zones = _load();
        }),
        builder: (json) {
          final zone = (json['items'] as List)
              .cast<Map<String, dynamic>>()
              .where((z) => z['id'] == widget.id)
              .firstOrNull;
          if (zone == null) {
            return const NotFoundMessage('Không tìm thấy khu trưng bày');
          }
          final code = '${zone['code'] ?? ''}';
          final description = zone['description'] as String? ?? '';
          final eraColor = eraColorFor(code);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go('/khu-trung-bay'),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Các khu trưng bày'),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: dcsvSurfaceWarm,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: dcsvBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (code.isNotEmpty) EraSealBadge(code: code),
                        Text(
                          zone['periodRange'] as String? ?? '',
                          style: TextStyle(
                            color: eraColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      zone['name'] as String? ?? '',
                      style: serifHeading(
                        theme.textTheme.headlineMedium,
                        color: dcsvInk,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Text(
                          description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const HeritageDivider(),
              const SizedBox(height: 20),
              ArtifactResults(
                api: _api,
                zoneId: widget.id,
                emptyText: 'Khu này chưa có hiện vật được công bố.',
              ),
            ],
          );
        },
      ),
    );
  }
}
