import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Huy hiệu Mặt Trống đồng Đông Sơn tinh xảo (tư liệu Trống đồng Ngọc Lũ
/// Public Domain), sắc nét ở mọi kích thước.
class DongSonEmblem extends StatelessWidget {
  const DongSonEmblem({
    super.key,
    this.size = 38,
    this.backgroundColor = dcsvCrimson,
    this.goldColor = dcsvGoldLight,
  });

  final double size;
  final Color backgroundColor;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/logo_trong_dong.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: backgroundColor,
            border: Border.all(color: goldColor, width: 1.5),
          ),
        ),
      ),
    );
  }
}
