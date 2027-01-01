import 'package:flutter/material.dart';

import 'app_appearance.dart';

/// 主题扩展色：随「主题风格 × 明暗」变化的页面头部配色。
///
/// 课文页顶部等品牌色区域不再使用固定的蓝紫渐变，而是读取本扩展：
/// - 默认（classic）：蓝白主题的深海蓝渐变
/// - 薄荷（mint）：薄荷绿渐变
/// - 书卷（scroll）：暖纸 + 陶土色渐变
@immutable
class NcePalette extends ThemeExtension<NcePalette> {
  const NcePalette({
    required this.headerGradient,
    required this.onHeader,
    required this.headerAccent,
  });

  /// 顶部渐变（从左上到右下，3 个色标）。
  final List<Color> headerGradient;

  /// 顶部区域前景色（文字/图标）。
  final Color onHeader;

  /// 顶部强调色（装饰圆、Tab 指示条等可叠加高亮）。
  final Color headerAccent;

  static const NcePalette fallback = NcePalette(
    headerGradient: <Color>[Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)],
    onHeader: Colors.white,
    headerAccent: Color(0xFFBFDBFE),
  );

  @override
  NcePalette copyWith({
    List<Color>? headerGradient,
    Color? onHeader,
    Color? headerAccent,
  }) => NcePalette(
    headerGradient: headerGradient ?? this.headerGradient,
    onHeader: onHeader ?? this.onHeader,
    headerAccent: headerAccent ?? this.headerAccent,
  );

  @override
  NcePalette lerp(ThemeExtension<NcePalette>? other, double t) {
    if (other is! NcePalette) return this;
    final List<Color> from = headerGradient;
    final List<Color> to = other.headerGradient;
    final int n = from.length < to.length ? from.length : to.length;
    return NcePalette(
      headerGradient: <Color>[
        for (int i = 0; i < n; i++) Color.lerp(from[i], to[i], t) ?? from[i],
      ],
      onHeader: Color.lerp(onHeader, other.onHeader, t) ?? onHeader,
      headerAccent: Color.lerp(headerAccent, other.headerAccent, t) ?? headerAccent,
    );
  }
}

/// 全局主题：Material 3 + 三套配色（默认 / 薄荷 / 书卷）+ 明暗模式 + 界面字体。
abstract final class AppTheme {
  /// 默认主题种子色（沿用原型的 #2563EB 主色）。
  static const Color seedColor = Color(0xFF2563EB);

  static ThemeData get light => build(
    style: AppThemeStyle.classic,
    brightness: Brightness.light,
    font: AppFontChoice.system,
  );

  static ThemeData get dark => build(
    style: AppThemeStyle.classic,
    brightness: Brightness.dark,
    font: AppFontChoice.system,
  );

  static ThemeData build({
    required AppThemeStyle style,
    required Brightness brightness,
    AppFontChoice font = AppFontChoice.system,
  }) {
    final ColorScheme scheme = _schemeFor(style, brightness);
    final bool isLight = brightness == Brightness.light;
    final Color background = style.backgroundFor(brightness);
    final String? fontFamily = font.fontFamily;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      extensions: <ThemeExtension<dynamic>>[_paletteFor(style, brightness)],
      fontFamily: fontFamily,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isLight ? background : scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(
        thickness: 0.6,
        space: 1,
        color: scheme.outlineVariant.withValues(alpha: 0.6),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  /// 各主题风格 × 明暗的顶部品牌色（与 body/seed 同色系，避免默认蓝紫渐变与主题脱节）。
  static NcePalette _paletteFor(AppThemeStyle style, Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    switch (style) {
      case AppThemeStyle.classic:
        // 默认蓝白：深海蓝 → 品牌蓝 → 天蓝（去掉原来的紫色端点）
        return NcePalette(
          headerGradient: isLight
              ? const <Color>[Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)]
              : const <Color>[Color(0xFF0F1F4D), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
          onHeader: Colors.white,
          headerAccent: isLight ? const Color(0xFFBFDBFE) : const Color(0xFF93C5FD),
        );
      case AppThemeStyle.mint:
        // 薄荷：深青绿 → 主色薄荷绿 → 嫩绿
        return NcePalette(
          headerGradient: isLight
              ? const <Color>[Color(0xFF0B6B5A), Color(0xFF0F8A73), Color(0xFF2AA98C)]
              : const <Color>[Color(0xFF052E27), Color(0xFF0B4F43), Color(0xFF0F766E)],
          onHeader: Colors.white,
          headerAccent: isLight ? const Color(0xFFB7F0E2) : const Color(0xFF6ADDC2),
        );
      case AppThemeStyle.scroll:
        // 书卷：深陶土 → 主色陶土 → 暖橙（与暖纸背景呼应）
        return NcePalette(
          headerGradient: isLight
              ? const <Color>[Color(0xFF7A3A22), Color(0xFFB85635), Color(0xFFCC7350)]
              : const <Color>[Color(0xFF2E150C), Color(0xFF5A2D1C), Color(0xFF8A4028)],
          onHeader: Colors.white,
          headerAccent: isLight ? const Color(0xFFFFD9C9) : const Color(0xFFE59A7C),
        );
    }
  }

  static ColorScheme _schemeFor(AppThemeStyle style, Brightness brightness) {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: style.seedColor,
      brightness: brightness,
    );
    final bool isLight = brightness == Brightness.light;
    switch (style) {
      case AppThemeStyle.classic:
        return base;
      case AppThemeStyle.mint:
        if (isLight) {
          return base.copyWith(
            primary: const Color(0xFF0F8A73),
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFC5F2E5),
            onPrimaryContainer: const Color(0xFF00382D),
            secondary: const Color(0xFF4A8A7B),
            surface: const Color(0xFFFFFFFF),
            onSurface: const Color(0xFF10201C),
            onSurfaceVariant: const Color(0xFF4A5F59),
            outlineVariant: const Color(0xFFC7DED7),
          );
        }
        return base.copyWith(
          primary: const Color(0xFF6ADDC2),
          onPrimary: const Color(0xFF00382D),
          primaryContainer: const Color(0xFF0F5C4D),
          onPrimaryContainer: const Color(0xFFA8F2E2),
          surface: const Color(0xFF14211D),
          onSurface: const Color(0xFFDCE9E4),
          onSurfaceVariant: const Color(0xFFB2C9C1),
          outlineVariant: const Color(0xFF3D544D),
        );
      case AppThemeStyle.scroll:
        // 书卷：暖纸背景 + 陶土主色，类似 Claude 的阅读氛围
        if (isLight) {
          return base.copyWith(
            primary: const Color(0xFFB85635),
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFF6DCCF),
            onPrimaryContainer: const Color(0xFF5A2617),
            secondary: const Color(0xFF7C6A55),
            tertiary: const Color(0xFF6B7A56),
            surface: const Color(0xFFFFFCF6),
            onSurface: const Color(0xFF2B2620),
            onSurfaceVariant: const Color(0xFF6E6558),
            surfaceContainerHighest: const Color(0xFFEDE4D6),
            outlineVariant: const Color(0xFFD8CDBD),
          );
        }
        return base.copyWith(
          primary: const Color(0xFFE59A7C),
          onPrimary: const Color(0xFF3A1C10),
          primaryContainer: const Color(0xFF5A2D1C),
          onPrimaryContainer: const Color(0xFFFFD9C9),
          secondary: const Color(0xFFD2BFA6),
          tertiary: const Color(0xFFB8C7A2),
          surface: const Color(0xFF24201B),
          onSurface: const Color(0xFFF2EBDD),
          onSurfaceVariant: const Color(0xFFC9BFAE),
          surfaceContainerHighest: const Color(0xFF352F27),
          outlineVariant: const Color(0xFF4A4137),
        );
    }
  }
}
