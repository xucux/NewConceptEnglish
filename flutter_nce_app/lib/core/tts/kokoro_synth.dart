import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../../features/models/domain/asr_model_info.dart';
import 'word_tts_engine.dart';

/// 基于 sherpa-onnx OfflineTts 的离线语音合成器。
///
/// 按 [TtsModelSpec.family] 构造对应引擎配置：kokoro / vits / matcha。
/// 合成是同步的 CPU 计算，放到常驻后台 Isolate 里执行（模型只加载一次），
/// 避免朗读时卡住 UI；请求按顺序串行处理，结果通过 [TtsClip] 返回。
class KokoroSynth implements TtsSynth {
  KokoroSynth._(this._isolate, this._worker, this._receiver, this._pending);

  final Isolate _isolate;
  final SendPort _worker;
  final ReceivePort _receiver;
  final Map<int, Completer<TtsClip>> _pending;
  int _nextId = 1;
  Future<void> _chain = Future<void>.value();
  bool _disposed = false;

  /// 启动后台合成 Isolate 并加载模型；加载失败抛出异常（调用方回退系统 TTS）。
  static Future<KokoroSynth> start({
    required String modelDir,
    required TtsModelSpec spec,
    int numThreads = 2,
  }) async {
    final ReceivePort receiver = ReceivePort();
    final Completer<SendPort> ready = Completer<SendPort>();
    final Map<int, Completer<TtsClip>> pending = <int, Completer<TtsClip>>{};

    final Isolate isolate = await Isolate.spawn<List<Object?>>(
      _kokoroWorkerMain,
      <Object?>[
        receiver.sendPort,
        <String, Object?>{
          'modelDir': modelDir,
          'spec': spec.toJson(),
          'numThreads': numThreads,
        },
      ],
      debugName: 'kokoro_tts_worker',
      errorsAreFatal: true,
    );

    late final StreamSubscription<dynamic> sub;
    sub = receiver.listen((dynamic raw) {
      if (raw is SendPort) {
        if (!ready.isCompleted) ready.complete(raw);
        return;
      }
      if (raw is! Map) return;
      if (raw['fatal'] != null) {
        if (!ready.isCompleted) {
          ready.completeError(StateError('语音模型加载失败：${raw['fatal']}'));
        }
        return;
      }
      final int id = (raw['id'] as num?)?.toInt() ?? -1;
      final Completer<TtsClip>? c = pending.remove(id);
      if (c == null || c.isCompleted) return;
      final Object? err = raw['error'];
      if (err != null) {
        c.completeError(StateError('$err'));
        return;
      }
      final Object? payload = raw['samples'];
      if (payload is! TransferableTypedData) {
        c.completeError(StateError('语音合成结果为空'));
        return;
      }
      final Uint8List bytes = payload.materialize().asUint8List();
      final Float32List samples = Float32List.view(
        bytes.buffer,
        bytes.offsetInBytes,
        bytes.lengthInBytes ~/ 4,
      );
      c.complete(
        TtsClip(
          samples: samples,
          sampleRate: (raw['sampleRate'] as num?)?.toInt() ?? 24000,
        ),
      );
    });

    try {
      final SendPort worker = await ready.future.timeout(
        const Duration(seconds: 45),
      );
      return KokoroSynth._(isolate, worker, receiver, pending);
    } catch (_) {
      await sub.cancel();
      receiver.close();
      isolate.kill(priority: Isolate.immediate);
      rethrow;
    }
  }

  @override
  Future<TtsClip> synthesize({
    required String text,
    required int sid,
    required double speed,
  }) {
    final Future<TtsClip> result = _chain.then(
      (_) => _enqueue(text: text, sid: sid, speed: speed),
    );
    // 链上吞掉错误，保证后续请求仍能继续执行
    _chain = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<TtsClip> _enqueue({
    required String text,
    required int sid,
    required double speed,
  }) {
    if (_disposed) {
      return Future<TtsClip>.error(StateError('离线语音合成器已释放'));
    }
    final int id = _nextId++;
    final Completer<TtsClip> completer = Completer<TtsClip>();
    _pending[id] = completer;
    _worker.send(<String, Object?>{
      'op': 'synth',
      'id': id,
      'text': text,
      'sid': sid,
      'speed': speed,
    });
    return completer.future;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      _worker.send(const <String, Object?>{'op': 'quit'});
    } catch (_) {}
    _receiver.close();
    _isolate.kill(priority: Isolate.immediate);
    for (final Completer<TtsClip> c in _pending.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('离线语音合成器已释放'));
      }
    }
    _pending.clear();
  }
}

/// 后台 Isolate 入口：加载模型后按请求串行合成。
void _kokoroWorkerMain(List<Object?> args) {
  final SendPort mainPort = args[0] as SendPort;
  final Map<String, Object?> cfg = (args[1] as Map).cast<String, Object?>();
  final ReceivePort commands = ReceivePort();

  sherpa.OfflineTts? tts;
  try {
    sherpa.initBindings();
    final String dir = cfg['modelDir'] as String;
    final TtsModelSpec spec = TtsModelSpec.fromJson(
      Map<String, dynamic>.from(cfg['spec'] as Map),
    );
    String resolve(String rel) =>
        p.joinAll(<String>[dir, ...rel.split('/')]);
    final int threads = (cfg['numThreads'] as num?)?.toInt() ?? 2;

    sherpa.OfflineTtsModelConfig modelConfig;
    switch (spec.family) {
      case 'kokoro':
        modelConfig = sherpa.OfflineTtsModelConfig(
          kokoro: sherpa.OfflineTtsKokoroModelConfig(
            model: resolve(spec.model),
            voices: resolve(spec.voices),
            tokens: resolve(spec.tokens),
            lexicon: spec.lexicons.map(resolve).join(','),
          ),
          numThreads: threads,
          debug: false,
        );
      case 'vits':
        modelConfig = sherpa.OfflineTtsModelConfig(
          vits: sherpa.OfflineTtsVitsModelConfig(
            model: resolve(spec.model),
            lexicon: spec.lexicons.map(resolve).join(','),
            tokens: resolve(spec.tokens),
          ),
          numThreads: threads,
          debug: false,
        );
      case 'matcha':
        modelConfig = sherpa.OfflineTtsModelConfig(
          matcha: sherpa.OfflineTtsMatchaModelConfig(
            acousticModel: resolve(spec.model),
            vocoder: resolve(spec.vocoder),
            lexicon: spec.lexicons.map(resolve).join(','),
            tokens: resolve(spec.tokens),
          ),
          numThreads: threads,
          debug: false,
        );
      default:
        throw UnsupportedError('不支持的语音模型引擎族：${spec.family}');
    }

    tts = sherpa.OfflineTts(
      sherpa.OfflineTtsConfig(
        model: modelConfig,
        ruleFsts: spec.ruleFsts.map(resolve).join(','),
        maxNumSentences: 1,
        silenceScale: 0.2,
      ),
    );
    mainPort.send(commands.sendPort);
  } catch (e) {
    mainPort.send(<String, Object?>{'fatal': '$e'});
    commands.close();
    return;
  }

  final sherpa.OfflineTts engine = tts;
  commands.listen((dynamic raw) {
    if (raw is! Map) return;
    final String op = '${raw['op'] ?? ''}';
    if (op == 'quit') {
      try {
        engine.free();
      } catch (_) {}
      commands.close();
      return;
    }
    if (op != 'synth') return;
    final int id = (raw['id'] as num).toInt();
    try {
      final sherpa.GeneratedAudio audio = engine.generate(
        text: raw['text'] as String,
        sid: (raw['sid'] as num).toInt(),
        speed: (raw['speed'] as num).toDouble(),
      );
      final Float32List samples = audio.samples;
      mainPort.send(<String, Object?>{
        'id': id,
        'sampleRate': audio.sampleRate,
        'samples': TransferableTypedData.fromList(<Uint8List>[
          samples.buffer.asUint8List(samples.offsetInBytes, samples.lengthInBytes),
        ]),
      });
    } catch (e) {
      mainPort.send(<String, Object?>{'id': id, 'error': '$e'});
    }
  });
}
