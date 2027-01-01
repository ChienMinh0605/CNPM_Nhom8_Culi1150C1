import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/portal_theme.dart';
import 'artifact_search_page.dart';
import 'portal_shell.dart';
import 'public_image.dart';

/// Phần năm trong `periodRange`: "Nhà Nguyễn (1802 – 1945)" thành "1802 – 1945".
String zoneYears(Map<String, dynamic> zone) {
  final period = '${zone['periodRange'] ?? ''}';
  return RegExp(r'\(([^)]*\d[^)]*)\)').firstMatch(period)?[1] ?? period;
}

/// Một khu là một bức tường trải hết chiều ngang: ảnh không gian của khu, tên và
/// thời kỳ. [onTap] null thì chỉ để làm đầu trang.
class ZoneWall extends StatelessWidget {
  const ZoneWall({super.key, required this.zone, this.onTap});

  final Map<String, dynamic> zone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    return Material(
      color: lacquerRaised,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: narrow ? 260 : 400,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (zone['hasCover'] == true)
                publicImage('/zones/${zone['id']}/cover'),
              // Nền chữ tối dần để tên khu đọc rõ trên mọi ảnh.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xF0120D0B), Color(0x33120D0B)],
                    stops: [0.05, 0.75],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: PortalWidth(
                  bottom: narrow ? 20 : 36,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${zone['name'] ?? ''}',
                        style: galleryHeading(
                          null,
                          color: eggshell,
                          fontSize: narrow ? 40 : 72,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${zone['periodRange'] ?? ''}',
                        style: TextStyle(
                          color: eraTone('${zone['code']}'),
                          fontSize: narrow ? 14 : 17,
                        ),
                      ),
                      Text(
                        '${zone['artifactCount'] ?? 0} hiện vật',
                        style: const TextStyle(color: eggshell, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
      bleed: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PortalWidth(
            top: 56,
            child: sectionTitle(
              context,
              'Khu trưng bày',
              subtitle: 'Năm phòng, đi từ thời đại đá đến triều Nguyễn.',
            ),
          ),
          Loaded(
            future: _zones,
            onRetry: () => setState(() {
              _zones = _load();
            }),
            builder: (json) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final zone
                    in (json['items'] as List).cast<Map<String, dynamic>>())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ZoneWall(
                      zone: zone,
                      onTap: () => context.go('/khu-trung-bay/${zone['id']}'),
                    ),
                  ),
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
    return PortalShell(
      bleed: true,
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
          final description = '${zone['description'] ?? ''}'.trim();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZoneWall(zone: zone),
              PortalWidth(
                top: 40,
                bottom: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (description.isNotEmpty) _ZoneStory(text: description),
                    const SizedBox(height: 56),
                    ArtifactResults(
                      api: _api,
                      zoneId: widget.id,
                      emptyText: 'Khu này chưa có hiện vật được công bố.',
                    ),
                    const SizedBox(height: 40),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: () => context.go('/khu-trung-bay'),
                        child: const Text('Các khu trưng bày'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Lời giới thiệu khu: hiện đoạn đầu, bấm mới mở hết để hiện vật không bị đẩy
/// xuống dưới một bức tường chữ.
class _ZoneStory extends StatefulWidget {
  const _ZoneStory({required this.text});

  final String text;

  @override
  State<_ZoneStory> createState() => _ZoneStoryState();
}

class _ZoneStoryState extends State<_ZoneStory> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final paragraphs = widget.text.split(RegExp(r'\n\s*\n'));
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _open ? paragraphs.join('\n\n') : paragraphs.first,
              style: const TextStyle(
                color: eggshell,
                fontSize: 17,
                height: 1.7,
              ),
            ),
            if (paragraphs.length > 1) ...[
              const SizedBox(height: 12),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => setState(() => _open = !_open),
                child: Text(_open ? 'Thu gọn' : 'Đọc tiếp về khu này'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
