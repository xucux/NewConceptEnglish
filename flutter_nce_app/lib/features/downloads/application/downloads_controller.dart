import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/network/resource_source.dart';
import '../../../core/network/resource_url_config.dart';
import '../../../core/storage/hash_util.dart';
import '../../../core/storage/pack_exceptions.dart';
import '../../../core/storage/pack_installer.dart';
import '../../../core/storage/pack_models.dart';
import '../../../core/storage/resource_storage.dart';
import '../../../core/storage/storage_providers.dart';
import '../../books/application/books_providers.dart';
import '../data/resource_api.dart';
import 'downloads_state.dart';

export '../../../core/storage/storage_providers.dart'
    show resourceStorageProvider;

final packInstallerProvider = FutureProvider<PackInstaller>(
  (Ref ref) async => PackInstaller(
    db: ref.watch(appDatabaseProvider),
    storage: await ref.watch(resourceStorageProvider.future),
  ),
);

final resourceApiProvider = Provider<ResourceApi>(
  (Ref ref) => ResourceApi(mirror: ref.watch(resourceUrlConfigProvider)),
);

final downloadsControllerProvider =
    AsyncNotifierProvider<DownloadsController, DownloadsState>(
      DownloadsController.new,
    );

/// 离线资源管理：资源地址、拉取 manifest、分册下载（断点续传 + sha256）、
/// 本地 zip 导入、已安装包删除。
class DownloadsController extends AsyncNotifier<DownloadsState> {
  final Map<int, CancelToken> _tokens = <int, CancelToken>{};

  @override
  Future<DownloadsState> build() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ResourceSource source = readResourceSource(prefs);
    List<InstalledPackInfo> installed = const <InstalledPackInfo>[];
    try {
      installed = await _loadInstalled();
    } catch (_) {
      installed = const <InstalledPackInfo>[];
    }
    // 跟随同步服务端时，进入页面即自动从服务端拉取清单，避免仍展示内置默认地址的数据。
    PackManifest? manifest;
    String? manifestError;
    if (source.usingSyncServer) {
      try {
        manifest = await ref
            .read(resourceApiProvider)
            .fetchManifest(source.effectiveManifestUrl);
      } catch (e) {
        manifestError = _friendlyError(e, mode: source.mode);
      }
    } else if (source.missingSyncServerUrl) {
      manifestError = '尚未填写服务端地址，请先到「设置 → 账号与同步」填写并保存';
    }
    return DownloadsState(
      manifestUrl: source.effectiveManifestUrl,
      sourceMode: source.mode,
      syncServerUrl: source.syncServerUrl,
      customManifestUrl: source.customManifestUrl,
      manifest: manifest,
      manifestError: manifestError,
      installed: installed,
    );
  }

  DownloadsState get _state => state.value ?? const DownloadsState();

  void _setState(DownloadsState s) {
    state = AsyncData<DownloadsState>(s);
  }

  InstalledPackInfo _toInfo(InstalledPackRecord r) => InstalledPackInfo(
    bookId: r.bookId,
    packKey: r.packKey,
    title: r.title,
    dataVersion: r.dataVersion,
    source: r.source,
    importedAt: r.importedAt,
  );

  Future<List<InstalledPackInfo>> _loadInstalled() async {
    final PackInstaller installer = await ref.read(packInstallerProvider.future);
    return (await installer.installedPacks()).map(_toInfo).toList();
  }

  void _invalidateBooks() {
    ref.invalidate(booksProvider);
    ref.invalidate(bookProvider);
    ref.invalidate(lessonsProvider);
  }

  void _setTask(DownloadTask task) {
    final Map<int, DownloadTask> tasks = Map<int, DownloadTask>.from(
      _state.tasks,
    )..[task.bookId] = task;
    _setState(_state.copyWith(tasks: tasks));
  }

  void _removeTask(int bookId) {
    final Map<int, DownloadTask> tasks = Map<int, DownloadTask>.from(
      _state.tasks,
    )..remove(bookId);
    _setState(_state.copyWith(tasks: tasks));
  }

  // -------------------------------------------------------------------------
  // 资源地址
  // -------------------------------------------------------------------------

  Future<bool> saveManifestUrl(String raw) async {
    String url = raw.trim();
    if (url.isEmpty) url = kDefaultManifestUrl;
    final Uri? uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      _setState(
        _state.copyWith(message: '资源地址格式不正确，应形如 http://电脑IP:8000/manifest.json'),
      );
      return false;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(kPrefManifestUrl, url);
    await prefs.setString(kPrefResourceSourceMode, ResourceSourceMode.custom.key);
    _setState(
      _state.copyWith(
        manifestUrl: url,
        sourceMode: ResourceSourceMode.custom,
        customManifestUrl: url,
        manifestError: null,
        message: '资源地址已保存',
      ),
    );
    return true;
  }

  Future<void> resetManifestUrl() async {
    await saveManifestUrl(kDefaultManifestUrl);
  }

  /// 切换资源来源：跟随同步服务端 / 自定义清单地址。
  /// 切换到同步服务端时立即拉取，避免展示旧来源的清单。
  Future<void> setSourceMode(ResourceSourceMode mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(kPrefResourceSourceMode, mode.key);
    final ResourceSource source = readResourceSource(prefs);
    _setState(
      _state.copyWith(
        manifestUrl: source.effectiveManifestUrl,
        sourceMode: source.mode,
        syncServerUrl: source.syncServerUrl,
        customManifestUrl: source.customManifestUrl,
        manifest: null,
        manifestError: null,
        message: null,
      ),
    );
    if (source.usingSyncServer) {
      await fetchManifest();
    } else if (source.missingSyncServerUrl) {
      _setState(
        _state.copyWith(
          manifestError: '尚未填写服务端地址，请先到「设置 → 账号与同步」填写并保存',
        ),
      );
    }
  }

  /// 保存地址并立即拉取资源列表（地址非法时不发请求）。
  Future<void> saveAndFetch(String raw) async {
    final bool ok = await saveManifestUrl(raw);
    if (!ok) return;
    await fetchManifest();
  }

  // -------------------------------------------------------------------------
  // 拉取 manifest
  // -------------------------------------------------------------------------

  Future<void> fetchManifest() async {
    final DownloadsState before = _state;
    _setState(
      before.copyWith(loadingManifest: true, manifestError: null, message: null),
    );
    try {
      final PackManifest manifest = await ref
          .read(resourceApiProvider)
          .fetchManifest(before.manifestUrl);
      _setState(
        _state.copyWith(
          manifest: manifest,
          loadingManifest: false,
          manifestError: null,
        ),
      );
    } catch (e) {
      _setState(
        _state.copyWith(loadingManifest: false, manifestError: _friendlyError(e)),
      );
    }
  }

  // -------------------------------------------------------------------------
  // 远程下载 + 安装
  // -------------------------------------------------------------------------

  Future<void> downloadAndInstall(int bookId, {bool usOnly = false}) async {
    final DownloadsState current = _state;
    final PackManifest? manifest = current.manifest;
    if (manifest == null) {
      _setState(current.copyWith(message: '请先「获取资源列表」'));
      return;
    }
    ManifestBook? book;
    for (final ManifestBook b in manifest.books) {
      if (b.bookId == bookId) book = b;
    }
    if (book == null) {
      _setState(current.copyWith(message: '清单中没有第 $bookId 册'));
      return;
    }
    final ManifestVariant? variant = usOnly
        ? book.usOnlyVariant
        : book.fullVariant;
    if (variant == null) {
      _setState(current.copyWith(message: '该册没有仅美音精简包'));
      return;
    }
    if (current.tasks[bookId]?.active == true) return;

    final Uri uri = ResourceApi.resolve(current.manifestUrl, variant.packUrl);
    final String fileName = variant.packUrl.split('/').last;
    final CancelToken token = CancelToken();
    _tokens[bookId] = token;
    int lastPercent = -1;

    _setTask(
      DownloadTask(
        bookId: bookId,
        fileName: fileName,
        usOnly: usOnly,
        total: variant.sizeBytes,
        active: true,
      ),
    );
    _setState(_state.copyWith(message: null, manifestError: null));

    File? partFile;
    try {
      final ResourceStorage storage = await ref.read(
        resourceStorageProvider.future,
      );
      final PackInstaller installer = await ref.read(packInstallerProvider.future);
      partFile = File(p.join(storage.tmpDir.path, 'downloads', fileName));
      final ResourceApi api = ref.read(resourceApiProvider);

      final DownloadResult res = await api.downloadResumable(
        uri: uri,
        target: partFile,
        expectedSize: variant.sizeBytes > 0 ? variant.sizeBytes : null,
        cancelToken: token,
        onProgress: (int received, int total) {
          final int pct = total > 0 ? (received * 100 ~/ total) : 0;
          if (pct == lastPercent) return;
          lastPercent = pct;
          _setTask(
            DownloadTask(
              bookId: bookId,
              fileName: fileName,
              usOnly: usOnly,
              received: received,
              total: total,
              active: true,
            ),
          );
        },
      );

      if (variant.sizeBytes > 0 && res.received != variant.sizeBytes) {
        throw PackException(
          PackErrorCode.downloadFailed,
          '下载不完整（${res.received}/${variant.sizeBytes} 字节），可重试续传',
        );
      }

      _setTask(
        DownloadTask(
          bookId: bookId,
          fileName: fileName,
          usOnly: usOnly,
          received: res.received,
          total: res.total,
          phase: 'verifying',
          active: true,
        ),
      );
      if (variant.sha256.isNotEmpty) {
        final String actual = await sha256File(partFile);
        if (actual != variant.sha256) {
          await partFile.delete();
          throw const PackException(
            PackErrorCode.shaMismatch,
            'sha256 校验失败，已删除损坏文件，请重新下载',
          );
        }
      }

      _setTask(
        DownloadTask(
          bookId: bookId,
          fileName: fileName,
          usOnly: usOnly,
          received: res.received,
          total: res.total,
          phase: 'importing',
          active: true,
        ),
      );
      final InstallResult result = await installer.installZip(
        partFile,
        source: PackSource.remote,
        sha256: variant.sha256,
        onExtractProgress: (double progress) {
          _setTask(
            DownloadTask(
              bookId: bookId,
              fileName: fileName,
              usOnly: usOnly,
              received: res.received,
              total: res.total,
              phase: 'importing',
              extractProgress: progress,
              active: true,
            ),
          );
        },
      );
      await _deleteFileQuietly(partFile);
      _invalidateBooks();
      final List<InstalledPackInfo> installed = await _loadInstalled();
      _removeTask(bookId);
      _setState(
        _state.copyWith(
          installed: installed,
          message:
              '《${result.title}》安装完成：${result.lessons} 课 / ${result.sentences} 句'
              '${result.voices.contains('uk') ? '（美音 + 英音）' : '（仅美音）'}',
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        _removeTask(bookId);
        _setState(_state.copyWith(message: '已取消下载，已下载部分已保留，可继续下载'));
      } else {
        _setTask(
          DownloadTask(
            bookId: bookId,
            fileName: fileName,
            usOnly: usOnly,
            received: _state.tasks[bookId]?.received ?? 0,
            total: variant.sizeBytes,
            active: false,
            error: _friendlyError(e),
          ),
        );
      }
    } catch (e) {
      _setTask(
        DownloadTask(
          bookId: bookId,
          fileName: fileName,
          usOnly: usOnly,
          received: _state.tasks[bookId]?.received ?? 0,
          total: variant.sizeBytes,
          active: false,
          error: _friendlyError(e),
        ),
      );
    } finally {
      _tokens.remove(bookId);
    }
  }

  void cancelDownload(int bookId) {
    _tokens[bookId]?.cancel('user');
  }

  // -------------------------------------------------------------------------
  // 手动导入本地 zip
  // -------------------------------------------------------------------------

  Future<void> importLocalZip() async {
    if (_state.importing) return;
    PlatformFile? picked;
    try {
      picked = await FilePicker.pickFile(
        dialogTitle: '选择资源包 zip',
        type: FileType.custom,
        allowedExtensions: <String>['zip'],
      );
    } catch (e) {
      _setState(_state.copyWith(message: '无法打开文件选择器：$e'));
      return;
    }
    if (picked == null) return;
    await importPickedFile(picked);
  }

  /// 导入用户选择的 zip（file_picker 的 PlatformFile；测试可构造 mock 不方便，
  /// 因此同时提供按路径导入的 [importZipFile]）。
  Future<void> importPickedFile(PlatformFile picked) async {
    final DownloadsState current = _state;
    if (current.importing) return;
    _setState(
      current.copyWith(
        importing: true,
        importingName: picked.name,
        message: null,
        manifestError: null,
      ),
    );
    File? temp;
    try {
      final String? path = picked.path;
      final File zipFile;
      if (path != null && path.toLowerCase().endsWith('.zip')) {
        zipFile = File(path);
      } else {
        final ResourceStorage storage = await ref.read(
          resourceStorageProvider.future,
        );
        temp = await storage.writeTempZip(
          picked.readAsByteStream(),
          prefix: 'import',
        );
        zipFile = temp;
      }
      await _installLocalFile(zipFile);
    } catch (e) {
      _setState(
        _state.copyWith(
          importing: false,
          importingName: null,
          message: '导入失败：${_friendlyError(e)}',
        ),
      );
    } finally {
      if (temp != null) await _deleteFileQuietly(temp);
    }
  }

  /// 直接按本地文件路径导入 zip（不经 file_picker，便于复用与测试）。
  Future<void> importZipFile(File zipFile) async {
    final DownloadsState current = _state;
    if (current.importing) return;
    _setState(
      current.copyWith(
        importing: true,
        importingName: p.basename(zipFile.path),
        message: null,
        manifestError: null,
      ),
    );
    try {
      await _installLocalFile(zipFile, deleteAfter: false);
    } catch (e) {
      _setState(
        _state.copyWith(
          importing: false,
          importingName: null,
          message: '导入失败：${_friendlyError(e)}',
        ),
      );
    }
  }

  Future<void> _installLocalFile(File zipFile, {bool deleteAfter = false}) async {
    try {
      final PackInstaller installer = await ref.read(packInstallerProvider.future);
      final InstallResult result = await installer.installZip(
        zipFile,
        source: PackSource.localZip,
      );
      if (deleteAfter) await _deleteFileQuietly(zipFile);
      _invalidateBooks();
      final List<InstalledPackInfo> installed = await _loadInstalled();
      _setState(
        _state.copyWith(
          importing: false,
          importingName: null,
          installed: installed,
          message:
              '已导入《${result.title}》（本地资源包 v${result.dataVersion}）：'
              '${result.lessons} 课 / ${result.sentences} 句',
        ),
      );
    } catch (_) {
      rethrow;
    }
  }

  // -------------------------------------------------------------------------
  // 删除已安装资源
  // -------------------------------------------------------------------------

  Future<void> deleteBook(int bookId) async {
    try {
      final PackInstaller installer = await ref.read(packInstallerProvider.future);
      await installer.uninstall(bookId);
      _invalidateBooks();
      final List<InstalledPackInfo> installed = await _loadInstalled();
      _setState(
        _state.copyWith(
          installed: installed,
          message: '已删除资源包并清理本地数据',
        ),
      );
    } catch (e) {
      _setState(_state.copyWith(message: '删除失败：${_friendlyError(e)}'));
    }
  }

  // -------------------------------------------------------------------------
  // 工具
  // -------------------------------------------------------------------------

  String _friendlyError(Object error, {ResourceSourceMode? mode}) {
    if (error is PackException) return error.message;
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return '无法连接资源服务，请确认地址正确、手机与电脑同一 Wi-Fi 且服务已启动';
        case DioExceptionType.badResponse:
          final int? code = error.response?.statusCode;
          if (code == 404) {
            return (mode ?? _state.sourceMode) == ResourceSourceMode.syncServer
                ? '服务端未找到 manifest.json（404）：请确认已挂载资源目录，或改用自定义地址 / GitHub 默认'
                : '资源地址未找到 manifest.json（404）：请检查地址是否指向资源清单文件';
          }
          return '资源服务返回异常状态码：$code';
        default:
          return '网络请求失败：${error.message ?? error.type.name}';
      }
    }
    return '$error';
  }

  Future<void> _deleteFileQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // ignore
    }
  }
}
