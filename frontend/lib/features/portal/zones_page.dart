import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import 'artifact_search_page.dart';
import 'portal_shell.dart';

/// Thẻ khu trưng bày, bấm sang trang khu.
Widget zoneCard(BuildContext context, Map<String, dynamic> zone) => PortalCard(
  imagePath: zone['hasCover'] == true ? '/zones/${zone['id']}/cover' : null,
  title: zone['name'] as String? ?? '',
  lines: [
    zone['periodRange'] as String? ?? '',
    '${zone['artifactCount'] ?? 0} hiện vật',
  ],
  onTap: () => context.go('/khu-trung-bay/${zone['id']}'),
);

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
          sectionTitle(context, 'Khu trưng bày'),
          Loaded(
            future: _zones,
            onRetry: () => setState(() { _zones = _load(); }),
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
        onRetry: () => setState(() { _zones = _load(); }),
        builder: (json) {
          final zone = (json['items'] as List)
              .cast<Map<String, dynamic>>()
              .where((z) => z['id'] == widget.id)
              .firstOrNull;
          if (zone == null) {
            return const NotFoundMessage('Không tìm thấy khu trưng bày');
          }
          final description = zone['description'] as String? ?? '';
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
              Text(
                zone['name'] as String? ?? '',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                zone['periodRange'] as String? ?? '',
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(description, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 24),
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
