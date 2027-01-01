import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/portal_theme.dart';
import 'exhibition_public_view.dart';
import 'portal_shell.dart';

/// Ảnh đại diện của triển lãm: ảnh bìa riêng, không có thì ảnh hiện vật đầu tiên.
String? exhibitionCover(Map<String, dynamic> exhibition) =>
    exhibition['hasCover'] == true
    ? '/exhibitions/${exhibition['id']}/cover'
    : switch (exhibition['artifactCoverMediaId']) {
        final int id => '/media/$id/file',
        _ => null,
      };

/// Triển lãm, bấm sang trang triển lãm.
Widget exhibitionCard(BuildContext context, Map<String, dynamic> exhibition) =>
    PortalCard(
      imagePath: exhibitionCover(exhibition),
      title: exhibition['title'] as String? ?? '',
      lines: [
        exhibitionDates(exhibition),
        '${exhibition['artifactCount'] ?? 0} hiện vật',
      ],
      onTap: () => context.go('/trien-lam/${exhibition['id']}'),
    );

/// Danh sách triển lãm chia ba nhóm theo giai đoạn (FR33).
class ExhibitionsPage extends StatefulWidget {
  const ExhibitionsPage({super.key, this.api});

  final ApiClient? api;

  @override
  State<ExhibitionsPage> createState() => _ExhibitionsPageState();
}

class _ExhibitionsPageState extends State<ExhibitionsPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _exhibitions = _load();

  Future<Map<String, dynamic>> _load() =>
      _api.getJson('/api/v1/public/exhibitions');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Loaded(
        future: _exhibitions,
        onRetry: () => setState(() {
          _exhibitions = _load();
        }),
        builder: (json) {
          final all = (json['items'] as List).cast<Map<String, dynamic>>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final MapEntry(key: phase, value: label)
                  in phaseLabels.entries) ...[
                sectionTitle(context, label),
                switch (all.where((e) => e['phase'] == phase).toList()) {
                  [] => Text(
                    'Không có triển lãm nào.',
                    style: TextStyle(color: eggshellMuted),
                  ),
                  final group => CardGrid(
                    minWidth: 360,
                    children: [
                      for (final e in group) exhibitionCard(context, e),
                    ],
                  ),
                },
                const SizedBox(height: 88),
              ],
            ],
          );
        },
      ),
    );
  }
}
