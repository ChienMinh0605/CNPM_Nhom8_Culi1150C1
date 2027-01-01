import 'package:material_ui/material_ui.dart';

/// Bảng màu di sản "Đỏ Son & Hoàng Thành" – Bảo tàng Dòng chảy Sử Việt.
const Color dcsvCrimson = Color(0xFF7A1C1C);
const Color dcsvCrimsonDeep = Color(0xFF4A1113);
const Color dcsvTimber = Color(0xFF261714);
const Color dcsvSidebarBg = Color(0xFF2C1515);
const Color dcsvGold = Color(0xFFB6862C);
const Color dcsvGoldLight = Color(0xFFE6C06E);
const Color dcsvJade = Color(0xFF24564E);
const Color dcsvParchment = Color(0xFFF6F2EA);
const Color dcsvSurfaceWarm = Color(0xFFEFE8DA);
const Color dcsvCardWhite = Color(0xFFFFFDF9);
const Color dcsvInk = Color(0xFF221A16);
const Color dcsvInkMuted = Color(0xFF63564C);
const Color dcsvBorder = Color(0xFFDFD5C5);

/// Giữ tên token cũ làm alias để tương thích các màn hình hiện hữu.
const Color dcsvNavy = dcsvCrimson;
const Color dcsvAmber = dcsvGold;

const String dcsvSerifFont = 'NotoSerifDisplay';
const String dcsvSansFont = 'BeVietnamPro';

/// Kiểu chữ tiêu đề có chân (Noto Serif Display) đồng nhất trên toàn ứng dụng.
TextStyle serifHeading(
  TextStyle? base, {
  Color? color,
  double? fontSize,
  FontWeight fontWeight = FontWeight.w700,
  double? height,
}) => (base ?? const TextStyle()).copyWith(
  fontFamily: dcsvSerifFont,
  color: color ?? dcsvInk,
  fontSize: fontSize,
  fontWeight: fontWeight,
  height: height,
);

ThemeData buildTheme() {
  // Bảng màu di sản lấy cảm hứng từ kiến trúc bảo tàng lịch sử Việt Nam:
  // nền vôi vữa ấm, thẻ trắng ngà, đỏ son Hoàng thành, vàng hoàng lưu ly.
  final scheme = ColorScheme.fromSeed(seedColor: dcsvCrimson).copyWith(
    primary: dcsvCrimson,
    onPrimary: Colors.white,
    secondary: dcsvGold,
    onSecondary: Colors.white,
    tertiary: dcsvJade,
    onTertiary: Colors.white,
    surface: dcsvCardWhite,
    onSurface: dcsvInk,
    onSurfaceVariant: dcsvInkMuted,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: dcsvCardWhite,
    surfaceContainerLow: dcsvCardWhite,
    surfaceContainer: dcsvCardWhite,
    surfaceContainerHigh: dcsvSurfaceWarm,
    surfaceContainerHighest: dcsvParchment,
    outline: dcsvBorder,
    outlineVariant: dcsvBorder,
  );
  final baseTheme = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: dcsvSansFont,
  );
  final baseText = baseTheme.textTheme;
  final heritageText = baseText.copyWith(
    displayLarge: serifHeading(baseText.displayLarge),
    displayMedium: serifHeading(baseText.displayMedium),
    displaySmall: serifHeading(baseText.displaySmall),
    headlineLarge: serifHeading(baseText.headlineLarge),
    headlineMedium: serifHeading(baseText.headlineMedium),
    headlineSmall: serifHeading(baseText.headlineSmall),
    titleLarge: serifHeading(baseText.titleLarge),
  );

  return baseTheme.copyWith(
    textTheme: heritageText,
    scaffoldBackgroundColor: dcsvParchment,
    appBarTheme: const AppBarTheme(
      backgroundColor: dcsvCardWhite,
      foregroundColor: dcsvInk,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dcsvCardWhite,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: dcsvBorder),
      ),
    ),
    dividerTheme: const DividerThemeData(color: dcsvBorder),
    chipTheme: baseTheme.chipTheme.copyWith(
      backgroundColor: dcsvSurfaceWarm,
      side: const BorderSide(color: dcsvBorder),
      labelStyle: const TextStyle(
        fontFamily: dcsvSansFont,
        color: dcsvInk,
        fontSize: 12,
      ),
    ),
    tabBarTheme: const TabBarThemeData(
      indicatorColor: dcsvGold,
      labelColor: dcsvCrimson,
      unselectedLabelColor: dcsvInkMuted,
      dividerColor: dcsvBorder,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dcsvCrimson,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: dcsvCrimson,
        side: const BorderSide(color: dcsvBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dcsvBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dcsvBorder),
      ),
    ),
  );
}
