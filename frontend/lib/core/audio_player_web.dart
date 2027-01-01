import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class AudioPlayer extends StatefulWidget {
  const AudioPlayer({super.key, required this.url, required this.label});

  final String url;

  /// Tên đọc cho trình đọc màn hình.
  final String label;

  @override
  State<AudioPlayer> createState() => _AudioPlayerState();
}

class _AudioPlayerState extends State<AudioPlayer> {
  web.HTMLAudioElement? _audio;

  /// Có hộp thoại che trang thì thẻ audio phải nhường cú bấm cho hộp thoại.
  void _setClickable(bool clickable) =>
      _audio?.style.pointerEvents = clickable ? 'auto' : 'none';

  @override
  Widget build(BuildContext context) {
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    _setClickable(onTop);
    _audio?.style.colorScheme = Theme.of(context).brightness.name;
    return SizedBox(
      height: 54,
      child: HtmlElementView.fromTagName(
        // Đổi hiện vật thì tạo thẻ mới; thẻ cũ rời trang nên tự dừng.
        key: ValueKey(widget.url),
        tagName: 'audio',
        onElementCreated: (element) {
          _audio = (element as web.HTMLAudioElement)
            ..controls = true
            ..preload = 'metadata'
            ..src = widget.url
            ..setAttribute('aria-label', widget.label);
          _audio!.style
            ..width = '100%'
            ..colorScheme = Theme.of(context).brightness.name;
          _setClickable(ModalRoute.isCurrentOf(context) ?? true);
        },
      ),
    );
  }
}
