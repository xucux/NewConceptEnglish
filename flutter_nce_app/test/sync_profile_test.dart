import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/network/resource_source.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/me/presentation/avatar_image.dart';
import 'package:english_learn/features/me/presentation/me_page.dart';
import 'package:english_learn/features/sync/application/sync_controller.dart';
import 'package:english_learn/features/sync/domain/sync_models.dart';
import 'package:english_learn/features/sync/presentation/sync_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_sync_api.dart';

class _Harness {
  _Harness(this.prefs, this.db, this.api);

  final SharedPreferences prefs;
  final AppDatabase db;
  final FakeSyncApi api;

  ProviderContainer container() => ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          syncApiProvider.overrideWithValue(api),
        ],
      );

  Widget app(Widget home) => ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          syncApiProvider.overrideWithValue(api),
        ],
        child: MaterialApp(home: home),
      );
}

Future<_Harness> _harness() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  return _Harness(prefs, db, FakeSyncApi());
}

void main() {
  test('注册带昵称 → 更新昵称/头像 → 跨设备刷新 → 清除头像', () async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    final ProviderContainer c = h.container();
    addTearDown(c.dispose);
    final SyncController ctrl = c.read(syncControllerProvider.notifier);

    await ctrl.saveServerUrl('http://server.local:8080');
    SyncState s = c.read(syncControllerProvider).value!;
    expect(s.serverInfo?.service, 'nce-server');
    expect(s.message, contains('服务端地址已保存'));

    expect(await ctrl.register('alice', 'pass1234', nickname: '爱丽丝'), isTrue);
    s = c.read(syncControllerProvider).value!;
    expect(s.user?.nickname, '爱丽丝');
    expect(s.displayName, '爱丽丝');
    expect(s.user?.avatarUrl(s.serverUrl), isNull);
    expect(h.prefs.getString(kPrefSyncUser), contains('爱丽丝'));
    expect(h.prefs.getString(kPrefSyncUsername), 'alice');

    const String avatar = 'data:image/png;base64,iVBORw0KGgo=';
    expect(
      await ctrl.updateProfile(nickname: '小爱', avatarDataUrl: avatar),
      isTrue,
    );
    s = c.read(syncControllerProvider).value!;
    expect(s.user?.nickname, '小爱');
    expect(s.user?.hasAvatar, isTrue);
    expect(
      s.user?.avatarUrl(s.serverUrl),
      'http://server.local:8080/api/v1/me/avatar?v=1',
    );
    expect(h.api.avatarOf('alice'), avatar);

    // 另一台设备修改了昵称，当前设备刷新后对齐
    final String token = h.prefs.getString(kPrefSyncToken)!;
    await h.api.updateProfile(s.serverUrl, token, nickname: '云端的爱');
    expect(await ctrl.refreshProfile(), isTrue);
    expect(c.read(syncControllerProvider).value!.displayName, '云端的爱');

    // 清除头像
    expect(await ctrl.updateProfile(clearAvatar: true), isTrue);
    s = c.read(syncControllerProvider).value!;
    expect(s.user?.hasAvatar, isFalse);
    expect(h.api.avatarOf('alice'), isNull);
  });

  test('更换服务端地址会退出登录、清空游标并重新检测连通性', () async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    final ProviderContainer c = h.container();
    addTearDown(c.dispose);
    final SyncController ctrl = c.read(syncControllerProvider.notifier);

    await ctrl.saveServerUrl('http://server.local:8080');
    await h.db.customStatement(
      "INSERT INTO wordbook (lemma, display, meaning_cn, added_at) VALUES ('excuse', 'excuse', '原谅', 1700000000)",
    );
    expect(await ctrl.register('alice', 'pass1234'), isTrue);
    expect(h.prefs.getInt(kPrefSyncLastRev), greaterThan(0));

    await ctrl.saveServerUrl('http://other.local:9090');
    final SyncState s = c.read(syncControllerProvider).value!;
    expect(s.serverUrl, 'http://other.local:9090');
    expect(s.loggedIn, isFalse);
    expect(s.enabled, isFalse);
    expect(s.user, isNull);
    expect(s.lastRev, 0);
    expect(s.serverInfo?.service, 'nce-server');
    expect(s.message, contains('服务端地址已保存'));
    expect(h.prefs.getString(kPrefSyncToken), isNull);
    expect(
      readResourceSource(h.prefs).effectiveManifestUrl,
      'http://other.local:9090/manifest.json',
    );
    // 本机学习数据不受影响
    final List<dynamic> rows = await h.db.customSelect('SELECT * FROM wordbook').get();
    expect(rows.length, 1);
  });

  test('更新资料遇到 401 时自动清除登录态', () async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    final ProviderContainer c = h.container();
    addTearDown(c.dispose);
    final SyncController ctrl = c.read(syncControllerProvider.notifier);

    await ctrl.saveServerUrl('http://server.local:8080');
    expect(await ctrl.register('alice', 'pass1234'), isTrue);
    final String token = h.prefs.getString(kPrefSyncToken)!;
    await h.api.logout('http://server.local:8080', token);

    expect(await ctrl.updateProfile(nickname: '已失效'), isFalse);
    final SyncState s = c.read(syncControllerProvider).value!;
    expect(s.loggedIn, isFalse);
    expect(s.error, contains('登录已过期'));
  });

  testWidgets('同步页注册填昵称→编辑资料弹窗改昵称；我的页展示云端昵称与头像', (
    WidgetTester tester,
  ) async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(h.app(const SyncPage()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      'http://server.local:8080',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-nickname-field')),
      '小明',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-username-field')),
      'xiaoming',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-password-field')),
      'pass1234',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-register-btn')));
    await tester.pumpAndSettle();
    expect(find.text('小明'), findsWidgets);
    final SyncUser user = await h.api.me(
      'http://server.local:8080',
      h.prefs.getString(kPrefSyncToken)!,
    );
    expect(user.nickname, '小明');

    // 通过编辑资料弹窗改昵称
    await tester.tap(find.byKey(const ValueKey<String>('sync-edit-profile')));
    await tester.pumpAndSettle();
    expect(find.text('编辑云端账号资料'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey<String>('profile-nickname-field')),
      '云端小明',
    );
    await tester.tap(find.byKey(const ValueKey<String>('profile-save')));
    await tester.pumpAndSettle();
    expect(find.text('云端小明'), findsWidgets);

    // 上传头像后，「我的」页展示云端昵称与带鉴权头的网络头像
    final ProviderContainer avatarContainer = h.container();
    final bool okAvatar = await avatarContainer.read(syncControllerProvider.notifier).updateProfile(
            avatarDataUrl: 'data:image/png;base64,iVBORw0KGgo=',
          );
    expect(okAvatar, isTrue, reason: 'error=${avatarContainer.read(syncControllerProvider).value?.error}');
    expect(h.prefs.getString(kPrefSyncUser), contains('"avatarVersion":1'));
    // 换一个全新的 ProviderScope，模拟重新启动应用后从偏好恢复云端资料
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    await tester.pumpWidget(h.app(const MePage()));
    await tester.pumpAndSettle();
    expect(find.text('云端小明'), findsOneWidget);
    expect(find.text('云端账号 · xiaoming'), findsOneWidget);
    final AvatarImage avatar = tester.widget<AvatarImage>(
      find.byKey(const ValueKey<String>('me-avatar')),
    );
    expect(
      avatar.cloudUrl,
      'http://server.local:8080/api/v1/me/avatar?v=1',
    );
    final Image img = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('me-avatar')),
        matching: find.byType(Image),
      ),
    );
    expect((img.image as NetworkImage).headers!['Authorization'],
        'Bearer ${h.prefs.getString(kPrefSyncToken)}');
  });
}
