import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Giao diện cổng công khai lấy từ tranh sơn mài: nền nâu cánh gián để hiện vật là thứ
/// sáng nhất, đỏ son cho việc mua vé, vàng thếp cho chi tiết nhỏ, vỏ trứng cho chữ
/// và cho trang giấy của bài đọc dài. Trang quản trị vẫn dùng [buildTheme].
const Color lacquer = Color(0xFF281E19);
const Color lacquerRaised = Color(0xFF362922);
const Color lacquerLine = Color(0xFF5B4A3F);
const Color cinnabar = Color(0xFFB5271D);
const Color goldLeaf = Color(0xFFD8AB4A);
const Color eggshell = Color(0xFFF3EBDB);
const Color eggshellMuted = Color(0xFFBDB09B);

/// Đưa ảnh chụp ở nhiều nơi về cùng một tông: chỗ đen nhất thành màu nền, chỗ trắng
/// nhất thành màu vỏ trứng, để ảnh nền trắng không chói cạnh ảnh nền tối.
const ColorFilter lacquerTone = ColorFilter.matrix([
  0.769, 0, 0, 0, 40, //
  0, 0.769, 0, 0, 30, //
  0, 0, 0.718, 0, 25, //
  0, 0, 0, 1, 0,
]);

/// Chữ tiêu đề của cổng công khai (Trirong), nét mảnh khi cỡ lớn.
TextStyle galleryHeading(
  TextStyle? base, {
  Color? color,
  double? fontSize,
  double? height,
}) {
  final size = fontSize ?? base?.fontSize ?? 24;
  return (base ?? const TextStyle()).copyWith(
    fontFamily: 'Trirong',
    color: color,
    fontSize: size,
    fontWeight: size >= 28 ? FontWeight.w300 : FontWeight.w400,
    height: height ?? (size >= 28 ? 1.15 : 1.3),
    letterSpacing: 0,
  );
}

/// Màu của từng thời kỳ trên nền then, lấy từ chất liệu tiêu biểu của thời đó.
Color eraTone(String? code) => switch ((code ?? '').trim().toUpperCase()) {
  'KN' => const Color(0xFF6FAF9F), // đồng xanh gỉ Đông Sơn
  'GT' || 'BT' => const Color(0xFFDB7B4F), // đất nung, sa thạch
  'RB' => const Color(0xFFB3C79C), // men ngọc Lý – Trần
  'VN' => const Color(0xFF8FA8E6), // gốm hoa lam thời Lê
  'HT' => goldLeaf, // ấn vàng triều Nguyễn
  _ => eggshell,
};

/// Nền then: trang chủ, khu, hiện vật, dòng thời gian, triển lãm.
final ThemeData lacquerTheme = _portalTheme(
  const ColorScheme.dark(
    primary: goldLeaf,
    onPrimary: lacquer,
    secondary: goldLeaf,
    onSecondary: lacquer,
    error: Color(0xFFFF9C8A),
    onError: lacquer,
    surface: lacquer,
    onSurface: eggshell,
    onSurfaceVariant: eggshellMuted,
    surfaceContainerLow: lacquerRaised,
    surfaceContainer: lacquerRaised,
    surfaceContainerHigh: lacquerRaised,
    surfaceContainerHighest: lacquerRaised,
    // Viền nút và ô nhập đạt tương phản 3:1 trên nền then.
    outline: Color(0xFF8F7A6A),
    outlineVariant: lacquerLine,
  ),
  button: eggshell,
  onButton: lacquer,
  field: lacquerRaised,
);

/// Nền giấy: bài đọc, mua vé, thông tin tham quan, khung trợ lý.
final ThemeData paperTheme = _portalTheme(
  const ColorScheme.light(
    primary: cinnabar,
    onPrimary: Colors.white,
    secondary: dcsvGold,
    onSecondary: Colors.white,
    surface: dcsvCardWhite,
    onSurface: dcsvInk,
    onSurfaceVariant: dcsvInkMuted,
    surfaceContainerHigh: dcsvSurfaceWarm,
    surfaceContainerHighest: dcsvSurfaceWarm,
    outline: Color(0xFFCFC2AC),
    outlineVariant: dcsvBorder,
  ),
  button: cinnabar,
  onButton: Colors.white,
  field: Colors.white,
);

ThemeData _portalTheme(
  ColorScheme scheme, {
  required Color button,
  required Color onButton,
  required Color field,
}) {
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: dcsvSansFont,
    scaffoldBackgroundColor: scheme.brightness == Brightness.dark
        ? lacquer
        : eggshell,
  );
  final text = base.textTheme;
  // Cỡ chữ do Flutter gán sau theo ngôn ngữ, ở đây chỉ đổi phông và độ đậm.
  TextStyle? heading(TextStyle? style, [FontWeight weight = FontWeight.w300]) =>
      style?.copyWith(fontFamily: 'Trirong', fontWeight: weight);
  const square = RoundedRectangleBorder();
  const padding = EdgeInsets.symmetric(horizontal: 22, vertical: 16);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: scheme.outline),
  );
  return base.copyWith(
    textTheme: text.copyWith(
      displayLarge: heading(text.displayLarge),
      displayMedium: heading(text.displayMedium),
      displaySmall: heading(text.displaySmall),
      headlineLarge: heading(text.headlineLarge),
      headlineMedium: heading(text.headlineMedium),
      headlineSmall: heading(text.headlineSmall, FontWeight.w400),
      titleLarge: heading(text.titleLarge, FontWeight.w400),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.brightness == Brightness.dark
          ? lacquerRaised
          : scheme.surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.transparent,
      selectedColor: button,
      side: BorderSide(color: scheme.outline),
      shape: square,
      labelStyle: TextStyle(
        fontFamily: dcsvSansFont,
        fontSize: 14,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? onButton
              : scheme.onSurface,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: button,
        foregroundColor: onButton,
        shape: square,
        padding: padding,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline),
        shape: square,
        padding: padding,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        shape: square,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: field,
      border: border,
      enabledBorder: border,
    ),
  );
}
