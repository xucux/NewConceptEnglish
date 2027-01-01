import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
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

  Widget app() => ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      syncApiProvider.overrideWithValue(api),
    ],
    child: const MaterialApp(home: SyncPage()),
  );
}

Future<_Harness> _harness() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  return _Harness(prefs, db, FakeSyncApi());
}

Future<void> _pump(WidgetTester tester, _Harness h) async {
  await tester.binding.setSurfaceSize(const Size(800, 2000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(h.app());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('初始状态：默认关闭托管、未登录；保存地址规范化并测试连接', (WidgetTester tester) async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    await _pump(tester, h);

    expect(find.text('账号与同步'), findsOneWidget);
    expect(find.text('开启用户信息服务端托管'), findsOneWidget);
    expect(find.text('关闭时所有数据仅保存在本机，不会上传'), findsOneWidget);
    expect(find.textContaining('尚未同步'), findsOneWidget);
    // 未登录：展示登录/注册
    expect(find.byKey(const ValueKey<String>('sync-login-btn')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('sync-register-btn')), findsOneWidget);
    // 开关为关闭
    final Switch sw = tester.widget<Switch>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('sync-toggle')),
        matching: find.byType(Switch),
      ),
    );
    expect(sw.value, isFalse);

    // 保存非法地址
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      'ftp://bad',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();
    expect(find.textContaining('服务端地址格式不正确'), findsOneWidget);

    // 保存合法地址：自动补 http:// 并去掉末尾斜杠
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      ' 192.168.1.5:8080/ ',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();
    expect(h.prefs.getString(kPrefSyncServerUrl), 'http://192.168.1.5:8080');
    final TextField urlField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('sync-url-field')),
    );
    expect(urlField.controller!.text, 'http://192.168.1.5:8080');
    expect(find.textContaining('服务端地址已保存'), findsOneWidget);

    // 测试连接
    await tester.tap(find.byKey(const ValueKey<String>('sync-test-btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('服务端可用'), findsOneWidget);
  });

  testWidgets('未保存地址时无法开启托管；注册成功自动开启托管并同步本机数据；立即同步与退出登录', (
    WidgetTester tester,
  ) async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    await _pump(tester, h);

    // 无地址开启托管 → 报错
    await tester.tap(find.byKey(const ValueKey<String>('sync-toggle')));
    await tester.pumpAndSettle();
    expect(find.textContaining('请先填写并保存服务端地址'), findsOneWidget);

    // 保存地址
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      'http://server.local:8080',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();

    // 本机已有学习数据
    await h.db.customStatement(
      "INSERT INTO wordbook (lemma, display, meaning_cn, added_at) VALUES ('excuse', 'excuse', '原谅', 1700000000)",
    );

    // 注册并登录
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-username-field')),
      'tester1',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-password-field')),
      'pass1234',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-register-btn')));
    await tester.pumpAndSettle();

    expect(h.api.stateOf('tester1').length, 1);
    expect(
      h.api.stateOf('tester1').values.single.table,
      'wordbook',
    );
    expect(h.prefs.getString(kPrefSyncUsername), 'tester1');
    expect(h.prefs.getBool(kPrefSyncEnabled), isTrue);
    expect(find.text('tester1'), findsOneWidget);
    expect(find.textContaining('云端托管已开启'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('sync-logout-btn')), findsOneWidget);
    expect(find.textContaining('同步完成'), findsOneWidget);
    expect(h.prefs.getInt(kPrefSyncLastRev), greaterThan(0));

    // 本地新增一条再手动同步
    await h.db.customStatement(
      "INSERT INTO study_progress (book_id, lesson_id, last_sentence_seq, last_position_ms, completed) VALUES (1, 1, 8, 0, 0)",
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-now-btn')));
    await tester.pumpAndSettle();
    expect(h.api.stateOf('tester1').length, 2);
    expect(find.textContaining('上传 1 条'), findsOneWidget);

    // 退出登录：清登录态，本机数据保留，托管关闭
    await tester.tap(find.byKey(const ValueKey<String>('sync-logout-btn')));
    await tester.pumpAndSettle();
    expect(h.prefs.getString(kPrefSyncToken), isNull);
    expect(h.prefs.getBool(kPrefSyncEnabled), isFalse);
    expect(find.byKey(const ValueKey<String>('sync-login-btn')), findsOneWidget);
    expect(find.textContaining('已退出登录'), findsOneWidget);
    final List<dynamic> localRows = await h.db
        .customSelect('SELECT * FROM wordbook')
        .get();
    expect(localRows.length, 1);
  });

  testWidgets('登录失败提示错误；登录成功后可注销云端账号且保留本机数据', (WidgetTester tester) async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    // 预置已注册账号
    await h.api.register('http://server.local:8080', 'alice_9', 'secret99');
    await _pump(tester, h);

    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      'http://server.local:8080',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();

    // 错误密码
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-username-field')),
      'alice_9',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-password-field')),
      'wrongpass',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-login-btn')));
    await tester.pumpAndSettle();
    expect(find.text('用户名或密码错误'), findsOneWidget);
    expect(h.prefs.getString(kPrefSyncToken), isNull);

    // 正确密码登录
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-password-field')),
      'secret99',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-login-btn')));
    await tester.pumpAndSettle();
    expect(find.text('alice_9'), findsWidgets);
    expect(h.prefs.getString(kPrefSyncUsername), 'alice_9');

    // 本机有数据，注销账号需二次确认并输入密码
    await h.db.customStatement(
      "INSERT INTO wordbook (lemma, display, meaning_cn, added_at) VALUES ('keep', 'keep', '保留', 1700000000)",
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-delete-btn')));
    await tester.pumpAndSettle();
    expect(find.text('注销云端账号？'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-delete-password')),
      'secret99',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.textContaining('云端账号已注销'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('sync-login-btn')), findsOneWidget);
    expect(h.prefs.getString(kPrefSyncToken), isNull);
    // 账号已不存在：再登录失败
    await expectLater(
      h.api.login('http://server.local:8080', 'alice_9', 'secret99'),
      throwsA(isA<SyncException>()),
    );
    // 本机数据保留
    final List<dynamic> localRows = await h.db
        .customSelect('SELECT * FROM wordbook')
        .get();
    expect(localRows.length, 1);
  });

  testWidgets('服务端不可达时显示错误且不崩溃', (WidgetTester tester) async {
    final _Harness h = await _harness();
    addTearDown(h.db.close);
    await _pump(tester, h);

    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-url-field')),
      'http://server.local:8080',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-save-url')));
    await tester.pumpAndSettle();
    h.api.offline = true;

    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-username-field')),
      'bob_x',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('sync-password-field')),
      'pass1234',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sync-register-btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('无法连接到服务端'), findsOneWidget);
    expect(h.prefs.getString(kPrefSyncToken), isNull);
  });
}
