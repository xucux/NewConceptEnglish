import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../features/lesson/domain/playback_options.dart';
import '../../features/models/domain/asr_model_info.dart';

/// 合成出的一段单声道语音（归一化浮点样本，范围 [-1, 1]）。
class TtsClip {
  const TtsClip({required this.samples, required this.sampleRate});

  final Float32List samples;
  final int sampleRate;

  bool get isEmpty => samples.isEmpty;
}

/// 离线语音合成后端抽象（生产实现：SherpaTtsSynth / sherpa-onnx；测试注入假实现）。
abstract interface class TtsSynth {
  Future<TtsClip> synthesize({
    required String text,
    required int sid,
    required double speed,
  });

  Future<void> dispose();
}

/// 英文与中文释义分开配置不同模型（如英文 Kokoro + 中文 Matcha）时，
/// 由该适配器把 `sid < 0`（约定值，见 [OfflineWordTtsEngine.zhSidSentinel]）路由到中文引擎。
class DualTtsSynth implements TtsSynth {
  DualTtsSynth({required this.primary, this.zh});

  final TtsSynth primary;

  /// 中文专用合成器；为 null 时所有请求都走 [primary]。
  final TtsSynth? zh;

  @override
  Future<TtsClip> synthesize({
    required String text,
    required int sid,
    required double speed,
  }) {
    final TtsSynth? zhSynth = zh;
    if (zhSynth != null && sid < 0) {
      return zhSynth.synthesize(text: text, sid: 0, speed: speed);
    }
    return primary.synthesize(
      text: text,
      sid: sid < 0 ? 0 : sid,
      speed: speed,
    );
  }

  @override
  Future<void> dispose() async {
    try {
      await primary.dispose();
    } catch (_) {}
    try {
      await zh?.dispose();
    } catch (_) {}
  }
}

/// 播放合成结果（生产实现：just_audio；测试注入假实现）。
abstract interface class TtsAudioPlayer {
  /// 播放指定 WAV 文件，直到播放完成或被 [stop] 中断。
  Future<void> playFile(String path);

  Future<void> stop();

  Future<void> dispose();
}

/// 把多段归一化浮点样本编码成 16-bit 单声道 PCM WAV。
Uint8List encodeWavPcm16(
  List<Float32List> parts,
  int sampleRate, {
  int silenceMs = 0,
}) {
  final int gapSamples = silenceMs > 0
      ? (sampleRate * silenceMs / 1000).round()
      : 0;
  int total = gapSamples * math.max(0, parts.length - 1);
  for (final Float32List part in parts) {
    total += part.length;
  }
  final int dataBytes = total * 2;
  final ByteData out = ByteData(44 + dataBytes);
  void writeAscii(int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      out.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  out.setUint32(4, 36 + dataBytes, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  out.setUint32(16, 16, Endian.little); // PCM fmt chunk size
  out.setUint16(20, 1, Endian.little); // PCM
  out.setUint16(22, 1, Endian.little); // mono
  out.setUint32(24, sampleRate, Endian.little);
  out.setUint32(28, sampleRate * 2, Endian.little); // byte rate
  out.setUint16(32, 2, Endian.little); // block align
  out.setUint16(34, 16, Endian.little); // bits per sample
  writeAscii(36, 'data');
  out.setUint32(40, dataBytes, Endian.little);

  int offset = 44;
  void writePart(Float32List samples) {
    for (final double s in samples) {
      final double clamped = s.isNaN ? 0 : s.clamp(-1.0, 1.0);
      out.setInt16(offset, (clamped * 32767).round(), Endian.little);
      offset += 2;
    }
  }

  for (int i = 0; i < parts.length; i++) {
    if (i > 0 && gapSamples > 0) {
      offset += gapSamples * 2; // ByteData 初始化为 0，直接跳过即静音
    }
    writePart(parts[i]);
  }
  return out.buffer.asUint8List();
}

/// 离线单词朗读引擎：单词（按发音口音选择音色）+ 中文释义 → 合并为一个 WAV → 播放。
///
/// - 结果按 `word + meaning + 音色` 做本地缓存（`<cacheDir>/<sha1>.wav`），重复点击即时播放；
/// - 同一时刻只播放一条，新的朗读会先停掉上一条，旧请求的结果会被丢弃（token 机制）。
class OfflineWordTtsEngine {
  OfflineWordTtsEngine({
    required this.spec,
    required this.synth,
    required this.player,
    required this.cacheDir,
    this.wordSpeed = 0.92,
    this.meaningSpeed = 0.98,
    this.gapSilenceMs = 180,
    this.maxCacheFiles = 120,
  });

  final TtsModelSpec spec;
  final TtsSynth synth;
  final TtsAudioPlayer player;
  final Directory cacheDir;
  final double wordSpeed;
  final double meaningSpeed;
  final int gapSilenceMs;
  final int maxCacheFiles;

  int _token = 0;

  /// 中文释义合成时传给 [TtsSynth.synthesize] 的约定 sid：
  /// 由 [DualTtsSynth] 识别并路由到中文专用引擎；单引擎时回退到 `spec.voiceId('zh', 3)`。
  static const int zhSidSentinel = -1;

  /// 计算中文释义合成使用的 sid：配置了独立中文引擎（[TtsModelSpec.hasZhEngine]）时
  /// 使用 [zhSidSentinel] 交给 [DualTtsSynth] 路由；否则使用当前引擎的中文音色 id。
  static int zhSidFor(TtsModelSpec spec) {
    if (spec.hasZhEngine) return zhSidSentinel;
    return spec.voiceId('zh', spec.family == 'kokoro' ? 3 : 0);
  }

  int _sidFor(Pronunciation pronunciation) => spec.voiceId(
    pronunciation == Pronunciation.uk ? 'uk' : 'us',
    pronunciation == Pronunciation.uk ? 2 : 0,
  );

  File cacheFileFor({
    required String word,
    required String meaningCn,
    required int enSid,
    required int zhSid,
  }) {
    final String key =
        '${spec.family}|${spec.zhFamily}|${spec.model}|${spec.zhModel}|$word|'
        '$meaningCn|$enSid|$zhSid|'
        '${wordSpeed.toStringAsFixed(2)}|${meaningSpeed.toStringAsFixed(2)}';
    final String hash = sha1.convert(utf8.encode(key)).toString();
    return File(p.join(cacheDir.path, '$hash.wav'));
  }

  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  }) async {
    final int token = ++_token;
    final String text = word.trim();
    if (text.isEmpty) return false;
    try {
      await player.stop();
      if (token != _token) return true;

      final String meaning = meaningCn.trim();
      final int enSid = _sidFor(pronunciation);
      final int zhSid = zhSidFor(spec);
      final File cacheFile = cacheFileFor(
        word: text,
        meaningCn: meaning,
        enSid: enSid,
        zhSid: zhSid,
      );

      if (!cacheFile.existsSync()) {
        final TtsClip en = await synth.synthesize(
          text: text,
          sid: enSid,
          speed: wordSpeed,
        );
        if (token != _token) return true;
        if (en.isEmpty) return false;

        final List<Float32List> parts = <Float32List>[en.samples];
        int sampleRate = en.sampleRate;
        if (meaning.isNotEmpty) {
          final TtsClip zh = await synth.synthesize(
            text: meaning,
            sid: zhSid,
            speed: meaningSpeed,
          );
          if (token != _token) return true;
          if (!zh.isEmpty) {
            if (zh.sampleRate != sampleRate) {
              // 极少数模型输出采样率不同：统一到英文片段采样率（就近重采样）
              parts.add(_resample(zh.samples, zh.sampleRate, sampleRate));
            } else {
              parts.add(zh.samples);
            }
          }
        }
        final Uint8List wav = encodeWavPcm16(
          parts,
          sampleRate,
          silenceMs: gapSilenceMs,
        );
        await cacheDir.create(recursive: true);
        final File tmp = File('${cacheFile.path}.tmp');
        await tmp.writeAsBytes(wav, flush: true);
        await tmp.rename(cacheFile.path);
        unawaited(_trimCache());
      }

      if (token != _token) return true;
      await player.playFile(cacheFile.path);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    _token++;
    try {
      await player.stop();
    } catch (_) {
      // ignore
    }
  }

  Future<void> dispose() async {
    _token++;
    try {
      await player.dispose();
    } catch (_) {}
    try {
      await synth.dispose();
    } catch (_) {}
  }

  Future<void> _trimCache() async {
    try {
      if (!await cacheDir.exists()) return;
      final List<File> files = <File>[];
      await for (final FileSystemEntity e in cacheDir.list()) {
        if (e is File && e.path.endsWith('.wav')) files.add(e);
      }
      if (files.length <= maxCacheFiles) return;
      files.sort((File a, File b) {
        final DateTime ma = a.statSync().modified;
        final DateTime mb = b.statSync().modified;
        return ma.compareTo(mb); // 最旧在前
      });
      for (final File f in files.take(files.length - maxCacheFiles)) {
        try {
          await f.delete();
        } catch (_) {}
      }
    } catch (_) {
      // 缓存清理失败不影响朗读
    }
  }

  /// 线性插值重采样（仅用于采样率不一致的兜底）。
  static Float32List _resample(Float32List input, int from, int to) {
    if (from == to || input.isEmpty) return input;
    final int outLen = (input.length * to / from).round();
    final Float32List out = Float32List(outLen);
    final double ratio = from / to;
    for (int i = 0; i < outLen; i++) {
      final double src = i * ratio;
      final int i0 = src.floor().clamp(0, input.length - 1);
      final int i1 = (i0 + 1).clamp(0, input.length - 1);
      final double t = src - i0;
      out[i] = input[i0] * (1 - t) + input[i1] * t;
    }
    return out;
  }
}
