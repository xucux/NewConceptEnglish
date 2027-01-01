import 'package:flutter/foundation.dart';

/// 端侧模型角色（与 tools/models/build_models.py 的 manifest role 一致）。
/// App 只按 role 选模型，不硬编码模型 ID/文件名。
enum ModelRole {
  realtimeAlign('realtime_align', '实时对齐', '播放时流式识别纠偏，校正高亮句'),
  shadowingScore('shadowing_score', '跟读评分', '跟读录音离线转写与评分'),
  wordTts('word_tts', '单词朗读', '离线语音合成，朗读英文单词与中文释义（Kokoro 多语种）');

  const ModelRole(this.key, this.label, this.description);

  final String key;
  final String label;
  final String description;

  static ModelRole fromKey(String? key) {
    for (final ModelRole r in ModelRole.values) {
      if (r.key == key) return r;
    }
    return ModelRole.shadowingScore;
  }
}

/// 离线语音合成（word_tts 角色）模型配置：描述模型目录内的文件布局与音色编号，
/// 由 `tools/models/build_models.py` 随 models/manifest.json 一并生成，App 不硬编码文件名。
///
/// 支持的引擎族（[family]，对应 sherpa-onnx OfflineTts 的模型配置）：
/// - `kokoro`：中英混合/纯中文多音色（model/voices/tokens/lexicons/ruleFsts）
/// - `vits`：VITS 单模型（model/lexicons/tokens/ruleFsts）
/// - `matcha`：Matcha-TTS 声学模型 + vocoder（model/vocoder/lexicons/tokens/ruleFsts）
///
/// 中文释义优先使用 `zhFamily` 指定的中文专用模型（如 matcha 中文），未配置时回退当前引擎。
@immutable
class TtsModelSpec {
  const TtsModelSpec({
    this.family = 'kokoro',
    required this.model,
    required this.voices,
    required this.tokens,
    this.vocoder = '',
    this.lexicons = const <String>[],
    this.ruleFsts = const <String>[],
    this.voiceIds = const <String, int>{},
    this.zhFamily = '',
    this.zhModel = '',
    this.zhVocoder = '',
    this.zhTokens = '',
    this.zhLexicons = const <String>[],
    this.zhRuleFsts = const <String>[],
    this.zhVoiceId,
  });

  /// 引擎族：kokoro / vits / matcha（sherpa-onnx OfflineTts）。
  final String family;
  final String model;
  final String voices;
  final String tokens;

  /// matcha 声学模型对应的 vocoder（其他引擎族留空）。
  final String vocoder;
  final List<String> lexicons;
  final List<String> ruleFsts;

  /// 发音口音/语言 → 说话人 id（如 us/uk/zh）。
  final Map<String, int> voiceIds;

  /// 中文释义专用引擎族（留空表示与 [family] 相同）；目前支持 matcha / vits。
  final String zhFamily;
  final String zhModel;
  final String zhVocoder;
  final String zhTokens;
  final List<String> zhLexicons;
  final List<String> zhRuleFsts;
  final int? zhVoiceId;

  /// 是否配置了独立的中文合成引擎。
  bool get hasZhEngine => zhFamily.isNotEmpty && zhModel.isNotEmpty;

  /// 中文引擎族（未单独配置时回退 [family]）。
  String get effectiveZhFamily => hasZhEngine ? zhFamily : family;

  int voiceId(String key, int fallback) {
    if (key == 'zh' && zhVoiceId != null) return zhVoiceId!;
    return voiceIds[key] ?? fallback;
  }

  static List<String> _strList(Object? raw) =>
      (raw as List<dynamic>? ?? const <dynamic>[]).map((dynamic e) => '$e').toList();

  factory TtsModelSpec.fromJson(Map<String, dynamic> json) => TtsModelSpec(
    family: json['family'] as String? ?? 'kokoro',
    model: json['model'] as String? ?? '',
    voices: json['voices'] as String? ?? '',
    tokens: json['tokens'] as String? ?? '',
    vocoder: json['vocoder'] as String? ?? '',
    lexicons: _strList(json['lexicons']),
    ruleFsts: _strList(json['ruleFsts']),
    voiceIds: <String, int>{
      if (json['voiceIds'] is Map)
        for (final MapEntry<dynamic, dynamic> e
            in (json['voiceIds'] as Map<dynamic, dynamic>).entries)
          '${e.key}': (e.value as num?)?.toInt() ?? 0,
    },
    zhFamily: json['zhFamily'] as String? ?? '',
    zhModel: json['zhModel'] as String? ?? '',
    zhVocoder: json['zhVocoder'] as String? ?? '',
    zhTokens: json['zhTokens'] as String? ?? '',
    zhLexicons: _strList(json['zhLexicons']),
    zhRuleFsts: _strList(json['zhRuleFsts']),
    zhVoiceId: (json['zhVoiceId'] as num?)?.toInt(),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'family': family,
    'model': model,
    'voices': voices,
    'tokens': tokens,
    'vocoder': vocoder,
    'lexicons': lexicons,
    'ruleFsts': ruleFsts,
    'voiceIds': voiceIds,
    if (zhFamily.isNotEmpty) 'zhFamily': zhFamily,
    if (zhModel.isNotEmpty) 'zhModel': zhModel,
    if (zhVocoder.isNotEmpty) 'zhVocoder': zhVocoder,
    if (zhTokens.isNotEmpty) 'zhTokens': zhTokens,
    if (zhLexicons.isNotEmpty) 'zhLexicons': zhLexicons,
    if (zhRuleFsts.isNotEmpty) 'zhRuleFsts': zhRuleFsts,
    if (zhVoiceId != null) 'zhVoiceId': zhVoiceId,
  };
}

/// 模型清单条目（models/manifest.json）。
@immutable
class AsrModelInfo {
  const AsrModelInfo({
    required this.id,
    required this.role,
    required this.name,
    required this.runtime,
    required this.version,
    required this.sizeBytes,
    required this.sha256,
    required this.url,
    this.description = '',
    this.minFreeRamMb = 0,
    this.minAppVersion = '0.1.0',
    this.files = const <String>[],
    this.tts,
  });

  final String id;
  final String role;
  final String name;
  final String runtime;
  final String version;
  final int sizeBytes;
  final String sha256;
  final String url;
  final String description;
  final int minFreeRamMb;
  final String minAppVersion;
  final List<String> files;

  /// word_tts 角色的语音合成配置；其他角色为 null。
  final TtsModelSpec? tts;

  ModelRole get modelRole => ModelRole.fromKey(role);

  factory AsrModelInfo.fromJson(Map<String, dynamic> json) => AsrModelInfo(
    id: json['id'] as String? ?? '',
    role: json['role'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    runtime: json['runtime'] as String? ?? 'sherpa-onnx',
    version: json['version'] as String? ?? '1.0.0',
    sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    sha256: json['sha256'] as String? ?? '',
    url: json['url'] as String? ?? '',
    description: json['description'] as String? ?? '',
    minFreeRamMb: (json['minFreeRamMb'] as num?)?.toInt() ?? 0,
    minAppVersion: json['minAppVersion'] as String? ?? '0.1.0',
    files: (json['files'] as List<dynamic>? ?? const <dynamic>[])
        .map((dynamic e) => '$e')
        .toList(),
    tts: json['tts'] is Map
        ? TtsModelSpec.fromJson(
            Map<String, dynamic>.from(json['tts'] as Map),
          )
        : null,
  );
}

@immutable
class ModelsManifest {
  const ModelsManifest({
    this.schemaVersion = 1,
    this.generatedAt,
    this.models = const <AsrModelInfo>[],
  });

  final int schemaVersion;
  final String? generatedAt;
  final List<AsrModelInfo> models;

  factory ModelsManifest.fromJson(Map<String, dynamic> json) => ModelsManifest(
    schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
    generatedAt: json['generatedAt'] as String?,
    models: (json['models'] as List<dynamic>? ?? const <dynamic>[])
        .map(
          (dynamic e) =>
              AsrModelInfo.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList(),
  );
}

/// 模型安装状态（UI 展示用）。
enum ModelStatus {
  notDownloaded('未下载'),
  downloading('下载中'),
  installed('已就绪'),
  corrupt('文件损坏');

  const ModelStatus(this.label);

  final String label;
}
