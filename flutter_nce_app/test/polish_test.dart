import 'dart:io';

import 'package:drift/native.dart';
import 'package:english_learn/app/router.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/features/models/application/models_controller.dart';
import 'package:english_learn/features/models/data/models_api.dart';
import 'package:english_learn/features/models/domain/asr_model_info.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/me/application/version_check.dart';
import 'package:english_learn/features/me/presentation/agreement_page.dart';
import 'package:english_learn/features/me/presentation/feedback_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<VersionCheckResult> _check(
  Map<String, dynamic>? manifest, {
  String current = '0.2.0',
}) {
  return const DefaultVersionCheckService().check(
    currentVersion: current,
    manifestUrl: 'http://example/manifest.json',
    fetchManifestJson: (String url) async => manifest,
  );
}

class _EmptyModelsApi extends ModelsApi {
  @override
  Future<ModelsManifest> fetchModelsManifest(
    String resourceManifestUrl,
  ) async => const ModelsManifest();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('版本检查', () {
    test('compareVersions 语义比较', () {
      expect(compareVersions('1.2.0', '1.10.0'), lessThan(0));
      expect(compareVersions('0.2.0+2', '0.2.0'), 0);
      expect(compareVersions('2.0', '1.9.9'), greaterThan(0));
    });

    test('已是最新 / 有新版本 / 连接失败', () async {
      final VersionCheckResult up = await _check(<String, dynamic>{
        'minAppVersion': '0.1.0',
      });
      expect(up.status, VersionCheckStatus.upToDate);
      expect(up.message, contains('最新版本'));

      final VersionCheckResult update = await _check(<String, dynamic>{
        'minAppVersion': '0.1.0',
        'latestAppVersion': '0.3.0',
      });
      expect(update.status, VersionCheckStatus.updateAvailable);
      expect(update.latestVersion, '0.3.0');

      final VersionCheckResult failed = await _check(null);
      expect(failed.status, VersionCheckStatus.failed);
      expect(failed.message, contains('无法连接'));
    });

    test('当前版本过低（低于 minAppVersion）提示更新', () async {
      final VersionCheckResult r = await _check(<String, dynamic>{
        'minAppVersion': '0.3.0',
      }, current: '0.2.0');
      expect(r.status, VersionCheckStatus.updateAvailable);
    });
  });

  group('意见反馈本地存储与页面', () {
    test('FeedbackStore 追加/读取/上限', () async {
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final FeedbackStore store = FeedbackStore(sp);
      await store.append(type: '功能建议', content: '希望支持倍速更多档位');
      await store.append(
        type: '播放',
        content: '英音第 3 课后半段不同步',
        contact: 'a@b.c',
      );
      final List<Map<String, dynamic>> all = store.loadAll();
      expect(all, hasLength(2));
      expect(all.first['content'], '英音第 3 课后半段不同步');
      expect(all.first['contact'], 'a@b.c');
      expect(all.last['type'], '功能建议');
    });

    testWidgets('FeedbackPage 提交后保存到本机并弹出确认', (WidgetTester tester) async {
      late SharedPreferences sp;
      await tester.runAsync(() async {
        sp = await SharedPreferences.getInstance();
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
          child: const MaterialApp(home: FeedbackPage()),
        ),
      );
      await tester.pump();
      // 内容太短被拦截
      await tester.enterText(find.byType(TextField).first, '短');
      await tester.tap(find.text('提交反馈'));
      await tester.pump();
      expect(find.textContaining('至少填写 5 个字'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));

      // 正常提交
      await tester.enterText(find.byType(TextField).first, '跟读评分很准，希望增加整课跟读');
      await tester.enterText(find.byType(TextField).last, 'user@test.com');
      await tester.tap(find.text('提交反馈'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('反馈已记录'), findsOneWidget);
      expect(find.textContaining('已保存到本机（共 1 条）'), findsOneWidget);
      expect(find.textContaining('联系方式：user@test.com'), findsWidgets);
      expect(FeedbackStore(sp).loadAll().single['content'], contains('整课跟读'));
      await tester.tap(find.text('关闭'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('本机反馈记录'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('用户协议页', () {
    testWidgets('展示协议分节与开源许可入口', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: AgreementPage()));
      expect(find.text('用户协议与隐私说明'), findsOneWidget);
      expect(find.text('一、应用说明'), findsOneWidget);
      expect(find.textContaining('麦克风仅在用户主动点击'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('不等同于专业发音评测'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('不等同于专业发音评测'), findsOneWidget);
      expect(find.text('四、可选的云端托管与同步'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('查看开源许可'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('查看开源许可'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });
  });

  group('我的页入口', () {
    testWidgets('模型中心 / 意见反馈 / 用户协议 / 检查更新入口直连', (WidgetTester tester) async {
      late SharedPreferences sp;
      late AppDatabase db;
      late Directory dir;
      await tester.runAsync(() async {
        sp = await SharedPreferences.getInstance();
        db = AppDatabase(NativeDatabase.memory());
        dir = Directory.systemTemp.createTempSync('nce_polish_test_');
      });
      addTearDown(() async {
        await db.close();
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final GoRouter router = createAppRouter(initialLocation: '/me');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sp),
            appDatabaseProvider.overrideWithValue(db),
            resourceStorageProvider.overrideWith(
              (Ref ref) async => ResourceStorage(rootDir: dir),
            ),
            modelsApiProvider.overrideWithValue(_EmptyModelsApi()),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('单词本'), findsOneWidget);
      expect(find.text('数据备份与恢复'), findsOneWidget);
      expect(find.text('账号与同步'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('设置'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      // 再上滑一点，避免入口被底部导航栏遮挡
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await tester.pumpAndSettle();
      await tester.tap(find.text('设置'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('模型中心'), findsWidgets);
      final Finder scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('意见反馈'),
        300,
        scrollable: scrollable,
      );
      expect(find.text('意见反馈'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('用户协议与隐私说明'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('用户协议与隐私说明'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('检查更新'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('检查更新'), findsOneWidget);
      expect(find.textContaining(kAppVersion), findsWidgets);

      // 返回顶部后进入模型中心（无网络时展示错误/空态，但路由可达、返回正常）
      await tester.drag(scrollable, const Offset(0, 1200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('模型中心').first);
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      expect(find.text('模型中心'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });
  });
}
