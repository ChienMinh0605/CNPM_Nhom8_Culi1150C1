import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Màu sắc bản sắc cho 5 khu trưng bày theo dòng lịch sử dân tộc.
Color eraColorFor(String? code) => switch ((code ?? '').trim().toUpperCase()) {
  'KN' => const Color(0xFFB6862C), // Đồng cổ Đông Sơn
  'GT' || 'BT' => const Color(0xFF9C4A2D), // Đất nung Giao thoa
  'RB' => const Color(0xFF24564E), // Men ngọc Lý – Trần
  'VN' => const Color(0xFF5C4033), // Gỗ sơn son thời Lê
  'HT' => const Color(0xFF7A1C1C), // Đỏ son cung đình Nguyễn
  _ => dcsvCrimson,
};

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

/// Hoa văn Mặt Trống đồng Đông Sơn – Ngọc Lũ đầy đủ (Public Domain) dùng làm
/// họa tiết chìm cho banner Hero, màn hình đăng nhập và thẻ tư liệu.
class DongSonWatermark extends StatelessWidget {
  const DongSonWatermark({
    super.key,
    this.size = 320,
    this.color = dcsvGoldLight,
    this.opacity = 0.16,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            'assets/images/dongson_drum_watermark.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Họa tiết đàn Chim Lạc Đông Sơn và vòng cung đồng tâm chìm ở cánh trái Banner.
class HeroLeftChimLacWatermark extends StatelessWidget {
  const HeroLeftChimLacWatermark({super.key, this.opacity = 1.0});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Image.asset(
          'assets/images/hero_left_chim_lac.png',
          fit: BoxFit.fitHeight,
          alignment: Alignment.centerLeft,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Đường phân cách di sản: nét kẻ vàng đồng mảnh kèm điểm hình thoi giữa.
class HeritageDivider extends StatelessWidget {
  const HeritageDivider({super.key, this.color = dcsvBorder});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: color)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(width: 6, height: 6, color: dcsvGold),
          ),
        ),
        Expanded(child: Container(height: 1, color: color)),
      ],
    );
  }
}

/// Phù hiệu mã thời kỳ lịch sử (KN, GT, RB, VN, HT) mang sắc độ riêng của khu.
class EraSealBadge extends StatelessWidget {
  const EraSealBadge({super.key, required this.code, this.outlined = false});

  final String code;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final text = code.trim().toUpperCase();
    if (text.isEmpty) return const SizedBox.shrink();
    final color = eraColorFor(text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: outlined ? dcsvCardWhite.withValues(alpha: 0.92) : color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: outlined ? color : color.withValues(alpha: 0.8),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: outlined ? color : Colors.white,
        ),
      ),
    );
  }
}

/// Dấu triện mã hiện vật theo cảm hứng ấn triện đỏ son (dùng ở trang chi tiết).
class ArtifactSealStamp extends StatelessWidget {
  const ArtifactSealStamp({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    if (code.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: dcsvCrimson.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: dcsvCrimson, width: 1.2),
      ),
      child: Text(
        code,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: dcsvCrimson,
        ),
      ),
    );
  }
}

/// Nền họa tiết di sản cho thẻ khu trưng bày khi chưa tải ảnh bìa riêng.
class ZoneFallbackArtwork extends StatelessWidget {
  const ZoneFallbackArtwork({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final base = eraColorFor(code);
    final deep = Color.lerp(base, dcsvTimber, 0.52) ?? dcsvTimber;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, deep],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            right: -36,
            bottom: -36,
            child: DongSonWatermark(
              size: 164,
              color: dcsvGoldLight,
              opacity: 0.24,
            ),
          ),
          Center(
            child: DongSonEmblem(
              size: 52,
              backgroundColor: deep.withValues(alpha: 0.65),
              goldColor: dcsvGoldLight,
            ),
          ),
        ],
      ),
    );
  }
}
