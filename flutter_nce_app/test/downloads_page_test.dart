import 'dart:io';

import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/pack_exceptions.dart';
import 'package:english_learn/core/storage/pack_models.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/downloads/application/downloads_controller.dart';
import 'package:english_learn/features/downloads/data/resource_api.dart';
import 'package:english_learn/features/downloads/presentation/downloads_page.dart';
import 'package:english_learn/features/models/application/models_controller.dart';
import 'package:english_learn/features/models/data/models_api.dart';
import 'package:english_learn/features/models/domain/asr_model_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingApi extends ResourceApi {
  @override
  Future<PackManifest> fetchManifest(String manifestUrl) async {
    throw const PackException(PackErrorCode.invalidPack, '无法连接资源服务（测试模拟）');
  }
}

class _FakeServerApi extends ResourceApi {
  final List<String> fetchedUrls = <String>[];

  @override
  Future<PackManifest> fetchManifest(String manifestUrl) async {
    fetchedUrls.add(manifestUrl);
    return const PackManifest(
      dataVersion: 3,
      books: <ManifestBook>[
        ManifestBook(
          bookId: 1,
          title: '新概念英语第1册',
          subtitle: '英语初阶',
          packUrl: 'packs/NCE1.zip',
          voices: <String>['us', 'uk'],
          sizeBytes: 1024,
          sha256: 'x',
          lessons: 72,
          sentences: 1500,
          dataVersion: 3,
        ),
      ],
    );
  }
}

class _EmptyModelsApi extends ModelsApi {
  @override
  Future<ModelsManifest> fetchModelsManifest(
    String resourceManifestUrl,
  ) async => const ModelsManifest();
}

class _OneModelApi extends ModelsApi {
  @override
  Future<ModelsManifest> fetchModelsManifest(
    String resourceManifestUrl,
  ) async => const ModelsManifest(
    models: <AsrModelInfo>[
      AsrModelInfo(
        id: 'test-model',
        role: 'shadowing_score',
        name: '跟读评分模型（测试）',
        runtime: 'sherpa-onnx',
        version: '1.0.0',
        sizeBytes: 1024,
        sha256: 'x',
        url: 'models/test-model.zip',
        description: '测试模型',
      ),
    ],
  );
}

Future<void> _switchTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(TabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPage(
  WidgetTester tester, {
  ResourceApi? api,
  ModelsApi? modelsApi,
  Map<String, Object> prefs = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final Directory dir = Directory.systemTemp.createTempSync('nce_dl_page_test_');
  addTearDown(() async {
    await db.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  await tester.binding.setSurfaceSize(const Size(800, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        resourceStorageProvider.overrideWith(
          (Ref ref) async => ResourceStorage(rootDir: dir),
        ),
        resourceApiProvider.overrideWithValue(api ?? _FailingApi()),
        modelsApiProvider.overrideWithValue(modelsApi ?? _EmptyModelsApi()),
      ],
      child: const MaterialApp(home: DownloadsPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('三子 Tab：资源地址配置、分册下载空态、本地管理', (
    WidgetTester tester,
  ) async {
    await _pumpPage(tester);

    expect(find.text('离线资源管理'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(TabBar), matching: find.text('资源地址')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(TabBar), matching: find.text('分册下载')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(TabBar), matching: find.text('本地管理')),
      findsOneWidget,
    );

    // Tab 1 资源地址：默认 GitHub 清单地址、来源切换、保存/获取按钮
    expect(find.text('跟随同步服务端'), findsOneWidget);
    expect(find.text('自定义地址'), findsOneWidget);
    expect(find.text(kDefaultManifestUrl), findsOneWidget);
    expect(find.text('获取资源列表'), findsOneWidget);
    expect(find.text('重置默认'), findsOneWidget);
    expect(find.text('仅保存地址'), findsOneWidget);
    await tester.tap(find.text('获取资源列表'));
    await tester.pumpAndSettle();
    expect(find.textContaining('无法连接资源服务'), findsOneWidget);

    // GitHub 镜像加速仍在「资源地址」Tab
    final Finder mirrorScroll = find
        .ancestor(
          of: find.text('GitHub 镜像加速'),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('GitHub 镜像加速'),
      300,
      scrollable: mirrorScroll,
    );
    expect(find.text('gh-proxy.com'), findsOneWidget);

    // Tab 2 分册下载：尚未拉取时的空态与引导
    await _switchTab(tester, '分册下载');
    expect(find.text('尚未获取资源列表'), findsOneWidget);
    expect(find.text('立即拉取'), findsOneWidget);
    expect(find.text('配置资源地址'), findsOneWidget);

    // Tab 3 本地管理：本地 zip 导入与端侧离线模型区
    await _switchTab(tester, '本地管理');
    expect(find.text('本地导入'), findsOneWidget);
    expect(find.text('导入 zip'), findsOneWidget);
    expect(find.text('端侧离线模型'), findsOneWidget);
    expect(find.textContaining('暂无可用模型'), findsOneWidget);
  });

  testWidgets('本地管理 Tab 可展示并下载端侧离线模型', (
    WidgetTester tester,
  ) async {
    await _pumpPage(tester, modelsApi: _OneModelApi());
    await _switchTab(tester, '本地管理');
    await tester.scrollUntilVisible(
      find.text('跟读评分模型（测试）'),
      300,
      scrollable: find
          .ancestor(
            of: find.text('端侧离线模型'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('端侧离线模型'), findsOneWidget);
    expect(find.text('跟读评分模型（测试）'), findsOneWidget);
    expect(find.text('下载'), findsOneWidget);
  });

  testWidgets('GitHub 镜像加速：预设切换与自定义前缀保存生效', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    final Directory dir = Directory.systemTemp.createTempSync('nce_dl_mirror_');
    addTearDown(() async {
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          appDatabaseProvider.overrideWithValue(db),
          resourceStorageProvider.overrideWith(
            (Ref ref) async => ResourceStorage(rootDir: dir),
          ),
          resourceApiProvider.overrideWithValue(_FailingApi()),
          modelsApiProvider.overrideWithValue(_EmptyModelsApi()),
        ],
        child: const MaterialApp(home: DownloadsPage()),
      ),
    );
    await tester.pumpAndSettle();
    final Finder scrollable = find
        .ancestor(
          of: find.text('GitHub 镜像加速'),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('GitHub 镜像加速'),
      300,
      scrollable: scrollable,
    );

    await tester.tap(find.text('gh-proxy.com'));
    await tester.pumpAndSettle();
    expect(sp.getString(kPrefGithubMirrorPreset), 'ghProxy');
    expect(
      find.textContaining('https://gh-proxy.com/https://github.com/'),
      findsOneWidget,
    );

    await tester.tap(find.text('自定义'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'https://mirror.example/?url={url}',
    );
    await tester.ensureVisible(find.text('保存镜像地址'));
    await tester.tap(find.text('保存镜像地址'));
    await tester.pumpAndSettle();
    expect(sp.getString(kPrefGithubMirrorPreset), 'custom');
    expect(
      sp.getString(kPrefGithubMirrorCustom),
      'https://mirror.example/?url={url}',
    );
    expect(
      find.textContaining('https://mirror.example/?url=https://github.com/'),
      findsOneWidget,
    );
  });

  testWidgets('跟随同步服务端：自动拉取服务端清单并可在分册下载 Tab 查看', (
    WidgetTester tester,
  ) async {
    final _FakeServerApi api = _FakeServerApi();
    await _pumpPage(
      tester,
      api: api,
      prefs: <String, Object>{kPrefSyncServerUrl: 'http://192.168.1.5:8080'},
    );

    // 自动跟随 sync.serverUrl，派生 manifest.json 并立即拉取
    expect(api.fetchedUrls, <String>['http://192.168.1.5:8080/manifest.json']);
    expect(find.text('http://192.168.1.5:8080'), findsOneWidget);
    expect(find.text('http://192.168.1.5:8080/manifest.json'), findsOneWidget);
    expect(find.textContaining('已拉取：数据版本 v3，共 1 册'), findsOneWidget);

    // 点击「测试并拉取」再次请求服务端
    await tester.tap(find.text('测试并拉取'));
    await tester.pumpAndSettle();
    expect(api.fetchedUrls, hasLength(2));

    // 切到「分册下载」展示服务端清单里的分册
    await _switchTab(tester, '分册下载');
    expect(find.text('可下载资源（数据版本 v3）'), findsOneWidget);
    expect(find.text('新概念英语第1册'), findsOneWidget);
    expect(find.text('下载完整包'), findsOneWidget);
  });

  testWidgets('跟随同步服务端但未设置地址：提示去账号与同步填写', (
    WidgetTester tester,
  ) async {
    final _FakeServerApi api = _FakeServerApi();
    await _pumpPage(
      tester,
      api: api,
      prefs: <String, Object>{kPrefResourceSourceMode: 'syncServer'},
    );
    expect(api.fetchedUrls, isEmpty);
    expect(find.text('未填写'), findsOneWidget);
    expect(find.text('去设置服务端地址'), findsOneWidget);
    expect(find.textContaining('尚未填写服务端地址'), findsOneWidget);
  });
}
