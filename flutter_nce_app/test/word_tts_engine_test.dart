import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:english_learn/core/tts/word_tts.dart';
import 'package:english_learn/core/tts/word_tts_engine.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/models/domain/asr_model_info.dart';
import 'package:flutter_test/flutter_test.dart';

const TtsModelSpec _spec = TtsModelSpec(
  family: 'kokoro',
  model: 'model.int8.onnx',
  voices: 'voices.bin',
  tokens: 'tokens.txt',
  lexicons: <String>['lexicon-us-en.txt', 'lexicon-zh.txt'],
  ruleFsts: <String>['date-zh.fst'],
  voiceIds: <String, int>{'us': 0, 'uk': 2, 'zh': 3},
);

class _FakeSynth implements TtsSynth {
  final List<({String text, int sid, double speed})> calls =
      <({String text, int sid, double speed})>[];
  bool fail = false;
  int sampleRate = 24000;
  int? zhSampleRate;
  int sampleCount = 240;
  Completer<void>? gate;

  @override
  Future<TtsClip> synthesize({
    required String text,
    required int sid,
    required double speed,
  }) async {
    calls.add((text: text, sid: sid, speed: speed));
    if (gate != null) await gate!.future;
    if (fail) throw StateError('synth failed');
    final int rate = sid == 3 && zhSampleRate != null ? zhSampleRate! : sampleRate;
    return TtsClip(
      samples: Float32List(sampleCount)..fillRange(0, sampleCount, 0.25),
      sampleRate: rate,
    );
  }

  @override
  Future<void> dispose() async {}
}

class _FakePlayer implements TtsAudioPlayer {
  final List<String> played = <String>[];
  int stopCalls = 0;
  int disposeCalls = 0;

  @override
  Future<void> playFile(String path) async {
    played.add(path);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}

class _FakeSystemTts implements WordTts {
  bool result = true;
  int calls = 0;
  int stopCalls = 0;

  @override
  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  }) async {
    calls++;
    return result;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('encodeWavPcm16', () {
    test('写入合法 RIFF/WAVE 头、16-bit 单声道 PCM 与静音间隔', () {
      final Uint8List wav = encodeWavPcm16(
        <Float32List>[
          Float32List.fromList(<double>[1.0, -1.0, 0.5]),
          Float32List.fromList(<double>[0.0]),
        ],
        16000,
        silenceMs: 10, // 160 个采样静音
      );
      final ByteData bd = ByteData.sublistView(wav);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(String.fromCharCodes(wav.sublist(12, 16)), 'fmt ');
      expect(String.fromCharCodes(wav.sublist(36, 40)), 'data');
      expect(bd.getUint16(20, Endian.little), 1); // PCM
      expect(bd.getUint16(22, Endian.little), 1); // mono
      expect(bd.getUint32(24, Endian.little), 16000);
      expect(bd.getUint16(34, Endian.little), 16);
      final int dataBytes = bd.getUint32(40, Endian.little);
      expect(dataBytes, (3 + 160 + 1) * 2);
      expect(wav.length, 44 + dataBytes);
      expect(bd.getUint32(4, Endian.little), 36 + dataBytes);
      // 前 3 个样本 + 静音 + 最后 1 个样本
      expect(bd.getInt16(44, Endian.little), 32767);
      expect(bd.getInt16(46, Endian.little), -32767);
      expect(bd.getInt16(48, Endian.little), 16384);
      expect(bd.getInt16(44 + 3 * 2, Endian.little), 0);
      expect(bd.getInt16(44 + (3 + 160) * 2, Endian.little), 0);
    });
  });

  group('OfflineWordTtsEngine', () {
    late Directory dir;
    late _FakeSynth synth;
    late _FakePlayer player;
    late OfflineWordTtsEngine engine;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('nce_tts_engine_');
      synth = _FakeSynth();
      player = _FakePlayer();
      engine = OfflineWordTtsEngine(
        spec: _spec,
        synth: synth,
        player: player,
        cacheDir: Directory('${dir.path}${Platform.pathSeparator}cache'),
      );
    });

    tearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    test('美音：合成单词(us sid) + 中文释义(zh sid)，落盘缓存并播放；重复点击命中缓存', () async {
      final bool ok = await engine.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.us,
      );
      expect(ok, isTrue);
      expect(synth.calls.map((c) => c.text).toList(), <String>['excuse', '原谅']);
      expect(synth.calls.map((c) => c.sid).toList(), <int>[0, 3]);
      expect(player.played, hasLength(1));
      final File wav = File(player.played.single);
      expect(wav.existsSync(), isTrue);
      expect(wav.lengthSync(), greaterThan(44));

      // 第二次相同请求：直接播放缓存，不再合成
      final bool again = await engine.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.us,
      );
      expect(again, isTrue);
      expect(synth.calls, hasLength(2));
      expect(player.played, hasLength(2));
      expect(player.played[0], player.played[1]);
    });

    test('英音使用 uk 音色 sid，并生成不同缓存文件', () async {
      await engine.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.uk,
      );
      expect(synth.calls.map((c) => c.sid).toList(), <int>[2, 3]);
      final String usWav = engine
          .cacheFileFor(word: 'excuse', meaningCn: '原谅', enSid: 0, zhSid: 3)
          .path;
      final String ukWav = engine
          .cacheFileFor(word: 'excuse', meaningCn: '原谅', enSid: 2, zhSid: 3)
          .path;
      expect(usWav, isNot(ukWav));
    });

    test('空单词返回失败；释义为空时只朗读单词；合成异常返回失败', () async {
      expect(
        await engine.speakWord(
          word: '  ',
          meaningCn: '释义',
          pronunciation: Pronunciation.us,
        ),
        isFalse,
      );
      expect(synth.calls, isEmpty);

      expect(
        await engine.speakWord(
          word: 'hello',
          meaningCn: '  ',
          pronunciation: Pronunciation.us,
        ),
        isTrue,
      );
      expect(synth.calls.map((c) => c.text).toList(), <String>['hello']);
      expect(player.played, hasLength(1));

      synth.fail = true;
      expect(
        await engine.speakWord(
          word: 'never',
          meaningCn: '从不',
          pronunciation: Pronunciation.us,
        ),
        isFalse,
      );
    });

    test('合成过程中被新的朗读/stop 取代：丢弃旧结果，不播放', () async {
      synth.gate = Completer<void>();
      final Future<bool> pending = engine.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.us,
      );
      await Future<void>.delayed(Duration.zero);
      expect(synth.calls, hasLength(1));
      await engine.stop();
      synth.gate!.complete();
      expect(await pending, isTrue);
      expect(player.played, isEmpty);
    });

    test('不同采样率的片段会重采样后合并（以单词片段采样率为准）', () async {
      final _FakeSynth s2 = _FakeSynth()
        ..sampleRate = 16000
        ..zhSampleRate = 24000;
      final OfflineWordTtsEngine e2 = OfflineWordTtsEngine(
        spec: _spec,
        synth: s2,
        player: player,
        cacheDir: Directory('${dir.path}${Platform.pathSeparator}cache2'),
      );
      expect(
        await e2.speakWord(
          word: 'hello',
          meaningCn: '你好',
          pronunciation: Pronunciation.us,
        ),
        isTrue,
      );
      final File wav = File(player.played.single);
      final ByteData bd = ByteData.sublistView(wav.readAsBytesSync());
      expect(bd.getUint32(24, Endian.little), 16000);
      // 英文 240 样本 + 180ms 静音(2880) + 中文 240 样本按 24000→16000 重采样为 160 样本
      final int dataBytes = bd.getUint32(40, Endian.little);
      expect(dataBytes ~/ 2, 240 + 2880 + 160);
    });

    test('配置独立中文引擎（zhFamily=matcha）时：英文走主引擎，中文经约定 sid 路由到中文引擎', () async {
      const TtsModelSpec dualSpec = TtsModelSpec(
        family: 'kokoro',
        model: 'model.int8.onnx',
        voices: 'voices.bin',
        tokens: 'tokens.txt',
        voiceIds: <String, int>{'us': 0, 'uk': 2, 'zh': 3},
        zhFamily: 'matcha',
        zhModel: 'zh-matcha/model.onnx',
        zhTokens: 'zh-matcha/tokens.txt',
      );
      final _FakeSynth enSynth = _FakeSynth();
      final _FakeSynth zhSynth = _FakeSynth()..sampleRate = 22050;
      final OfflineWordTtsEngine dual = OfflineWordTtsEngine(
        spec: dualSpec,
        synth: DualTtsSynth(primary: enSynth, zh: zhSynth),
        player: player,
        cacheDir: Directory('${dir.path}${Platform.pathSeparator}cache_dual'),
      );
      expect(
        await dual.speakWord(
          word: 'excuse',
          meaningCn: '原谅',
          pronunciation: Pronunciation.uk,
        ),
        isTrue,
      );
      expect(enSynth.calls.single.text, 'excuse');
      expect(enSynth.calls.single.sid, 2);
      expect(zhSynth.calls.single.text, '原谅');
      expect(zhSynth.calls.single.sid, 0);
      final File wav = File(player.played.single);
      final ByteData bd = ByteData.sublistView(wav.readAsBytesSync());
      expect(bd.getUint32(24, Endian.little), 24000); // 以英文片段采样率为准
    });

    test('未配置独立中文引擎且非 kokoro：中文 sid 回退为 0', () {
      const TtsModelSpec vitsSpec = TtsModelSpec(
        family: 'vits',
        model: 'model.onnx',
        voices: '',
        tokens: 'tokens.txt',
      );
      expect(OfflineWordTtsEngine.zhSidFor(vitsSpec), 0);
      expect(OfflineWordTtsEngine.zhSidFor(_spec), 3);
    });

    test('缓存文件数超过上限时清理最旧文件', () async {
      final _FakePlayer p = _FakePlayer();
      final OfflineWordTtsEngine e = OfflineWordTtsEngine(
        spec: _spec,
        synth: _FakeSynth(),
        player: p,
        cacheDir: Directory('${dir.path}${Platform.pathSeparator}cache3'),
        maxCacheFiles: 2,
      );
      for (final String w in <String>['a', 'b', 'c']) {
        await e.speakWord(
          word: w,
          meaningCn: '',
          pronunciation: Pronunciation.us,
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final List<File> files = Directory(
        '${dir.path}${Platform.pathSeparator}cache3',
      ).listSync().whereType<File>().toList();
      expect(files, hasLength(2));
    });
  });

  group('OfflineFirstWordTts', () {
    late _FakeSynth synth;
    late _FakePlayer player;
    late OfflineWordTtsEngine engine;
    late _FakeSystemTts system;
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('nce_tts_first_');
      synth = _FakeSynth();
      player = _FakePlayer();
      system = _FakeSystemTts();
      engine = OfflineWordTtsEngine(
        spec: _spec,
        synth: synth,
        player: player,
        cacheDir: Directory('${dir.path}${Platform.pathSeparator}cache'),
      );
    });

    tearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    test('已安装离线模型：走离线合成，不调用系统 TTS', () async {
      final OfflineFirstWordTts tts = OfflineFirstWordTts(
        resolveEngine: () async => engine,
        systemTts: system,
      );
      final bool ok = await tts.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.us,
      );
      expect(ok, isTrue);
      expect(synth.calls, hasLength(2));
      expect(system.calls, 0);
    });

    test('未安装离线模型：回退系统 TTS；系统也失败返回 false', () async {
      final OfflineFirstWordTts tts = OfflineFirstWordTts(
        resolveEngine: () async => null,
        systemTts: system,
      );
      expect(
        await tts.speakWord(
          word: 'excuse',
          meaningCn: '原谅',
          pronunciation: Pronunciation.us,
        ),
        isTrue,
      );
      expect(system.calls, 1);

      system.result = false;
      expect(
        await tts.speakWord(
          word: 'excuse',
          meaningCn: '原谅',
          pronunciation: Pronunciation.us,
        ),
        isFalse,
      );
      expect(system.calls, 2);
    });

    test('离线合成失败或引擎解析抛错：自动回退系统 TTS', () async {
      synth.fail = true;
      final OfflineFirstWordTts failing = OfflineFirstWordTts(
        resolveEngine: () async => engine,
        systemTts: system,
      );
      expect(
        await failing.speakWord(
          word: 'excuse',
          meaningCn: '原谅',
          pronunciation: Pronunciation.us,
        ),
        isTrue,
      );
      expect(system.calls, 1);

      final OfflineFirstWordTts throwing = OfflineFirstWordTts(
        resolveEngine: () async => throw StateError('isolate failed'),
        systemTts: system,
      );
      expect(
        await throwing.speakWord(
          word: 'excuse',
          meaningCn: '原谅',
          pronunciation: Pronunciation.us,
        ),
        isTrue,
      );
      expect(system.calls, 2);
    });

    test('stop 同时停止离线播放器与系统 TTS', () async {
      final OfflineFirstWordTts tts = OfflineFirstWordTts(
        resolveEngine: () async => engine,
        systemTts: system,
      );
      await tts.speakWord(
        word: 'excuse',
        meaningCn: '原谅',
        pronunciation: Pronunciation.us,
      );
      await tts.stop();
      // 1 次为 speakWord 开始前停止旧播放，1 次为显式 stop
      expect(player.stopCalls, 2);
      expect(system.stopCalls, 1);
    });
  });
}
