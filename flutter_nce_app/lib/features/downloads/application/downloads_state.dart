import '../../../core/constants.dart';
import '../../../core/network/resource_source.dart';
import '../../../core/storage/pack_models.dart';

const Object _unset = Object();

/// 单册下载/安装任务。
class DownloadTask {
  const DownloadTask({
    required this.bookId,
    required this.fileName,
    this.usOnly = false,
    this.received = 0,
    this.total = 0,
    this.phase = 'downloading',
    this.extractProgress = 0,
    this.active = false,
    this.error,
  });

  final int bookId;
  final String fileName;

  /// 是否为「仅美音」精简包（用于失败重试时还原变体）。
  final bool usOnly;
  final int received;
  final int total;

  /// downloading / verifying / importing
  final String phase;
  final double extractProgress;
  final bool active;
  final String? error;

  double get progress => total > 0 ? (received / total).clamp(0.0, 1.0) : 0;

  String get phaseLabel => switch (phase) {
    'verifying' => '校验 sha256…',
    'importing' => '解压并导入数据库…',
    _ => '下载中',
  };

  DownloadTask copyWith({
    int? received,
    int? total,
    String? phase,
    double? extractProgress,
    bool? active,
    Object? error = _unset,
  }) => DownloadTask(
    bookId: bookId,
    fileName: fileName,
    usOnly: usOnly,
    received: received ?? this.received,
    total: total ?? this.total,
    phase: phase ?? this.phase,
    extractProgress: extractProgress ?? this.extractProgress,
    active: active ?? this.active,
    error: identical(error, _unset) ? this.error : error as String?,
  );
}

/// 已安装资源（来自 download_records）。
class InstalledPackInfo {
  const InstalledPackInfo({
    required this.bookId,
    required this.packKey,
    required this.title,
    required this.dataVersion,
    required this.source,
    this.importedAt,
  });

  final int bookId;
  final String packKey;
  final String title;
  final int dataVersion;
  final String source;
  final DateTime? importedAt;

  String get sourceLabel => switch (source) {
    'localZip' => '本地 zip 导入',
    'remote' => '远程下载',
    'legacy' => '旧版迁移',
    _ => source,
  };

  String? get importedAtLabel {
    final DateTime? t = importedAt;
    if (t == null) return null;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
  }
}

class DownloadsState {
  const DownloadsState({
    this.manifestUrl = kDefaultManifestUrl,
    this.sourceMode = ResourceSourceMode.custom,
    this.syncServerUrl = '',
    this.customManifestUrl = kDefaultManifestUrl,
    this.manifest,
    this.loadingManifest = false,
    this.manifestError,
    this.tasks = const <int, DownloadTask>{},
    this.installed = const <InstalledPackInfo>[],
    this.importing = false,
    this.importingName,
    this.message,
  });

  /// 当前生效的 manifest.json 地址。
  final String manifestUrl;
  final ResourceSourceMode sourceMode;
  final String syncServerUrl;
  final String customManifestUrl;
  final PackManifest? manifest;
  final bool loadingManifest;
  final String? manifestError;
  final Map<int, DownloadTask> tasks;
  final List<InstalledPackInfo> installed;
  final bool importing;
  final String? importingName;
  final String? message;

  bool get usingSyncServer =>
      sourceMode == ResourceSourceMode.syncServer && syncServerUrl.isNotEmpty;

  InstalledPackInfo? installedOf(int bookId) {
    for (final InstalledPackInfo p in installed) {
      if (p.bookId == bookId) return p;
    }
    return null;
  }

  DownloadsState copyWith({
    String? manifestUrl,
    ResourceSourceMode? sourceMode,
    String? syncServerUrl,
    String? customManifestUrl,
    Object? manifest = _unset,
    bool? loadingManifest,
    Object? manifestError = _unset,
    Map<int, DownloadTask>? tasks,
    List<InstalledPackInfo>? installed,
    bool? importing,
    Object? importingName = _unset,
    Object? message = _unset,
  }) => DownloadsState(
    manifestUrl: manifestUrl ?? this.manifestUrl,
    sourceMode: sourceMode ?? this.sourceMode,
    syncServerUrl: syncServerUrl ?? this.syncServerUrl,
    customManifestUrl: customManifestUrl ?? this.customManifestUrl,
    manifest: identical(manifest, _unset)
        ? this.manifest
        : manifest as PackManifest?,
    loadingManifest: loadingManifest ?? this.loadingManifest,
    manifestError: identical(manifestError, _unset)
        ? this.manifestError
        : manifestError as String?,
    tasks: tasks ?? this.tasks,
    installed: installed ?? this.installed,
    importing: importing ?? this.importing,
    importingName: identical(importingName, _unset)
        ? this.importingName
        : importingName as String?,
    message: identical(message, _unset) ? this.message : message as String?,
  );
}
