import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/me/application/local_profile.dart';
import 'package:english_learn/features/me/presentation/me_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalProfileController', () {
    test('默认昵称、设置昵称去空白并持久化，空值回退默认', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);

      expect(container.read(localProfileProvider).nickname, kDefaultNickname);
      final LocalProfileController ctrl = container.read(
        localProfileProvider.notifier,
      );

      await ctrl.setNickname('  小明  ');
      expect(container.read(localProfileProvider).nickname, '小明');
      expect(sp.getString(kPrefNickname), '小明');

      await ctrl.setNickname('   ');
      expect(container.read(localProfileProvider).nickname, kDefaultNickname);
      expect(sp.getString(kPrefNickname), kDefaultNickname);
    });

    test('本地头像 data URL 持久化与清除', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);
      final LocalProfileController ctrl = container.read(
        localProfileProvider.notifier,
      );

      expect(container.read(localProfileProvider).avatarDataUrl, isNull);
      await ctrl.setAvatar('data:image/png;base64,iVBORw0KGgo=');
      expect(
        container.read(localProfileProvider).avatarDataUrl,
        'data:image/png;base64,iVBORw0KGgo=',
      );
      expect(sp.getString(kPrefAvatar), 'data:image/png;base64,iVBORw0KGgo=');
      await ctrl.setAvatar(null);
      expect(container.read(localProfileProvider).avatarDataUrl, isNull);
      expect(sp.getString(kPrefAvatar), isNull);
      // 非图片 data URL 被拒绝
      await ctrl.setAvatar('https://example.com/avatar.png');
      expect(container.read(localProfileProvider).avatarDataUrl, isNull);
    });

    test('启动时读取已保存昵称；缺少偏好存储时不抛错', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kPrefNickname: '已保存昵称',
      });
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);
      expect(container.read(localProfileProvider).nickname, '已保存昵称');

      final ProviderContainer noPrefs = ProviderContainer();
      addTearDown(noPrefs.dispose);
      expect(noPrefs.read(localProfileProvider).nickname, kDefaultNickname);
      await noPrefs.read(localProfileProvider.notifier).setNickname('本地');
      expect(noPrefs.read(localProfileProvider).nickname, '本地');
    });
  });

  testWidgets('我的页：本地账户头像/昵称展示，可编辑昵称并保存', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sp = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
        child: const MaterialApp(home: MePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我的'), findsOneWidget);
    expect(find.text(kDefaultNickname), findsOneWidget);
    expect(find.text('本地账户 · 数据仅保存在本机'), findsOneWidget);
    // 一级菜单
    expect(find.text('单词本'), findsOneWidget);
    expect(find.text('学习统计'), findsOneWidget);
    expect(find.text('数据备份与恢复'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.byTooltip('修改昵称'));
    await tester.pumpAndSettle();
    expect(find.text('编辑本地账户昵称'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '英语学习者');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('英语学习者'), findsOneWidget);
    expect(sp.getString(kPrefNickname), '英语学习者');
  });
}
