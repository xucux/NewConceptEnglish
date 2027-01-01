import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:english_learn/core/tts/kokoro_synth.dart';
import 'package:english_learn/core/tts/word_tts_engine.dart';
import 'package:english_learn/features/models/domain/asr_model_info.dart';
import 'package:flutter_test/flutter_test.dart';

/// 真实 Kokoro 模型合成冒烟测试（手动运行，默认无模型时跳过）。
///
/// 需要：
/// 1. 本地已准备模型目录 `../tools/.cache/models/kokoro-int8-multi-lang-v1_1`
///    （由 `tools/models/build_models.py` 使用，见 `tools/models/README.md`）；
/// 2. 桌面端运行测试时 `sherpa-onnx-c-api` / `onnxruntime` 动态库位于 PATH
///    （或 Android 真机运行，由插件自带）。
///
/// 运行示例（Windows Git Bash，动态库来自 pub 缓存）：
/// ```bash
/// PATH="/c/Users/<user>/AppData/Local/Pub/Cache/hosted/pub.flutter-io.cn/sherpa_onnx_windows-2.0.4/windows/x64:$PATH" \
///   flutter test test/tts_kokoro_manual_test.dart
/// ```
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const TtsModelSpec spec = TtsModelSpec(
    family: 'kokoro',
    model: 'model.int8.onnx',
    voices: 'voices.bin',
    tokens: 'tokens.txt',
    lexicons: <String>[
      'lexicon-us-en.txt',
      'lexicon-gb-en.txt',
      'lexicon-zh.txt',
    ],
    ruleFsts: <String>['date-zh.fst', 'number-zh.fst', 'phone-zh.fst'],
    voiceIds: <String, int>{'us': 0, 'uk': 2, 'zh': 3},
  );

  final Directory modelDir = Directory(
    '${Directory.current.parent.path}${Platform.pathSeparator}tools'
    '${Platform.pathSeparator}.cache${Platform.pathSeparator}models'
    '${Platform.pathSeparator}kokoro-int8-multi-lang-v1_1',
  );

  test(
    'Kokoro 离线合成：美音/英音/中文 三路输出非空 WAV',
    () async {
      // Windows 桌面端：系统目录可能带有旧版 onnxruntime.dll（如 1.17），
      // 先显式加载 sherpa 附带的同目录版本，避免被 system32 抢占。
      final String nativeDir = Platform.environment['NCE_SHERPA_NATIVE_DIR'] ?? '';
      if (Platform.isWindows && nativeDir.isNotEmpty) {
        DynamicLibrary.open('$nativeDir\\onnxruntime.dll');
        DynamicLibrary.open('$nativeDir\\sherpa-onnx-c-api.dll');
      }
      final KokoroSynth synth = await KokoroSynth.start(
        modelDir: modelDir.path,
        spec: spec,
        numThreads: 2,
      );
      addTearDown(synth.dispose);
      final TtsClip us = await synth.synthesize(
        text: 'excuse me',
        sid: spec.voiceId('us', 0),
        speed: 0.92,
      );
      final TtsClip uk = await synth.synthesize(
        text: 'excuse me',
        sid: spec.voiceId('uk', 2),
        speed: 0.92,
      );
      final TtsClip zh = await synth.synthesize(
        text: '打扰一下',
        sid: spec.voiceId('zh', 3),
        speed: 0.98,
      );
      expect(us.samples.length, greaterThan(us.sampleRate ~/ 4));
      expect(uk.samples.length, greaterThan(uk.sampleRate ~/ 4));
      expect(zh.samples.length, greaterThan(zh.sampleRate ~/ 4));
      expect(us.sampleRate, 24000);

      final Uint8List wav = encodeWavPcm16(
        <Float32List>[us.samples, zh.samples],
        24000,
        silenceMs: 180,
      );
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(wav.length, greaterThan(44 + 24000));
      // 写出样音便于人工试听（位于系统临时目录）
      final File out = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}nce_tts_smoke.wav',
      );
      out.writeAsBytesSync(wav);
      // ignore: avoid_print
      print('Kokoro smoke OK → ${out.path} (${wav.length} bytes)');
    },
    skip: Platform.environment['NCE_RUN_KOKORO_TTS'] != '1'
        ? '手动测试：设置 NCE_RUN_KOKORO_TTS=1 后运行（见文件头注释）'
        : (!modelDir.existsSync()
              ? '未准备 Kokoro 模型目录（tools/.cache/models/kokoro-int8-multi-lang-v1_1）'
              : false),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
