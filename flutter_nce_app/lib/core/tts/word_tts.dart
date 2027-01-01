import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path/path.dart' as p;

import '../../features/lesson/domain/playback_options.dart';
import '../../features/models/domain/asr_model_info.dart';
import '../constants.dart';
import '../db/database.dart';
import '../db/db_provider.dart';
import '../storage/resource_storage.dart';
import '../storage/storage_providers.dart';
import 'just_audio_tts_player.dart';
import 'kokoro_synth.dart';
import 'word_tts_engine.dart';

/// 单词朗读抽象：读单词（按发音口音）+ 中文释义。
///
/// - 生产实现 [OfflineFirstWordTts]：优先使用已下载的离线 Kokoro 语音模型（sherpa-onnx），
///   未安装/加载失败时回退系统 TTS（[FlutterWordTts]）；
/// - 返回 false 表示离线模型与系统 TTS 均不可用/朗读失败。
abstract interface class WordTts {
  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  });

  Future<void> stop();

  Future<void> dispose();
}

class FlutterWordTts implements WordTts {
  FlutterTts? _tts;
  int _token = 0;

  FlutterTts _ensure() {
    return _tts ??= FlutterTts();
  }

  static bool _ok(dynamic result) => result != 0 && result != false;

  @override
  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  }) async {
    final int token = ++_token;
    try {
      final FlutterTts tts = _ensure();
      await tts.stop();
      await tts.awaitSpeakCompletion(true);
      await tts.setVolume(1.0);
      await tts.setSpeechRate(0.42);
      await tts.setPitch(1.0);

      final String lang = pronunciation == Pronunciation.uk ? 'en-GB' : 'en-US';
      dynamic langOk = await tts.setLanguage(lang);
      if (!_ok(langOk) && lang != 'en-US') {
        // 设备未安装英音语音包时退回美音朗读
        langOk = await tts.setLanguage('en-US');
      }
      if (!_ok(langOk)) return false;

      final dynamic spoken = await tts.speak(word);
      if (token != _token) return true; // 已被新的朗读/停止请求取代
      if (!_ok(spoken)) return false;

      final String meaning = meaningCn.trim();
      if (meaning.isNotEmpty) {
        try {
          final dynamic zhOk = await tts.setLanguage('zh-CN');
          if (_ok(zhOk)) {
            await tts.speak(meaning);
          }
        } catch (_) {
          // 中文语音包缺失时只读单词，仍视为成功
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    _token++;
    try {
      await _tts?.stop();
    } catch (_) {
      // ignore
    }
  }

  @override
  Future<void> dispose() async {
    _token++;
    try {
      await _tts?.stop();
    } catch (_) {
      // ignore
    }
    _tts = null;
  }
}

/// 离线优先的单词朗读：已安装并启用 word_tts 模型时用 Kokoro 离线合成，
/// 否则或失败时回退系统 TTS。
class OfflineFirstWordTts implements WordTts {
  OfflineFirstWordTts({required this.resolveEngine, WordTts? systemTts})
    : _system = systemTts ?? FlutterWordTts();

  /// 解析可用的离线朗读引擎（模型未安装/停用/损坏时返回 null）。
  final Future<OfflineWordTtsEngine?> Function() resolveEngine;
  final WordTts _system;
  OfflineWordTtsEngine? _lastEngine;
  int _token = 0;

  @override
  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  }) async {
    final int token = ++_token;
    try {
      final OfflineWordTtsEngine? engine = await resolveEngine();
      if (token != _token) return true;
      if (engine != null) {
        _lastEngine = engine;
        final bool ok = await engine.speakWord(
          word: word,
          meaningCn: meaningCn,
          pronunciation: pronunciation,
        );
        if (token != _token) return true;
        if (ok) return true;
      }
    } catch (_) {
      // 离线模型加载/合成失败：继续走系统 TTS 兜底
    }
    if (token != _token) return true;
    return _system.speakWord(
      word: word,
      meaningCn: meaningCn,
      pronunciation: pronunciation,
    );
  }

  @override
  Future<void> stop() async {
    _token++;
    try {
      await _system.stop();
    } catch (_) {}
    try {
      await _lastEngine?.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _token++;
    try {
      await _system.dispose();
    } catch (_) {}
    try {
      await _lastEngine?.dispose();
    } catch (_) {}
  }
}

bool _specFileExists(String modelDir, String rel) {
  if (rel.isEmpty) return false;
  final String path = p.joinAll(<String>[modelDir, ...rel.split('/')]);
  return File(path).existsSync();
}

bool _specFilesExist(String modelDir, TtsModelSpec spec) {
  if (spec.model.isEmpty || spec.tokens.isEmpty) return false;
  if (spec.family == 'kokoro' && spec.voices.isEmpty) return false;
  if (spec.family == 'matcha' && spec.vocoder.isEmpty) return false;
  if (!_specFileExists(modelDir, spec.model) ||
      !_specFileExists(modelDir, spec.tokens)) {
    return false;
  }
  if (spec.voices.isNotEmpty && !_specFileExists(modelDir, spec.voices)) {
    return false;
  }
  if (spec.vocoder.isNotEmpty && !_specFileExists(modelDir, spec.vocoder)) {
    return false;
  }
  for (final String rel in <String>[...spec.lexicons, ...spec.ruleFsts]) {
    if (!_specFileExists(modelDir, rel)) return false;
  }
  if (spec.hasZhEngine) {
    if (!_specFileExists(modelDir, spec.zhModel) ||
        !_specFileExists(modelDir, spec.zhTokens)) {
      return false;
    }
    if (spec.zhFamily == 'matcha' &&
        !_specFileExists(modelDir, spec.zhVocoder)) {
      return false;
    }
    for (final String rel in <String>[...spec.zhLexicons, ...spec.zhRuleFsts]) {
      if (!_specFileExists(modelDir, rel)) return false;
    }
  }
  return true;
}

const Set<String> _supportedFamilies = <String>{'kokoro', 'vits', 'matcha'};

/// 为指定引擎族创建合成器；中文专用引擎复用同一模型目录，但使用 zh* 文件配置。
Future<TtsSynth> _startSynthFor({
  required String modelDir,
  required TtsModelSpec spec,
  required String family,
  int numThreads = 2,
}) {
  final TtsModelSpec effective = family == spec.family
      ? spec
      : TtsModelSpec(
          family: family,
          model: spec.zhModel,
          voices: '',
          tokens: spec.zhTokens,
          vocoder: spec.zhVocoder,
          lexicons: spec.zhLexicons,
          ruleFsts: spec.zhRuleFsts,
        );
  return KokoroSynth.start(
    modelDir: modelDir,
    spec: effective,
    numThreads: numThreads,
  );
}

/// 全局单词朗读实例：离线合成（word_tts 模型）优先，系统 TTS 兜底。
/// 每次朗读时实时查询 DB（安装/停用/删除模型后无需重启即可生效）；测试可覆盖为假实现。
final wordTtsProvider = Provider<WordTts>((Ref ref) {
  OfflineWordTtsEngine? engine;
  String? engineKey;

  final Future<ResourceStorage> storageFuture = ref.read(
    resourceStorageProvider.future,
  );

  Future<OfflineWordTtsEngine?> resolveEngine() async {
    final db = ref.read(appDatabaseProvider);
    final List<AsrModel> rows = await (db.select(db.asrModels)..where(
          (t) =>
              t.role.equals(ModelRole.wordTts.key) & t.enabled.equals(true),
        ))
        .get();
    AsrModel? picked;
    for (final AsrModel r in rows) {
      final String? path = r.localPath;
      if (path != null && path.isNotEmpty) {
        picked = r;
        break;
      }
    }
    if (picked == null) return null;
    final AsrModel row = picked;

    final String key =
        '${row.id}|${row.version}|${row.sha256}|${row.localPath}';
    if (engine != null && engineKey == key) return engine;

    final AppSetting? specRow = await (db.select(db.appSettings)..where(
          (t) => t.key.equals('$kModelTtsSpecPrefix${row.id}'),
        ))
        .getSingleOrNull();
    if (specRow == null) return null;
    final TtsModelSpec spec;
    try {
      final dynamic decoded = jsonDecode(specRow.value);
      if (decoded is! Map) return null;
      spec = TtsModelSpec.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
    if (!_supportedFamilies.contains(spec.family)) return null;
    if (spec.hasZhEngine && !_supportedFamilies.contains(spec.zhFamily)) {
      return null;
    }
    final String modelDir = row.localPath!;
    if (!_specFilesExist(modelDir, spec)) return null;

    final ResourceStorage storage = await storageFuture;
    final TtsSynth primary = await _startSynthFor(
      modelDir: modelDir,
      spec: spec,
      family: spec.family,
    );
    TtsSynth synth = primary;
    if (spec.hasZhEngine) {
      try {
        final TtsSynth zh = await _startSynthFor(
          modelDir: modelDir,
          spec: spec,
          family: spec.zhFamily,
        );
        synth = DualTtsSynth(primary: primary, zh: zh);
      } catch (_) {
        // 中文专用模型加载失败：保留主引擎（Kokoro 自带中文音色），不中断英文朗读
      }
    }
    final OfflineWordTtsEngine created = OfflineWordTtsEngine(
      spec: spec,
      synth: synth,
      player: JustAudioTtsPlayer(),
      cacheDir: Directory(p.join(storage.rootDir.path, 'tts_cache')),
    );
    final OfflineWordTtsEngine? old = engine;
    engine = created;
    engineKey = key;
    if (old != null) unawaited(old.dispose());
    return created;
  }

  final OfflineFirstWordTts tts = OfflineFirstWordTts(
    resolveEngine: resolveEngine,
  );
  ref.onDispose(() {
    unawaited(tts.dispose());
    unawaited(engine?.dispose());
  });
  return tts;
});
