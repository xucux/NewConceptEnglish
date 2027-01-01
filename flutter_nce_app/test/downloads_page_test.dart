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

void main() {
  testWidgets('离线资源管理页：地址输入、本地导入按钮、获取失败提示', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    final Directory dir = Directory.systemTemp.createTempSync(
      'nce_dl_page_test_',
    );
    addTearDown(() async {
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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

    expect(find.text('离线资源管理'), findsOneWidget);
    expect(find.text('获取资源列表'), findsOneWidget);
    expect(find.text('重置默认'), findsOneWidget);
    expect(find.text('仅保存地址'), findsOneWidget);
    // 默认地址预填在输入框
    expect(find.text(kDefaultManifestUrl), findsOneWidget);
    // 获取资源列表失败 → 页面展示错误提示
    await tester.tap(find.text('获取资源列表'));
    await tester.pumpAndSettle();
    expect(find.textContaining('无法连接资源服务'), findsOneWidget);

    // GitHub 镜像加速区与本地导入按钮在下方
    await tester.scrollUntilVisible(
      find.text('GitHub 镜像加速'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('GitHub 镜像加速'), findsOneWidget);
    expect(find.text('gh-proxy.com'), findsOneWidget);
    expect(find.text('仅保存地址'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('导入 zip'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('导入 zip'), findsOneWidget);

    // 尚未拉取清单时的引导文案
    await tester.scrollUntilVisible(
      find.textContaining('点击「获取资源列表」'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('点击「获取资源列表」'), findsOneWidget);

    // 离线资源管理内包含端侧离线模型下载区
    await tester.scrollUntilVisible(
      find.text('端侧离线模型'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('端侧离线模型'), findsOneWidget);
    expect(find.textContaining('暂无可用模型'), findsOneWidget);
  });

  testWidgets('离线资源管理页可展示并下载端侧离线模型', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    final Directory dir = Directory.systemTemp.createTempSync('nce_dl_models_');
    addTearDown(() async {
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          resourceStorageProvider.overrideWith(
            (Ref ref) async => ResourceStorage(rootDir: dir),
          ),
          resourceApiProvider.overrideWithValue(_FailingApi()),
          modelsApiProvider.overrideWithValue(_OneModelApi()),
        ],
        child: const MaterialApp(home: DownloadsPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('跟读评分模型（测试）'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('端侧离线模型'), findsOneWidget);
    expect(find.text('跟读评分模型（测试）'), findsOneWidget);
    expect(find.text('下载'), findsOneWidget);
  });

  testWidgets('GitHub 镜像加速：预设切换与自定义前缀保存生效', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    final Directory dir = Directory.systemTemp.createTempSync('nce_dl_mirror_');
    addTearDown(() async {
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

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
    final Finder scrollable = find.byType(Scrollable).first;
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
}
