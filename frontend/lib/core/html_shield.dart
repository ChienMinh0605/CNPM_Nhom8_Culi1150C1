import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

/// Lớp chắn cho thứ nổi trên trang (khung chat, ngăn menu). Trình phát âm thanh là
/// thẻ HTML thật nằm dưới, không có lớp này thì cú bấm xuyên qua tới nó.
class HtmlShield extends StatelessWidget {
  const HtmlShield({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => kIsWeb
      ? Stack(
          children: [
            Positioned.fill(child: HtmlElementView.fromTagName(tagName: 'div')),
            child,
          ],
        )
      : child;
}
