import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class AudioPlayer extends StatelessWidget {
  const AudioPlayer({super.key, required this.url, required this.label});

  final String url;

  /// Tên đọc cho trình đọc màn hình.
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: HtmlElementView.fromTagName(
      // Đổi hiện vật thì tạo thẻ mới; thẻ cũ rời trang nên tự dừng.
      key: ValueKey(url),
      tagName: 'audio',
      onElementCreated: (element) {
        element as web.HTMLAudioElement
          ..controls = true
          ..preload = 'metadata'
          ..src = url
          ..setAttribute('aria-label', label);
        element.style.width = '100%';
      },
    ),
  );
}
