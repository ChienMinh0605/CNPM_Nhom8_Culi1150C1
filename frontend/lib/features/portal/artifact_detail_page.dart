import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import 'artifact_public_view.dart';
import 'portal_shell.dart';
import 'public_image.dart';
import 'tour_bar.dart';

/// Trang chi tiết hiện vật đã xuất bản (FR32). API chỉ trả trường và media
/// Công khai, nên không có vị trí lưu giữ hay tình trạng bảo quản.
class ArtifactDetailPage extends StatefulWidget {
  const ArtifactDetailPage({
    super.key,
    required this.code,
    this.tour = const [],
    this.api,
  });

  final String code;

  /// Mã các hiện vật của lộ trình đang đi, rỗng là xem riêng hiện vật này.
  final List<String> tour;
  final ApiClient? api;

  @override
  State<ArtifactDetailPage> createState() => _ArtifactDetailPageState();
}

class _ArtifactDetailPageState extends State<ArtifactDetailPage> {
  late final ApiClient _api = widget.api ?? ApiClient();
  late Future<Map<String, dynamic>> _artifact = _load();

  Future<Map<String, dynamic>> _load() => _api.getJson(
    '/api/v1/public/artifacts/${Uri.encodeComponent(widget.code)}',
  );

  @override
  Widget build(BuildContext context) {
    final stop = widget.tour.indexOf(widget.code);
    final tourBar = stop < 0 ? null : TourBar(codes: widget.tour, index: stop);
    return PortalShell(
      body: Loaded(
        future: _artifact,
        onRetry: () => setState(() {
          _artifact = _load();
        }),
        notFound: const NotFoundMessage(
          'Không tìm thấy hiện vật hoặc hiện vật chưa được công bố',
        ),
        builder: (artifact) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => context.go(
                artifact['zoneId'] == null
                    ? '/tim-kiem'
                    : '/khu-trung-bay/${artifact['zoneId']}',
              ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text('${artifact['zoneName'] ?? 'Tìm kiếm'}'),
            ),
            const SizedBox(height: 8),
            ?tourBar,
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ArtifactPublicView(
                  artifact: artifact,
                  imageBuilder: publicMediaImage,
                  audioBuilder: publicAudio,
                  fullImageBuilder: publicMediaFull,
                ),
              ),
            ),
            ?tourBar,
          ],
        ),
      ),
    );
  }
}
