import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/core/theme/app_appearance.dart';
import 'package:english_learn/core/theme/app_theme.dart';
import 'package:english_learn/features/me/presentation/appearance_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppTheme（主题风格 / 明暗 / 字体）', () {
    test('三套主题配色不同；书卷为暖纸 + 陶土色；明暗模式生效', () {
      final ThemeData classic = AppTheme.build(
        style: AppThemeStyle.classic,
        brightness: Brightness.light,
      );
      final ThemeData mint = AppTheme.build(
        style: AppThemeStyle.mint,
        brightness: Brightness.light,
      );
      final ThemeData scroll = AppTheme.build(
        style: AppThemeStyle.scroll,
        brightness: Brightness.light,
      );
      final ThemeData scrollDark = AppTheme.build(
        style: AppThemeStyle.scroll,
        brightness: Brightness.dark,
      );

      expect(
        classic.scaffoldBackgroundColor,
        AppThemeStyle.classic.lightBackground,
      );
      expect(mint.scaffoldBackgroundColor, AppThemeStyle.mint.lightBackground);
      expect(scroll.scaffoldBackgroundColor, const Color(0xFFF7F4ED));
      expect(scroll.colorScheme.primary, const Color(0xFFB85635));
      expect(mint.colorScheme.primary, const Color(0xFF0F8A73));
      expect(scroll.colorScheme.primary, isNot(classic.colorScheme.primary));
      expect(scrollDark.brightness, Brightness.dark);
      expect(scrollDark.scaffoldBackgroundColor, const Color(0xFF1D1A16));
    });

    test('界面字体切换：系统默认 + 5 套随包开源字体映射到各自 family', () {
      final ThemeData system = AppTheme.build(
        style: AppThemeStyle.classic,
        brightness: Brightness.light,
        font: AppFontChoice.system,
      );
      expect(system.textTheme.bodyMedium?.fontFamily, isNot('LXGWWenKai'));
      expect(AppFontChoice.system.isBundled, isFalse);
      expect(AppFontChoice.system.fontFamily, isNull);

      const Map<AppFontChoice, String> expected = <AppFontChoice, String>{
        AppFontChoice.wenkai: 'LXGWWenKai',
        AppFontChoice.puhuiti: 'AlibabaPuHuiTi',
        AppFontChoice.notoSans: 'NotoSansSC',
        AppFontChoice.notoSerif: 'NotoSerifSC',
        AppFontChoice.smiley: 'SmileySans',
      };
      for (final MapEntry<AppFontChoice, String> e in expected.entries) {
        final ThemeData theme = AppTheme.build(
          style: AppThemeStyle.classic,
          brightness: Brightness.light,
          font: e.key,
        );
        expect(theme.textTheme.bodyMedium?.fontFamily, e.value);
        expect(theme.textTheme.titleLarge?.fontFamily, e.value);
        expect(e.key.isBundled, isTrue);
        expect(AppFontChoice.fromKey(e.key.key), e.key);
      }
      expect(AppFontChoice.values, hasLength(6));
    });

    test('顶部配色随主题风格切换：默认蓝/薄荷绿/书卷陶土，不再使用固定蓝紫渐变', () {
      const List<Color> legacy = <Color>[
        Color(0xFF3B82F6),
        Color(0xFF7C3AED),
      ];
      final Map<AppThemeStyle, NcePalette> palettes =
          <AppThemeStyle, NcePalette>{
            for (final AppThemeStyle s in AppThemeStyle.values)
              s: AppTheme.build(
                style: s,
                brightness: Brightness.light,
              ).extension<NcePalette>()!,
          };
      for (final NcePalette p in palettes.values) {
        expect(p.headerGradient, hasLength(3));
        expect(p.headerGradient, isNot(equals(legacy)));
        expect(p.headerGradient, isNot(contains(const Color(0xFF7C3AED))));
        expect(p.onHeader, Colors.white);
      }
      expect(
        palettes[AppThemeStyle.classic]!.headerGradient,
        isNot(equals(palettes[AppThemeStyle.mint]!.headerGradient)),
      );
      expect(
        palettes[AppThemeStyle.classic]!.headerGradient,
        isNot(equals(palettes[AppThemeStyle.scroll]!.headerGradient)),
      );
      // 书卷：渐变以陶土主色（#B85635）为中心色标
      expect(
        palettes[AppThemeStyle.scroll]!.headerGradient[1],
        const Color(0xFFB85635),
      );
      // 薄荷：渐变以薄荷主色（#0F8A73）为中心色标
      expect(
        palettes[AppThemeStyle.mint]!.headerGradient[1],
        const Color(0xFF0F8A73),
      );
      // 深色模式同样随主题变化
      final NcePalette darkScroll = AppTheme.build(
        style: AppThemeStyle.scroll,
        brightness: Brightness.dark,
      ).extension<NcePalette>()!;
      expect(
        darkScroll.headerGradient,
        isNot(equals(palettes[AppThemeStyle.scroll]!.headerGradient)),
      );
    });
  });

  group('AppearanceController 持久化', () {
    test('默认值、读写与重新读取', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(c1.dispose);
      expect(c1.read(appearanceProvider), const AppAppearance());
      expect(c1.read(appearanceProvider).style, AppThemeStyle.classic);
      expect(c1.read(appearanceProvider).themeMode, ThemeMode.system);
      expect(c1.read(appearanceProvider).font, AppFontChoice.system);

      final AppearanceController ctrl = c1.read(appearanceProvider.notifier);
      await ctrl.setStyle(AppThemeStyle.mint);
      await ctrl.setThemeMode(ThemeMode.dark);
      await ctrl.setFont(AppFontChoice.wenkai);

      expect(sp.getString(kPrefThemeStyle), 'mint');
      expect(sp.getString(kPrefThemeMode), 'dark');
      expect(sp.getString(kPrefFontChoice), 'wenkai');

      final ProviderContainer c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(c2.dispose);
      final AppAppearance restored = c2.read(appearanceProvider);
      expect(restored.style, AppThemeStyle.mint);
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.font, AppFontChoice.wenkai);
    });

    test('非法持久化值回退默认；无 SharedPreferences 时不抛错', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kPrefThemeStyle: 'unknown',
        kPrefThemeMode: 'weird',
        kPrefFontChoice: 'nope',
      });
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(c.dispose);
      expect(c.read(appearanceProvider), const AppAppearance());

      final ProviderContainer noPrefs = ProviderContainer();
      addTearDown(noPrefs.dispose);
      expect(noPrefs.read(appearanceProvider), const AppAppearance());
      // 无持久化存储时仍可更新内存状态
      await noPrefs
          .read(appearanceProvider.notifier)
          .setStyle(AppThemeStyle.scroll);
      expect(noPrefs.read(appearanceProvider).style, AppThemeStyle.scroll);
    });
  });

  group('我的页外观卡片', () {
    testWidgets('切换主题/明暗/字体即时生效并持久化', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? child) {
              final AppAppearance a = ref.watch(appearanceProvider);
              return MaterialApp(
                theme: AppTheme.build(
                  style: a.style,
                  brightness: Brightness.light,
                  font: a.font,
                ),
                darkTheme: AppTheme.build(
                  style: a.style,
                  brightness: Brightness.dark,
                  font: a.font,
                ),
                themeMode: a.themeMode,
                home: const AppearanceSettingsPage(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder scrollable = find.byType(Scrollable).first;
      expect(find.text('外观与字体'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('默认'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('默认'), findsOneWidget);
      expect(find.text('薄荷'), findsOneWidget);
      expect(find.text('书卷'), findsOneWidget);
      expect(find.text('阿里巴巴普惠体'), findsOneWidget);
      expect(find.text('思源黑体'), findsOneWidget);
      expect(find.text('思源宋体'), findsOneWidget);
      expect(find.text('得意黑'), findsOneWidget);

      await tester.tap(find.text('书卷'));
      await tester.pump();
      expect(container.read(appearanceProvider).style, AppThemeStyle.scroll);
      expect(sp.getString(kPrefThemeStyle), 'scroll');
      MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme!.colorScheme.primary, const Color(0xFFB85635));

      await tester.ensureVisible(find.text('深色'));
      await tester.tap(find.text('深色'));
      await tester.pump();
      expect(container.read(appearanceProvider).themeMode, ThemeMode.dark);
      expect(sp.getString(kPrefThemeMode), 'dark');
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(app.darkTheme!.brightness, Brightness.dark);

      await tester.ensureVisible(find.text('霞鹜文楷'));
      await tester.tap(find.text('霞鹜文楷'));
      await tester.pump();
      expect(container.read(appearanceProvider).font, AppFontChoice.wenkai);
      expect(sp.getString(kPrefFontChoice), 'wenkai');
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme!.textTheme.bodyMedium?.fontFamily, 'LXGWWenKai');
      expect(app.darkTheme!.textTheme.bodyMedium?.fontFamily, 'LXGWWenKai');

      await tester.ensureVisible(find.text('阿里巴巴普惠体'));
      await tester.tap(find.text('阿里巴巴普惠体'));
      await tester.pump();
      expect(container.read(appearanceProvider).font, AppFontChoice.puhuiti);
      expect(sp.getString(kPrefFontChoice), 'puhuiti');
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme!.textTheme.bodyMedium?.fontFamily, 'AlibabaPuHuiTi');
    });
  });
}
