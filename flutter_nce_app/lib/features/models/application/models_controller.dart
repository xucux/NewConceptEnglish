import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/db/database.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/network/resource_source.dart';
import '../../../core/network/resource_url_config.dart';
import '../../../core/storage/storage_providers.dart';
import '../data/model_installer.dart';
import '../data/models_api.dart';
import '../domain/asr_model_info.dart';
import '../domain/models_state.dart';

final modelsApiProvider = Provider<ModelsApi>(
  (Ref ref) => ModelsApi(mirror: ref.watch(resourceUrlConfigProvider)),
);

final modelInstallerProvider = FutureProvider<ModelInstaller>((Ref ref) async {
  final storage = await ref.watch(resourceStorageProvider.future);
  return ModelInstaller(
    modelsDir: Directory(p.join(storage.rootDir.path, 'models')),
  );
});

final modelsControllerProvider =
    AsyncNotifierProvider<ModelsController, ModelsState>(ModelsController.new);

/// 模型中心：拉取 models/manifest.json → 合并 asr_models 表与磁盘状态 →
/// 下载（Range 续传 + 进度 + 取消）/ sha256 校验 / 解压安装 / 启停 / 删除 / 重新校验。
class ModelsController extends AsyncNotifier<ModelsState> {
  final Map<String, CancelToken> _tokens = <String, CancelToken>{};

  @override
  Future<ModelsState> build() async {
    return _load(refreshManifest: true);
  }

  ModelsState get _current => state.value ?? const ModelsState();

  void _emit(ModelsState next) {
    if (ref.mounted) state = AsyncData<ModelsState>(next);
  }

  Future<ModelsState> _load({required bool refreshManifest}) async {
    SharedPreferences prefs;
    try {
      prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      // 测试或未在 main() 预加载时退回全局实例
      prefs = await SharedPreferences.getInstance();
    }
    final String manifestUrl = readResourceSource(prefs).effectiveManifestUrl;
    List<AsrModelInfo> infos = const <AsrModelInfo>[];
    String? error;
    if (refreshManifest) {
      try {
        final ModelsManifest manifest = await ref
            .read(modelsApiProvider)
            .fetchModelsManifest(manifestUrl);
        infos = manifest.models;
      } catch (e) {
        error = '无法获取模型清单：${_friendly(e)}';
      }
    }
    final ModelInstaller installer = await ref.read(
      modelInstallerProvider.future,
    );
    final db = ref.read(appDatabaseProvider);
    final rows = await db.select(db.asrModels).get();
    final Map<String, AsrModel> byId = <String, AsrModel>{
      for (final AsrModel r in rows) r.id: r,
    };

    final List<ModelItemState> items = <ModelItemState>[];
    for (final AsrModelInfo info in infos) {
      final row = byId.remove(info.id);
      if (row == null) {
        int received = 0;
        try {
          final File part = installer.partZip(info.id);
          if (part.existsSync()) received = part.lengthSync();
        } catch (_) {
          received = 0;
        }
        items.add(
          ModelItemState(
            info: info,
            status: ModelStatus.notDownloaded,
            receivedBytes: received,
            error: received > 0 ? '存在未完成的下载，可继续下载（断点续传）' : null,
          ),
        );
        continue;
      }
      final bool ok = row.localPath != null && row.status != 'corrupt'
          ? installer.verifyQuickSync(info.id)
          : false;
      if (!ok) {
        if (row.status != 'corrupt' || row.enabled) {
          await (db.update(
            db.asrModels,
          )..where((t) => t.id.equals(info.id))).write(
            const AsrModelsCompanion(
              status: Value<String>('corrupt'),
              enabled: Value<bool>(false),
            ),
          );
        }
        items.add(
          ModelItemState(
            info: info,
            status: ModelStatus.corrupt,
            installedVersion: row.version,
            installedPath: row.localPath,
            error: '模型文件缺失或损坏，请重新下载',
          ),
        );
        continue;
      }
      items.add(
        ModelItemState(
          info: info,
          status: ModelStatus.installed,
          enabled: row.enabled,
          installedVersion: row.version,
          installedPath: row.localPath,
        ),
      );
    }
    // 清单里已下架的已安装模型仍展示，便于删除释放空间
    for (final AsrModel row in byId.values) {
      final bool ok =
          row.localPath != null && installer.verifyQuickSync(row.id);
      final AsrModelInfo info = AsrModelInfo(
        id: row.id,
        role: row.role,
        name: error != null ? '已安装模型（离线，名称未知）' : '已安装模型（清单中已移除）',
        runtime: 'sherpa-onnx',
        version: row.version,
        sizeBytes: row.sizeBytes ?? 0,
        sha256: row.sha256 ?? '',
        url: '',
      );
      items.add(
        ModelItemState(
          info: info,
          status: ok ? ModelStatus.installed : ModelStatus.corrupt,
          enabled: row.enabled && ok,
          installedVersion: row.version,
          installedPath: row.localPath,
        ),
      );
    }

    final int used = items.fold<int>(
      0,
      (int sum, ModelItemState m) => sum + (m.installed ? m.info.sizeBytes : 0),
    );
    return ModelsState(
      loading: false,
      manifestUrl: manifestUrl,
      models: items,
      error: error,
      storageUsedBytes: used,
    );
  }

  Future<void> refresh() async {
    _emit(_current.copyWith(loading: true, clearError: true));
    _emit(await _load(refreshManifest: true));
  }

  void _replaceItem(String id, ModelItemState Function(ModelItemState) fn) {
    final ModelsState s = _current;
    final List<ModelItemState> next = <ModelItemState>[
      for (final ModelItemState m in s.models)
        if (m.info.id == id) fn(m) else m,
    ];
    _emit(s.copyWith(models: next));
  }

  ModelItemState? _item(String id) {
    for (final ModelItemState m in _current.models) {
      if (m.info.id == id) return m;
    }
    return null;
  }

  /// 下载并安装模型：Range 续传 → sha256 校验 → 解压 → 落 asr_models → 自动启用。
  Future<void> download(String id) async {
    final ModelItemState? item = _item(id);
    if (item == null || _tokens.containsKey(id)) return;
    final ModelsState snapshot = _current;
    _replaceItem(
      id,
      (ModelItemState m) => m.copyWith(
        status: ModelStatus.downloading,
        progress: 0,
        receivedBytes: 0,
        clearError: true,
      ),
    );
    final CancelToken cancelToken = CancelToken();
    _tokens[id] = cancelToken;
    final ModelInstaller installer = await ref.read(
      modelInstallerProvider.future,
    );
    final AsrModelInfo info = item.info;
    try {
      await installer.tmpDir.create(recursive: true);
      final File part = installer.partZip(id);
      await ref
          .read(modelsApiProvider)
          .downloadModel(
            resourceManifestUrl: snapshot.manifestUrl,
            info: info,
            target: part,
            cancelToken: cancelToken,
            onProgress: (int received, int total) {
              if (cancelToken.isCancelled) return;
              final double? progress = total > 0
                  ? (received / total).clamp(0.0, 1.0)
                  : null;
              _replaceItem(
                id,
                (ModelItemState m) =>
                    m.copyWith(progress: progress, receivedBytes: received),
              );
            },
          );
      await installer.installFromZip(info: info, zipFile: part);
      try {
        await part.delete();
      } catch (_) {}
      final db = ref.read(appDatabaseProvider);
      await db
          .into(db.asrModels)
          .insertOnConflictUpdate(
            AsrModelsCompanion.insert(
              id: info.id,
              role: info.role,
              version: info.version,
              localPath: Value<String?>(installer.modelDir(id).path),
              sha256: Value<String?>(info.sha256),
              sizeBytes: Value<int?>(info.sizeBytes),
              status: 'downloaded',
              enabled: const Value<bool>(true),
              downloadedAt: Value<DateTime?>(DateTime.now()),
            ),
          );
      final TtsModelSpec? ttsSpec = info.tts;
      if (ttsSpec != null) {
        await db
            .into(db.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(
                key: '$kModelTtsSpecPrefix${info.id}',
                value: jsonEncode(ttsSpec.toJson()),
              ),
            );
      }
      _replaceItem(
        id,
        (ModelItemState m) => m.copyWith(
          status: ModelStatus.installed,
          enabled: true,
          installedVersion: info.version,
          installedPath: installer.modelDir(id).path,
          clearProgress: true,
          clearError: true,
        ),
      );
    } on DioException catch (e) {
      final bool cancelled =
          e.type == DioExceptionType.cancel || cancelToken.isCancelled;
      int partBytes = 0;
      try {
        final File part = installer.partZip(id);
        if (part.existsSync()) partBytes = part.lengthSync();
      } catch (_) {
        partBytes = 0;
      }
      _replaceItem(
        id,
        (ModelItemState m) => cancelled
            ? m.copyWith(
                status: ModelStatus.notDownloaded,
                progress: 0,
                receivedBytes: partBytes,
                clearProgress: true,
                clearError: true,
              )
            : m.copyWith(
                status: ModelStatus.notDownloaded,
                receivedBytes: partBytes,
                clearProgress: true,
                error: '下载失败：${_friendly(e)}（已保留断点，可重试续传）',
              ),
      );
    } catch (e) {
      _replaceItem(
        id,
        (ModelItemState m) => m.copyWith(
          status: ModelStatus.notDownloaded,
          clearProgress: true,
          error: '模型安装失败：${_friendly(e)}',
        ),
      );
    } finally {
      _tokens.remove(id);
    }
  }

  void cancelDownload(String id) {
    final CancelToken? token = _tokens[id];
    if (token != null && !token.isCancelled) token.cancel('用户取消下载');
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final ModelItemState? item = _item(id);
    if (item == null) return;
    if (enabled && (item.status != ModelStatus.installed || !item.installed)) {
      return;
    }
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.asrModels)..where((t) => t.id.equals(id))).write(
      AsrModelsCompanion(enabled: Value<bool>(enabled)),
    );
    _replaceItem(id, (ModelItemState m) => m.copyWith(enabled: enabled));
  }

  Future<void> deleteModel(String id) async {
    if (_tokens.containsKey(id)) cancelDownload(id);
    final ModelInstaller installer = await ref.read(
      modelInstallerProvider.future,
    );
    await installer.deleteModel(id);
    final db = ref.read(appDatabaseProvider);
    await (db.delete(db.asrModels)..where((t) => t.id.equals(id))).go();
    _replaceItem(id, (ModelItemState m) => ModelItemState(info: m.info));
    final int used = _current.models.fold<int>(
      0,
      (int sum, ModelItemState m) => sum + (m.installed ? m.info.sizeBytes : 0),
    );
    _emit(_current.copyWith(storageUsedBytes: used));
  }

  /// 深度校验（逐个文件重算 sha256）；失败标 corrupt 并关闭启用。
  Future<bool> verifyDeep(String id) async {
    final ModelInstaller installer = await ref.read(
      modelInstallerProvider.future,
    );
    final bool ok = await installer.verify(id, deep: true);
    final db = ref.read(appDatabaseProvider);
    if (!ok) {
      await (db.update(db.asrModels)..where((t) => t.id.equals(id))).write(
        const AsrModelsCompanion(
          status: Value<String>('corrupt'),
          enabled: Value<bool>(false),
        ),
      );
      _replaceItem(
        id,
        (ModelItemState m) => m.copyWith(
          status: ModelStatus.corrupt,
          enabled: false,
          error: '校验失败：模型文件缺失或已损坏，请删除后重新下载',
        ),
      );
    } else {
      _replaceItem(id, (ModelItemState m) => m.copyWith(clearError: true));
    }
    return ok;
  }

  static String _friendly(Object e) {
    if (e is ModelInstallException) return e.message;
    if (e is DioException) {
      return e.message ?? e.type.name;
    }
    return e.toString();
  }
}
