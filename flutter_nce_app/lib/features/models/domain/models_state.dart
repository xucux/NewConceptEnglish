import 'package:flutter/foundation.dart';

import 'asr_model_info.dart';

/// 模型中心页面状态。
@immutable
class ModelsState {
  const ModelsState({
    this.loading = true,
    this.manifestUrl = '',
    this.models = const <ModelItemState>[],
    this.error,
    this.storageUsedBytes = 0,
  });

  final bool loading;
  final String manifestUrl;
  final List<ModelItemState> models;
  final String? error;
  final int storageUsedBytes;

  List<ModelItemState> get realtimeModels => models
      .where((ModelItemState m) => m.info.modelRole == ModelRole.realtimeAlign)
      .toList();

  List<ModelItemState> get shadowingModels => models
      .where((ModelItemState m) => m.info.modelRole == ModelRole.shadowingScore)
      .toList();

  ModelsState copyWith({
    bool? loading,
    String? manifestUrl,
    List<ModelItemState>? models,
    String? error,
    bool clearError = false,
    int? storageUsedBytes,
  }) {
    return ModelsState(
      loading: loading ?? this.loading,
      manifestUrl: manifestUrl ?? this.manifestUrl,
      models: models ?? this.models,
      error: clearError ? null : (error ?? this.error),
      storageUsedBytes: storageUsedBytes ?? this.storageUsedBytes,
    );
  }
}

@immutable
class ModelItemState {
  const ModelItemState({
    required this.info,
    this.status = ModelStatus.notDownloaded,
    this.enabled = false,
    this.installedVersion,
    this.installedPath,
    this.progress,
    this.receivedBytes = 0,
    this.error,
  });

  final AsrModelInfo info;
  final ModelStatus status;
  final bool enabled;

  /// 已安装的版本（与 [info].version 不同 → 有更新）。
  final String? installedVersion;
  final String? installedPath;

  /// 下载进度 0–1（未下载时为 null）。
  final double? progress;
  final int receivedBytes;
  final String? error;

  bool get installed =>
      status == ModelStatus.installed || status == ModelStatus.corrupt;

  bool get hasUpdate =>
      installedVersion != null &&
      installedVersion != info.version &&
      status == ModelStatus.installed;

  ModelItemState copyWith({
    ModelStatus? status,
    bool? enabled,
    String? installedVersion,
    String? installedPath,
    double? progress,
    bool clearProgress = false,
    int? receivedBytes,
    String? error,
    bool clearError = false,
  }) {
    return ModelItemState(
      info: info,
      status: status ?? this.status,
      enabled: enabled ?? this.enabled,
      installedVersion: installedVersion ?? this.installedVersion,
      installedPath: installedPath ?? this.installedPath,
      progress: clearProgress ? null : (progress ?? this.progress),
      receivedBytes: receivedBytes ?? this.receivedBytes,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
