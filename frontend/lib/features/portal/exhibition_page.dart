import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import 'exhibition_public_view.dart';
import 'portal_shell.dart';
import 'public_image.dart';

/// Trang một triển lãm đã xuất bản (FR33).
class ExhibitionPage extends StatefulWidget {
  const ExhibitionPage({super.key, required this.id, this.api});

  final int id;
  final ApiClient? api;

  @override
  State<ExhibitionPage> createState() => _ExhibitionPageState();
}

class _ExhibitionPageState extends State<ExhibitionPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _exhibition = _load();

  Future<Map<String, dynamic>> _load() =>
      _api.getJson('/api/v1/public/exhibitions/${widget.id}');

  @override
  Widget build(BuildContext context) {
    return PortalShell(
      body: Loaded(
        future: _exhibition,
        onRetry: () => setState(() {
          _exhibition = _load();
        }),
        notFound: const NotFoundMessage(
          'Không tìm thấy triển lãm hoặc triển lãm chưa được công bố',
        ),
        builder: (exhibition) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () => context.go('/trien-lam'),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Các triển lãm'),
            ),
            const SizedBox(height: 8),
            ExhibitionPublicView(
              exhibition: exhibition,
              imageBuilder: publicMediaImage,
              coverBuilder: (width, height) => publicImage(
                '/exhibitions/${widget.id}/cover',
                width: width,
                height: height,
              ),
              onOpenArtifact: (item) => context.go('/hien-vat/${item['code']}'),
            ),
          ],
        ),
      ),
    );
  }
}
