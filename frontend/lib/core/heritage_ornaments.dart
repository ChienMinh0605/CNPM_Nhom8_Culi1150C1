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

/// Huy hiệu Mặt trời Đông Sơn 12 tia tối giản, vẽ vector sắc nét mọi cỡ.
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(color: goldColor, width: size >= 40 ? 2 : 1.5),
      ),
      child: CustomPaint(
        painter: _DongSonSunPainter(
          color: goldColor,
          centerFill: backgroundColor,
          rays: 12,
        ),
      ),
    );
  }
}

/// Hoa văn vòng đồng tâm & tia mặt trời Đông Sơn chìm làm nền Hero / thẻ khu.
class DongSonWatermark extends StatelessWidget {
  const DongSonWatermark({
    super.key,
    this.size = 320,
    this.color = dcsvGoldLight,
    this.opacity = 0.12,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DongSonWatermarkPainter(
            color: color.withValues(alpha: opacity),
          ),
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

class _DongSonSunPainter extends CustomPainter {
  const _DongSonSunPainter({
    required this.color,
    required this.centerFill,
    required this.rays,
  });

  final Color color;
  final Color centerFill;
  final int rays;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final outer = radius * 0.78;
    final inner = radius * 0.36;

    final path = Path();
    for (var i = 0; i < rays * 2; i++) {
      final r = i.isEven ? outer : inner;
      final angle = (i * math.pi / rays) - math.pi / 2;
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(center, radius * 0.24, Paint()..color = centerFill);
    canvas.drawCircle(
      center,
      radius * 0.24,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, size.shortestSide * 0.045),
    );
  }

  @override
  bool shouldRepaint(covariant _DongSonSunPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.centerFill != centerFill ||
      oldDelegate.rays != rays;
}

class _DongSonWatermarkPainter extends CustomPainter {
  const _DongSonWatermarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final factor in [0.95, 0.78, 0.56, 0.30]) {
      canvas.drawCircle(center, r * factor, stroke);
    }

    // 16 tia mặt trời tỏa từ tâm vòng trong ra vòng ngoài.
    const rays = 16;
    for (var i = 0; i < rays; i++) {
      final a = i * 2 * math.pi / rays;
      final p1 = Offset(
        center.dx + r * 0.30 * math.cos(a),
        center.dy + r * 0.30 * math.sin(a),
      );
      final p2 = Offset(
        center.dx + r * 0.56 * math.cos(a),
        center.dy + r * 0.56 * math.sin(a),
      );
      canvas.drawLine(p1, p2, stroke);
    }

    // Các chấm răng cưa gợi họa tiết mặt trống đồng trên vành ngoài.
    final dotPaint = Paint()..color = color;
    const dots = 32;
    for (var i = 0; i < dots; i++) {
      final a = i * 2 * math.pi / dots;
      final pt = Offset(
        center.dx + r * 0.865 * math.cos(a),
        center.dy + r * 0.865 * math.sin(a),
      );
      canvas.drawCircle(pt, math.max(1.2, r * 0.014), dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DongSonWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
