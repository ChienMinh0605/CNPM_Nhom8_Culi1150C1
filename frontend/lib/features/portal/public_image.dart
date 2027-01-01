import 'package:material_ui/material_ui.dart';

import '../../core/audio_player.dart';
import '../../core/config.dart';

/// Ảnh công khai, không cần token. [path] tính sau `/api/v1/public`, ví dụ
/// `/zones/1/cover`. Width, height null thì lấp đầy chỗ được cho.
Widget publicImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) => Image.network(
  '${AppConfig.apiBaseUrl}/api/v1/public$path',
  width: width,
  height: height,
  fit: fit,
  errorBuilder: (context, error, stack) =>
      ImagePlaceholder(width: width, height: height),
);

/// Ô xám có biểu tượng ảnh, dùng khi chưa có ảnh hoặc tải ảnh lỗi.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
    );
  }
}

/// Ảnh hiện vật trên cổng công khai (cắt vừa khung).
Widget publicMediaImage(
  Map<String, dynamic> media,
  double width,
  double height,
) => publicImage('/media/${media['id']}/file', width: width, height: height);

/// Trình phát bản thuyết minh công khai (US25).
Widget publicAudio(Map<String, dynamic> media) => AudioPlayer(
  url: '${AppConfig.apiBaseUrl}/api/v1/public/media/${media['id']}/file',
  label: 'Thuyết minh hiện vật',
);

/// Ảnh khi phóng to: giữ nguyên tỉ lệ, không cắt.
Widget publicMediaFull(
  Map<String, dynamic> media,
  double width,
  double height,
) => publicImage(
  '/media/${media['id']}/file',
  width: width,
  height: height,
  fit: BoxFit.contain,
);
