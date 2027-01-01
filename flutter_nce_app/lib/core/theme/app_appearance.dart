import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../storage/storage_providers.dart';

/// 主题风格（配色）。
enum AppThemeStyle {
  classic(
    key: 'classic',
    label: '默认',
    description: '经典蓝白，清爽高效',
    seedColor: Color(0xFF2563EB),
    lightBackground: Color(0xFFF5F7FB),
    darkBackground: Color(0xFF101418),
  ),
  mint(
    key: 'mint',
    label: '薄荷',
    description: '清新薄荷绿，柔和护眼',
    seedColor: Color(0xFF1F9D82),
    lightBackground: Color(0xFFF0FAF7),
    darkBackground: Color(0xFF0E1714),
  ),
  scroll(
    key: 'scroll',
    label: '书卷',
    description: '暖纸与陶土色，类似 Claude 的阅读氛围',
    seedColor: Color(0xFFC15F3C),
    lightBackground: Color(0xFFF7F4ED),
    darkBackground: Color(0xFF1D1A16),
  );

  const AppThemeStyle({
    required this.key,
    required this.label,
    required this.description,
    required this.seedColor,
    required this.lightBackground,
    required this.darkBackground,
  });

  final String key;
  final String label;
  final String description;
  final Color seedColor;
  final Color lightBackground;
  final Color darkBackground;

  Color backgroundFor(Brightness brightness) =>
      brightness == Brightness.light ? lightBackground : darkBackground;

  static AppThemeStyle fromKey(String? key) {
    for (final AppThemeStyle s in values) {
      if (s.key == key) return s;
    }
    return classic;
  }
}

/// 界面字体：系统默认 + 5 套随包开源字体（均随包附带许可证，可在系统「开源许可」查看）。
///
/// 字体文件位于 `assets/fonts/`，注册见 `pubspec.yaml` 的 `flutter.fonts`。
enum AppFontChoice {
  system(key: 'system', label: '系统默认', description: '跟随系统字体', fontFamily: null),
  wenkai(
    key: 'wenkai',
    label: '霞鹜文楷',
    description: 'LXGW WenKai Lite · 楷体手写风（SIL OFL 1.1）',
    fontFamily: 'LXGWWenKai',
  ),
  puhuiti(
    key: 'puhuiti',
    label: '阿里巴巴普惠体',
    description: '阿里巴巴普惠体 3.0 · 清晰现代，免费商用',
    fontFamily: 'AlibabaPuHuiTi',
  ),
  notoSans(
    key: 'noto_sans',
    label: '思源黑体',
    description: '思源黑体 / Noto Sans SC · 中性耐看（SIL OFL 1.1）',
    fontFamily: 'NotoSansSC',
  ),
  notoSerif(
    key: 'noto_serif',
    label: '思源宋体',
    description: '思源宋体 / Noto Serif SC · 书卷阅读感（SIL OFL 1.1）',
    fontFamily: 'NotoSerifSC',
  ),
  smiley(
    key: 'smiley',
    label: '得意黑',
    description: '得意黑 Smiley Sans · 斜体展示风格（SIL OFL 1.1）',
    fontFamily: 'SmileySans',
  );

  const AppFontChoice({
    required this.key,
    required this.label,
    required this.description,
    required this.fontFamily,
  });

  final String key;
  final String label;
  final String description;

  /// `ThemeData.fontFamily` 使用的字体族名；null 表示系统默认。
  final String? fontFamily;

  /// 是否为随包内置的开源字体（true 时字体文件会随 APK 分发）。
  bool get isBundled => fontFamily != null;

  static AppFontChoice fromKey(String? key) {
    for (final AppFontChoice f in values) {
      if (f.key == key) return f;
    }
    return system;
  }
}

/// 明暗模式中文标签与持久化 key。
extension ThemeModeDisplay on ThemeMode {
  String get label => switch (this) {
    ThemeMode.system => '跟随系统',
    ThemeMode.light => '浅色',
    ThemeMode.dark => '深色',
  };

  String get key => switch (this) {
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
  };

  static ThemeMode fromKey(String? key) => switch (key) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

/// 全局外观偏好：主题风格、明暗模式、界面字体。
@immutable
class AppAppearance {
  const AppAppearance({
    this.style = AppThemeStyle.classic,
    this.themeMode = ThemeMode.system,
    this.font = AppFontChoice.system,
  });

  final AppThemeStyle style;
  final ThemeMode themeMode;
  final AppFontChoice font;

  AppAppearance copyWith({
    AppThemeStyle? style,
    ThemeMode? themeMode,
    AppFontChoice? font,
  }) => AppAppearance(
    style: style ?? this.style,
    themeMode: themeMode ?? this.themeMode,
    font: font ?? this.font,
  );

  @override
  bool operator ==(Object other) =>
      other is AppAppearance &&
      other.style == style &&
      other.themeMode == themeMode &&
      other.font == font;

  @override
  int get hashCode => Object.hash(style, themeMode, font);
}

final appearanceProvider =
    NotifierProvider<AppearanceController, AppAppearance>(
      AppearanceController.new,
    );

/// 读取/保存外观偏好；`sharedPreferencesProvider` 不可用时退回默认值（测试场景）。
class AppearanceController extends Notifier<AppAppearance> {
  SharedPreferences? _prefs;

  @override
  AppAppearance build() {
    try {
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      return AppAppearance(
        style: AppThemeStyle.fromKey(prefs.getString(kPrefThemeStyle)),
        themeMode: ThemeModeDisplay.fromKey(prefs.getString(kPrefThemeMode)),
        font: AppFontChoice.fromKey(prefs.getString(kPrefFontChoice)),
      );
    } catch (_) {
      _prefs = null;
      return const AppAppearance();
    }
  }

  Future<void> setStyle(AppThemeStyle style) async {
    if (state.style == style) return;
    state = state.copyWith(style: style);
    await _persist(
      (SharedPreferences p) => p.setString(kPrefThemeStyle, style.key),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    await _persist(
      (SharedPreferences p) => p.setString(kPrefThemeMode, mode.key),
    );
  }

  Future<void> setFont(AppFontChoice font) async {
    if (state.font == font) return;
    state = state.copyWith(font: font);
    await _persist(
      (SharedPreferences p) => p.setString(kPrefFontChoice, font.key),
    );
  }

  Future<void> _persist(Future<bool> Function(SharedPreferences) write) async {
    try {
      final SharedPreferences prefs =
          _prefs ?? ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      await write(prefs);
    } catch (_) {
      // 测试/未初始化偏好存储时仅保留内存状态
    }
  }
}
