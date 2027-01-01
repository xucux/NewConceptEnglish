import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import '../domain/shadowing_scorer.dart';

/// 识别出的词（全局文本归一化、小写）。
class AsrWord {
  const AsrWord({
    required this.word,
    required this.startMs,
    required this.endMs,
  });

  final String word;
  final int startMs;
  final int endMs;
}

class AsrTranscript {
  const AsrTranscript({required this.text, this.words = const <AsrWord>[]});

  final String text;
  final List<AsrWord> words;
}

/// 离线跟读转写引擎（由跟读评分模型提供，sherpa-onnx）。
abstract interface class OfflineAsrEngine {
  Future<AsrTranscript> transcribeWav(
    String wavPath, {
    required String modelDir,
  });

  Future<void> dispose();
}

/// 流式识别引擎（由实时对齐模型提供，sherpa-onnx OnlineRecognizer），用于录制中实时纠偏。
abstract interface class StreamingAsrSession {
  String acceptPcm16(Uint8List bytes);

  String get text;

  void reset();

  Future<void> dispose();
}

abstract interface class StreamingAsrEngine {
  Future<StreamingAsrSession> open({required String modelDir});
}

/// 录音引擎（16k 单声道 PCM16 wav；`record` 插件）。
abstract interface class ShadowingRecorder {
  Future<bool> requestPermission();

  Future<void> startRecording(String wavPath);

  /// 开始流式录音（用于实时纠偏）；不支持的实现返回 null。
  Future<Stream<Uint8List>?> startPcmStream();

  Future<String?> stop();

  Future<void> cancel();

  Future<void> dispose();
}

/// 回放播放器（原音 / 我的录音回放对比）。
abstract interface class ShadowingPlayer {
  Future<void> playFile(String path, {int startMs = 0, int? endMs});

  Future<void> stop();

  Stream<bool> get playingStream;

  Future<void> dispose();
}

// ---------------------------------------------------------------------------
// sherpa-onnx 实现
// ---------------------------------------------------------------------------

String _pickFile(String dir, List<String> patterns) {
  final Directory d = Directory(dir);
  if (!d.existsSync()) {
    throw StateError('模型目录不存在：$dir');
  }
  final List<File> files = d.listSync().whereType<File>().toList();
  for (final String pattern in patterns) {
    final RegExp re = RegExp(pattern);
    final List<File> matches =
        files.where((File f) => re.hasMatch(p.basename(f.path))).toList()
          ..sort((File a, File b) => a.path.compareTo(b.path));
    if (matches.isNotEmpty) return matches.first.path;
  }
  throw StateError('模型目录 $dir 缺少所需文件（$patterns）');
}

bool _bindingsReady = false;

void _ensureBindings() {
  if (_bindingsReady) return;
  sherpa.initBindings();
  _bindingsReady = true;
}

/// 从 token + 时间戳合并词级结果（Zipformer 输出 token 以空格开头表示新词）。
List<AsrWord> tokensToAsrWords(
  List<String> tokens,
  List<double> timestamps, {
  int offsetMs = 0,
}) {
  if (tokens.isEmpty) return const <AsrWord>[];
  final List<List<Object?>> raw = <List<Object?>>[]; // [text, startMs, lastMs]
  String cur = '';
  double? curStart;
  double? lastTs;
  void flush() {
    if (cur.trim().isEmpty) {
      cur = '';
      curStart = null;
      lastTs = null;
      return;
    }
    final List<String> ws = ShadowingScorer.tokenize(cur);
    if (ws.isNotEmpty) {
      raw.add(<Object?>[
        ws.join(' '),
        curStart == null ? 0 : (curStart! * 1000).round() + offsetMs,
        lastTs == null ? 0 : (lastTs! * 1000).round() + offsetMs,
      ]);
    }
    cur = '';
    curStart = null;
    lastTs = null;
  }

  for (int i = 0; i < tokens.length; i++) {
    final String tok = tokens[i];
    if (tok.isEmpty) continue;
    final double? ts = i < timestamps.length ? timestamps[i] : null;
    final bool startsNew =
        tok.startsWith(' ') || tok.startsWith('▁') || cur.isEmpty;
    if (startsNew) {
      flush();
      curStart = ts;
    } else {
      curStart ??= ts;
    }
    cur += tok;
    if (ts != null) lastTs = ts;
  }
  flush();

  final List<AsrWord> out = <AsrWord>[];
  for (int i = 0; i < raw.length; i++) {
    final int st = raw[i][1] as int;
    final int last = raw[i][2] as int;
    final int? nextStart = i + 1 < raw.length ? raw[i + 1][1] as int : null;
    int en;
    if (nextStart != null && nextStart > st) {
      en = nextStart;
    } else {
      en = last > st ? last + 120 : st + 320;
    }
    if (en <= st) en = st + 200;
    out.add(AsrWord(word: raw[i][0] as String, startMs: st, endMs: en));
  }
  return out;
}

/// sherpa-onnx 离线 Zipformer 识别（跟读评分模型）。
class SherpaOfflineAsrEngine implements OfflineAsrEngine {
  final Map<String, sherpa.OfflineRecognizer> _recognizers =
      <String, sherpa.OfflineRecognizer>{};

  sherpa.OfflineRecognizer _recognizerFor(String modelDir) {
    _ensureBindings();
    return _recognizers.putIfAbsent(modelDir, () {
      final String encoder = _pickFile(modelDir, <String>[
        r'encoder.*\.int8\.onnx$',
        r'encoder.*\.onnx$',
      ]);
      final String decoder = _pickFile(modelDir, <String>[
        r'decoder.*\.int8\.onnx$',
        r'decoder.*\.onnx$',
      ]);
      final String joiner = _pickFile(modelDir, <String>[
        r'joiner.*\.int8\.onnx$',
        r'joiner.*\.onnx$',
      ]);
      final String tokens = _pickFile(modelDir, <String>[r'tokens\.txt$']);
      return sherpa.OfflineRecognizer(
        sherpa.OfflineRecognizerConfig(
          feat: const sherpa.FeatureConfig(sampleRate: 16000, featureDim: 80),
          model: sherpa.OfflineModelConfig(
            transducer: sherpa.OfflineTransducerModelConfig(
              encoder: encoder,
              decoder: decoder,
              joiner: joiner,
            ),
            tokens: tokens,
            numThreads: 2,
            provider: 'cpu',
            debug: false,
          ),
          decodingMethod: 'greedy_search',
          maxActivePaths: 4,
        ),
      );
    });
  }

  @override
  Future<AsrTranscript> transcribeWav(
    String wavPath, {
    required String modelDir,
  }) async {
    final sherpa.OfflineRecognizer rec = _recognizerFor(modelDir);
    final sherpa.WaveData wave = sherpa.readWave(wavPath);
    if (wave.samples.isEmpty || wave.sampleRate <= 0) {
      return const AsrTranscript(text: '');
    }
    final sherpa.OfflineStream stream = rec.createStream();
    stream.acceptWaveform(samples: wave.samples, sampleRate: wave.sampleRate);
    rec.decode(stream);
    final sherpa.OfflineRecognizerResult result = rec.getResult(stream);
    stream.free();
    final List<AsrWord> words = tokensToAsrWords(
      result.tokens,
      result.timestamps,
    );
    final String text = result.text.trim().isNotEmpty
        ? result.text.trim()
        : words.map((AsrWord w) => w.word).join(' ');
    return AsrTranscript(text: text, words: words);
  }

  @override
  Future<void> dispose() async {
    for (final sherpa.OfflineRecognizer r in _recognizers.values) {
      r.free();
    }
    _recognizers.clear();
  }
}

class _SherpaStreamingSession implements StreamingAsrSession {
  _SherpaStreamingSession(this._recognizer)
    : _stream = _recognizer.createStream();

  final sherpa.OnlineRecognizer _recognizer;
  sherpa.OnlineStream _stream;
  String _text = '';

  @override
  String get text => _text;

  @override
  String acceptPcm16(Uint8List bytes) {
    final int n = bytes.length ~/ 2;
    if (n == 0) return _text;
    final Float32List samples = Float32List(n);
    final ByteData bd = ByteData.sublistView(bytes);
    for (int i = 0; i < n; i++) {
      samples[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    _stream.acceptWaveform(samples: samples, sampleRate: 16000);
    int guard = 0;
    while (_recognizer.isReady(_stream) && guard++ < 16) {
      _recognizer.decode(_stream);
    }
    _text = _recognizer.getResult(_stream).text;
    return _text;
  }

  @override
  void reset() {
    _stream.free();
    _stream = _recognizer.createStream();
    _text = '';
  }

  @override
  Future<void> dispose() async {
    _stream.free();
  }
}

/// sherpa-onnx 流式 Zipformer 识别（实时对齐模型）。
class SherpaStreamingAsrEngine implements StreamingAsrEngine {
  @override
  Future<StreamingAsrSession> open({required String modelDir}) async {
    _ensureBindings();
    final String encoder = _pickFile(modelDir, <String>[
      r'encoder.*\.int8\.onnx$',
      r'encoder.*\.onnx$',
    ]);
    final String decoder = _pickFile(modelDir, <String>[
      r'decoder.*\.int8\.onnx$',
      r'decoder.*\.onnx$',
    ]);
    final String joiner = _pickFile(modelDir, <String>[
      r'joiner.*\.int8\.onnx$',
      r'joiner.*\.onnx$',
    ]);
    final String tokens = _pickFile(modelDir, <String>[r'tokens\.txt$']);
    final sherpa.OnlineRecognizer recognizer = sherpa.OnlineRecognizer(
      sherpa.OnlineRecognizerConfig(
        feat: const sherpa.FeatureConfig(sampleRate: 16000, featureDim: 80),
        model: sherpa.OnlineModelConfig(
          transducer: sherpa.OnlineTransducerModelConfig(
            encoder: encoder,
            decoder: decoder,
            joiner: joiner,
          ),
          tokens: tokens,
          numThreads: 2,
          provider: 'cpu',
          debug: false,
        ),
        decodingMethod: 'greedy_search',
        maxActivePaths: 4,
        enableEndpoint: false,
      ),
    );
    return _SherpaStreamingSession(recognizer);
  }
}

/// `record` 插件录音实现（16k / 单声道）。
///
/// 文件录音使用 `AudioEncoder.wav`（带 WAV 头，供 sherpa-onnx / 静音分析直接读取）；
/// 实时流式录音使用 `AudioEncoder.pcm16bits`（裸 PCM，由页面累积后封装 WAV）。
/// 注意：`record` 的 `start`/`startStream` 互斥（后一次启动会结束前一次会话），
/// 因此调用方只在实时纠偏时走流式，否则走文件录音。
class RecorderShadowingRecorder implements ShadowingRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  static const RecordConfig _fileConfig = RecordConfig(
    encoder: AudioEncoder.wav,
    sampleRate: 16000,
    numChannels: 1,
  );

  static const RecordConfig _streamConfig = RecordConfig(
    encoder: AudioEncoder.pcm16bits,
    sampleRate: 16000,
    numChannels: 1,
  );

  @override
  Future<bool> requestPermission() async {
    try {
      return await _recorder.hasPermission();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> startRecording(String wavPath) async {
    await File(wavPath).parent.create(recursive: true);
    await _recorder.start(_fileConfig, path: wavPath);
  }

  @override
  Future<Stream<Uint8List>?> startPcmStream() async {
    try {
      return await _recorder.startStream(_streamConfig);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> stop() async {
    try {
      return await _recorder.stop();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _recorder.cancel();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    try {
      await _recorder.dispose();
    } catch (_) {}
  }
}

/// just_audio 回放实现：支持片段播放（原音 startMs–endMs）与录音回放。
class JustAudioShadowingPlayer implements ShadowingPlayer {
  final AudioPlayer _player = AudioPlayer();
  final StreamController<bool> _playing = StreamController<bool>.broadcast();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;
  int? _stopAtMs;

  JustAudioShadowingPlayer() {
    _stateSub = _player.playerStateStream.listen((PlayerState s) {
      if (!_playing.isClosed) {
        _playing.add(
          s.playing && s.processingState != ProcessingState.completed,
        );
      }
    });
  }

  @override
  Stream<bool> get playingStream => _playing.stream;

  @override
  Future<void> playFile(String path, {int startMs = 0, int? endMs}) async {
    await _posSub?.cancel();
    await _player.stop();
    _stopAtMs = endMs;
    await _player.setFilePath(path);
    if (startMs > 0) {
      await _player.seek(Duration(milliseconds: startMs));
    }
    _posSub = _player.positionStream.listen((Duration pos) {
      final int? limit = _stopAtMs;
      if (limit != null && pos.inMilliseconds >= limit) {
        unawaited(_player.pause());
      }
    });
    await _player.play();
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await _posSub?.cancel();
    await _stateSub?.cancel();
    await _player.dispose();
    await _playing.close();
  }
}
