import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../core/db/database.dart' show AsrModel;
import '../../models/data/model_installer.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/storage/resource_storage.dart';
import '../../../core/storage/storage_providers.dart';
import '../../lesson/application/lesson_providers.dart';
import '../../lesson/domain/lesson_detail.dart';
import '../../lesson/domain/playback_options.dart';
import '../../lesson/domain/sentence.dart';
import '../../models/application/models_controller.dart';
import '../../models/domain/asr_model_info.dart';
import '../../practice/application/practice_providers.dart';
import '../application/shadowing_service.dart';
import '../application/speech_engines.dart';
import '../domain/audio_stats.dart';
import '../domain/realtime_align_tracker.dart';
import '../domain/shadowing_scorer.dart';

final offlineAsrEngineProvider = Provider<OfflineAsrEngine>(
  (Ref ref) => SherpaOfflineAsrEngine(),
);

final streamingAsrEngineProvider = Provider<StreamingAsrEngine>(
  (Ref ref) => SherpaStreamingAsrEngine(),
);

final shadowingRecorderProvider = Provider<ShadowingRecorder>(
  (Ref ref) => RecorderShadowingRecorder(),
);

final shadowingPlayerProvider = Provider<ShadowingPlayer>(
  (Ref ref) => JustAudioShadowingPlayer(),
);

final shadowingServiceProvider = Provider<ShadowingService>(
  (Ref ref) => ShadowingService(
    db: ref.watch(appDatabaseProvider),
    practiceRepository: ref.watch(practiceRepositoryProvider),
  ),
);

/// 跟读练习页 `/shadowing/:bookId/:lessonId/:seq`：原音播放 → 录音（含实时纠偏）
/// → 离线转写评分（文本 60 + 完整度 20 + 流利度 20）→ 落库 → 逐词高亮 / 回放对比。
class ShadowingPage extends ConsumerStatefulWidget {
  const ShadowingPage({
    super.key,
    required this.bookId,
    required this.lessonId,
    required this.seq,
  });

  final int bookId;
  final int lessonId;
  final int seq;

  @override
  ConsumerState<ShadowingPage> createState() => _ShadowingPageState();
}

class _ShadowingPageState extends ConsumerState<ShadowingPage> {
  bool _loading = true;
  String? _loadError;

  LessonDetail? _detail;
  Sentence? _sentence;
  ResourceStorage? _storage;
  String? _audioPath;
  String _voice = 'us';
  String? _voiceOverride;
  List<AlignmentWord> _alignWords = const <AlignmentWord>[];
  List<Sentence> _readableSentences = const <Sentence>[];

  // 模型是否可用（跟读评分模型 / 实时对齐模型）
  String? _scoreModelDir;
  String? _realtimeModelDir;
  String? _modelHint;

  bool _recording = false;
  bool _scoring = false;
  bool _recordingViaStream = false;
  BytesBuilder? _pcmBuffer;
  DateTime? _recordStartedAt;
  String? _wavPath;
  ShadowingScore? _score;
  int _recordedMs = 0;
  String? _recordError;
  bool _playingOriginal = false;
  bool _playingRecord = false;

  // 实时纠偏
  StreamingAsrSession? _streamSession;
  StreamSubscription<Uint8List>? _pcmSub;
  StreamSubscription<bool>? _playingSub;
  RealtimeAlignTracker? _tracker;
  int _liveWordIndex = -1;
  String _liveText = '';

  late final ShadowingRecorder _recorder;
  late final ShadowingPlayer _player;

  Timer? _maxDurationTimer;
  Timer? _originalHighlightTimer;
  int _highlightWordIndex = -1;
  DateTime? _originalStartWall;
  static const int _maxRecordMs = 20000;

  @override
  void initState() {
    super.initState();
    // 提前缓存（dispose 中不能再 read ref）
    _recorder = ref.read(shadowingRecorderProvider);
    _player = ref.read(shadowingPlayerProvider);
    _playingSub = _player.playingStream.listen(_onPlayerPlayingChanged);
    Future<void>.microtask(_load);
  }

  @override
  void dispose() {
    _maxDurationTimer?.cancel();
    _originalHighlightTimer?.cancel();
    unawaited(_pcmSub?.cancel());
    unawaited(_playingSub?.cancel());
    unawaited(_streamSession?.dispose());
    if (_recording) {
      unawaited(_recorder.cancel());
    }
    _player.stop();
    super.dispose();
  }

  void _onPlayerPlayingChanged(bool playing) {
    if (!mounted || playing) return;
    if (!_playingOriginal && !_playingRecord) return;
    _originalHighlightTimer?.cancel();
    setState(() {
      _playingOriginal = false;
      _playingRecord = false;
      _highlightWordIndex = -1;
    });
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final LessonDetail detail = await ref
          .read(lessonRepositoryProvider)
          .loadLesson(widget.bookId, widget.lessonId);
      final ResourceStorage storage = await ref.read(
        resourceStorageProvider.future,
      );
      final bool wantUk = _voiceOverride != null
          ? _voiceOverride == 'uk'
          : ref.read(playbackPrefsProvider).pronunciation == Pronunciation.uk;
      final bool hasUk =
          detail.hasUkRecording &&
          detail.lesson.ukAudio != null &&
          File(
            storage.resolvePackFile(
              'NCE${widget.bookId}',
              detail.lesson.ukAudio!,
            ),
          ).existsSync();
      final String voice = wantUk && hasUk ? 'uk' : 'us';
      final Sentence? sentence = detail.sentences
          .where((Sentence s) => s.seq == widget.seq)
          .cast<Sentence?>()
          .firstWhere((Sentence? s) => true, orElse: () => null);
      String? audioPath;
      if (sentence != null) {
        final String rel = voice == 'uk'
            ? (detail.lesson.ukAudio ?? detail.lesson.usAudio)
            : detail.lesson.usAudio;
        audioPath = storage.resolvePackFile('NCE${widget.bookId}', rel);
      }
      final List<AlignmentWord> words = detail
          .wordsFor(voice)
          .where((AlignmentWord w) => w.sentenceSeq == widget.seq)
          .toList();

      // 模型可用性
      String? hint;
      String? scoreDir;
      String? realtimeDir;
      final dynamic db = ref.read(appDatabaseProvider);
      final rows = await db.select(db.asrModels).get();
      final ModelInstaller installer = await ref.read(
        modelInstallerProvider.future,
      );
      for (final AsrModel row in rows) {
        if (row.status != 'downloaded' ||
            !row.enabled ||
            row.localPath == null ||
            row.localPath!.isEmpty) {
          continue;
        }
        if (!installer.verifyQuickSync(row.id)) continue;
        if (row.role == ModelRole.shadowingScore.key && scoreDir == null) {
          scoreDir = row.localPath;
        } else if (row.role == ModelRole.realtimeAlign.key &&
            realtimeDir == null) {
          realtimeDir = row.localPath;
        }
      }
      if (scoreDir == null) {
        hint = '尚未启用「跟读评分模型」，无法评分。请先到模型中心下载并启用。';
      }
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _sentence = sentence;
        _storage = storage;
        _audioPath = audioPath;
        _voice = voice;
        _alignWords = words;
        _scoreModelDir = scoreDir;
        _realtimeModelDir = realtimeDir;
        _modelHint = hint;
        _score = null;
        _recordedMs = 0;
        _wavPath = null;
        _recordError = null;
        _liveText = '';
        _liveWordIndex = -1;
        _readableSentences = detail.sentences
            .where((Sentence s) => s.kind != 'title' || s.en.isNotEmpty)
            .toList();
        _loading = false;
        if (sentence == null) {
          _loadError = '未找到第 ${widget.seq} 句';
        }
      });
      _tracker = RealtimeAlignTracker(
        sentenceWords: <List<String>>[
          ShadowingScorer.tokenize(sentence?.en ?? ''),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = '$e';
      });
    }
  }

  int _sentenceStartMs() {
    final Sentence? s = _sentence;
    if (s == null) return 0;
    return _voice == 'uk' ? (s.ukStartMs ?? s.startMs) : s.startMs;
  }

  int _sentenceEndMs() {
    final Sentence? s = _sentence;
    if (s == null) return 0;
    return _voice == 'uk' ? (s.ukEndMs ?? s.endMs) : s.endMs;
  }

  int get _targetDurationMs =>
      (_sentenceEndMs() - _sentenceStartMs()).clamp(1, 1 << 30);

  List<String> get _displayWords {
    if (_alignWords.isNotEmpty) {
      return _alignWords.map((AlignmentWord w) => w.word).toList();
    }
    return ShadowingScorer.tokenize(_sentence?.en ?? '');
  }

  Future<void> _playOriginal() async {
    final String? path = _audioPath;
    if (path == null || !File(path).existsSync()) {
      _toast('音频文件缺失，请重新导入资源包');
      return;
    }
    final ShadowingPlayer player = _player;
    _originalHighlightTimer?.cancel();
    setState(() {
      _playingOriginal = true;
      _playingRecord = false;
    });
    _originalStartWall = DateTime.now();
    try {
      await player.playFile(
        path,
        startMs: _sentenceStartMs(),
        endMs: _sentenceEndMs(),
      );
    } catch (e) {
      setState(() => _playingOriginal = false);
      _toast('播放原音失败：$e');
      return;
    }
    if (_alignWords.isNotEmpty) {
      _originalHighlightTimer = Timer.periodic(
        const Duration(milliseconds: 80),
        (_) {
          if (!mounted || !_playingOriginal || _originalStartWall == null) {
            return;
          }
          final int pos =
              _sentenceStartMs() +
              DateTime.now().difference(_originalStartWall!).inMilliseconds;
          int idx = -1;
          for (int i = 0; i < _alignWords.length; i++) {
            if (pos >= _alignWords[i].startMs && pos < _alignWords[i].endMs) {
              idx = i;
              break;
            }
          }
          if (pos >= _sentenceEndMs() + 150) {
            _originalHighlightTimer?.cancel();
            if (mounted) {
              setState(() {
                _playingOriginal = false;
                _highlightWordIndex = -1;
              });
            }
            return;
          }
          if (idx != _highlightWordIndex && mounted) {
            setState(() => _highlightWordIndex = idx);
          }
        },
      );
    }
  }

  Future<void> _playRecording() async {
    final String? path = _wavPath;
    if (path == null || !File(path).existsSync()) {
      _toast('还没有录音');
      return;
    }
    final ShadowingPlayer player = _player;
    setState(() {
      _playingRecord = true;
      _playingOriginal = false;
    });
    try {
      await player.playFile(path);
    } catch (e) {
      setState(() => _playingRecord = false);
      _toast('播放录音失败：$e');
    }
  }

  Future<void> _stopPlayback() async {
    _originalHighlightTimer?.cancel();
    await _player.stop();
    if (mounted) {
      setState(() {
        _playingOriginal = false;
        _playingRecord = false;
        _highlightWordIndex = -1;
      });
    }
  }

  Future<void> _startRecording() async {
    if (_recording || _scoring) return;
    if (_scoreModelDir == null) {
      _toast('请先在模型中心下载并启用跟读评分模型');
      return;
    }
    await _stopPlayback();
    final ShadowingRecorder recorder = _recorder;
    final bool granted = await recorder.requestPermission();
    if (!granted) {
      if (mounted) {
        setState(() => _recordError = '未获得麦克风权限，请到系统设置中允许本应用录音');
      }
      return;
    }
    final Directory tmp = Directory(
      p.join((await getTemporaryDirectoryPath()), 'shadowing'),
    );
    if (!tmp.existsSync()) tmp.createSync(recursive: true);
    // 每次录音用新文件
    final String wavPath = p.join(
      tmp.path,
      's_${widget.bookId}_${widget.lessonId}_${widget.seq}_${DateTime.now().millisecondsSinceEpoch}.wav',
    );
    _wavPath = wavPath;

    // 实时纠偏模型启用时走流式 PCM（同时累积并封装 WAV）；
    // 否则走文件录音（AudioEncoder.wav）。record 的 start/startStream 互斥，不能同时调用。
    Stream<Uint8List>? pcm;
    final String? realtimeDir = _realtimeModelDir;
    if (realtimeDir != null) {
      try {
        pcm = await recorder.startPcmStream();
      } catch (_) {
        pcm = null;
      }
    }
    final bool streamMode = pcm != null;
    if (!streamMode) {
      try {
        await recorder.startRecording(wavPath);
      } catch (e) {
        if (mounted) setState(() => _recordError = '开始录音失败：$e');
        return;
      }
    }
    _recordingViaStream = streamMode;
    _pcmBuffer = streamMode ? BytesBuilder(copy: false) : null;
    _recordStartedAt = DateTime.now();
    if (mounted) {
      setState(() {
        _recording = true;
        _scoring = false;
        _score = null;
        _recordedMs = 0;
        _recordError = null;
        _liveWordIndex = -1;
        _liveText = '';
        _highlightWordIndex = -1;
      });
    }
    _tracker?.reset();

    if (streamMode) {
      StreamingAsrSession? session;
      if (realtimeDir != null) {
        try {
          session = await ref
              .read(streamingAsrEngineProvider)
              .open(modelDir: realtimeDir);
          _streamSession = session;
        } catch (_) {
          session = null;
        }
      }
      final StreamingAsrSession? active = session;
      _pcmSub = pcm.listen((Uint8List bytes) {
        if (!mounted || !_recording) return;
        _pcmBuffer?.add(bytes);
        if (active == null) return;
        final String text = active.acceptPcm16(bytes);
        if (text.trim().isEmpty) return;
        final RealtimeAlignSignal? signal = _tracker?.observe(
          text,
          highlightedIndex: 0,
        );
        if (!mounted) return;
        setState(() {
          _liveText = text.trim();
          if (signal != null && signal.lastMatchedWordIndex >= 0) {
            _liveWordIndex = signal.lastMatchedWordIndex;
          }
        });
      });
    }

    // 最长录音时长兜底
    _maxDurationTimer = Timer(const Duration(milliseconds: _maxRecordMs), () {
      if (mounted && _recording) unawaited(_stopRecording());
    });
  }

  Future<void> _stopRecording() async {
    if (!_recording) return;
    _maxDurationTimer?.cancel();
    final ShadowingRecorder recorder = _recorder;
    final DateTime? startedAt = _recordStartedAt;
    final bool streamMode = _recordingViaStream;
    String? path;
    try {
      path = await recorder.stop();
    } catch (_) {
      path = null;
    }
    await _pcmSub?.cancel();
    _pcmSub = null;
    await _streamSession?.dispose();
    _streamSession = null;
    if (streamMode) {
      final BytesBuilder? buf = _pcmBuffer;
      _pcmBuffer = null;
      if (buf != null && buf.length > 0) {
        try {
          await File(
            _wavPath!,
          ).writeAsBytes(encodePcm16Wav(buf.takeBytes()), flush: true);
          path = _wavPath;
        } catch (_) {
          path = null;
        }
      }
    } else if ((path == null || path.isEmpty) &&
        _wavPath != null &&
        File(_wavPath!).existsSync()) {
      path = _wavPath;
    }
    _recordingViaStream = false;
    _recordStartedAt = null;
    if (!mounted) return;
    setState(() {
      _recording = false;
      if (path != null && path.isNotEmpty) _wavPath = path;
    });
    if (_wavPath == null || !File(_wavPath!).existsSync()) {
      setState(() => _recordError = '录音失败：未生成录音文件');
      return;
    }
    await _scoreCurrent(path: _wavPath!, startedAt: startedAt);
  }

  Future<void> _scoreCurrent({
    required String path,
    DateTime? startedAt,
  }) async {
    final String? modelDir = _scoreModelDir;
    if (modelDir == null) return;
    setState(() => _scoring = true);
    try {
      // 录音文件 ≤20s（约 640KB），同步读取避免额外异步 IO 往返
      final Uint8List bytes = File(path).readAsBytesSync();
      final AudioStats stats = analyzePcm16Wav(bytes);
      final int recordedMs = stats.durationMs > 0
          ? stats.durationMs
          : (startedAt == null
                ? 0
                : DateTime.now().difference(startedAt).inMilliseconds);
      final AsrTranscript transcript = await ref
          .read(offlineAsrEngineProvider)
          .transcribeWav(path, modelDir: modelDir);
      final ShadowingScore score = ShadowingScorer.score(
        targetText: _sentence?.en ?? '',
        recognizedText: transcript.text,
        recordedDurationMs: recordedMs,
        targetDurationMs: _targetDurationMs,
        audioStats: stats,
      );
      final Sentence? sentence = _sentence;
      if (sentence != null) {
        await ref
            .read(shadowingServiceProvider)
            .saveResult(
              bookId: widget.bookId,
              lessonId: widget.lessonId,
              sentenceSeq: sentence.seq,
              sentenceEn: sentence.en,
              sentenceCn: sentence.cn,
              score: score,
              recordedDurationMs: recordedMs,
            );
      }
      if (!mounted) return;
      setState(() {
        _scoring = false;
        _score = score;
        _recordedMs = recordedMs;
        _liveWordIndex = -1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scoring = false;
        _recordError = '评分失败：$e';
      });
    }
  }

  Future<String> getTemporaryDirectoryPath() async {
    final ResourceStorage? s = _storage;
    if (s != null) return s.tmpDir.path;
    return Directory.systemTemp.path;
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _goSentence(int seq) {
    context.pushReplacement(
      '/shadowing/${widget.bookId}/${widget.lessonId}/$seq',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('跟读练习 · ${_detail?.lesson.indexText ?? widget.lessonId}'),
        actions: <Widget>[
          IconButton(
            tooltip: '模型中心',
            onPressed: () => context.push('/models'),
            icon: const Icon(Icons.psychology_outlined),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_loadError!, textAlign: TextAlign.center),
              ),
            )
          : _buildBody(theme, scheme),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme scheme) {
    final Sentence? sentence = _sentence;
    if (sentence == null) return const SizedBox.shrink();
    final List<String> words = _displayWords;
    final ShadowingScore? score = _score;
    final List<Sentence> readable = _readableSentences;
    final int readableIdx = readable.indexWhere(
      (Sentence s) => s.seq == sentence.seq,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: <Widget>[
        if (_modelHint != null) ...<Widget>[
          Card(
            color: scheme.tertiaryContainer.withValues(alpha: 0.6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  Icon(Icons.info_outline, color: scheme.onTertiaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _modelHint!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/models'),
                    child: const Text('去模型中心'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      '第 ${_readableIndexLabel(readable, readableIdx, sentence)} 句',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const <ButtonSegment<String>>[
                        ButtonSegment<String>(value: 'us', label: Text('美音')),
                        ButtonSegment<String>(value: 'uk', label: Text('英音')),
                      ],
                      selected: <String>{_voice},
                      onSelectionChanged: (Set<String> v) {
                        if (v.first == _voice) return;
                        // 切换口音仅影响原音与对齐词（通过重新加载实现）
                        _switchVoice(v.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _WordHighlightText(
                  words: words,
                  sentence: sentence,
                  score: score,
                  liveWordIndex: _recording ? _liveWordIndex : -1,
                  playWordIndex: _playingOriginal ? _highlightWordIndex : -1,
                ),
                if (sentence.cn.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    sentence.cn,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.graphic_eq,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _recording
                          ? (_liveText.isEmpty
                                ? '正在录音…（可直接朗读，最长 20 秒）'
                                : '实时识别：$_liveText')
                          : '目标句长 ${(_targetDurationMs / 1000).toStringAsFixed(1)}s · '
                                '${_voice == 'uk' ? '英音' : '美音'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _recording
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: _recording || _scoring
                  ? null
                  : (_playingOriginal ? _stopPlayback : _playOriginal),
              icon: Icon(
                _playingOriginal ? Icons.stop : Icons.volume_up_outlined,
              ),
              label: Text(_playingOriginal ? '停止原音' : '听原音'),
            ),
            FilledButton.icon(
              onPressed: _scoring
                  ? null
                  : (_recording ? _stopRecording : _startRecording),
              icon: Icon(_recording ? Icons.stop_circle_outlined : Icons.mic),
              label: Text(_recording ? '停止并评分' : '开始跟读'),
            ),
            OutlinedButton.icon(
              onPressed: _wavPath == null || _recording
                  ? null
                  : (_playingRecord ? _stopPlayback : _playRecording),
              icon: Icon(_playingRecord ? Icons.stop : Icons.hearing),
              label: Text(_playingRecord ? '停止录音' : '听我的录音'),
            ),
          ],
        ),
        if (_recording)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '正在录音，再次点击「停止并评分」结束',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
            ),
          ),
        if (_recordError != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _recordError!,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
        if (_scoring) ...<Widget>[
          const SizedBox(height: 18),
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 8),
          Text(
            '正在转写并评分…',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        if (score != null) ...<Widget>[
          const SizedBox(height: 16),
          _ScoreCard(score: score, recordedMs: _recordedMs),
        ],
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: readableIdx > 0
                    ? () => _goSentence(readable[readableIdx - 1].seq)
                    : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('上一句'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: readableIdx >= 0 && readableIdx + 1 < readable.length
                    ? () => _goSentence(readable[readableIdx + 1].seq)
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('下一句'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _readableIndexLabel(List<Sentence> readable, int idx, Sentence s) {
    if (idx < 0) return '${s.seq}';
    return '${idx + 1}';
  }

  Future<void> _switchVoice(String voice) async {
    if (_recording || _scoring) return;
    final Sentence? s = _sentence;
    if (s == null) return;
    if (voice == 'uk' &&
        (!(_detail?.hasUkRecording ?? false) ||
            _detail?.lesson.ukAudio == null)) {
      _toast('该资源包不含英音，已保持美音');
      return;
    }
    _voiceOverride = voice;
    setState(() {
      _highlightWordIndex = -1;
    });
    await _load();
  }
}

/// 逐词高亮：评分后（绿=正确/红=错误/灰=漏读）或录音中实时（已读词高亮）/ 原音播放中（卡拉OK）。
class _WordHighlightText extends StatelessWidget {
  const _WordHighlightText({
    required this.words,
    required this.sentence,
    required this.score,
    required this.liveWordIndex,
    required this.playWordIndex,
  });

  final List<String> words;
  final Sentence sentence;
  final ShadowingScore? score;
  final int liveWordIndex;
  final int playWordIndex;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<ShadowWordResult> results =
        score?.words ?? const <ShadowWordResult>[];
    if (words.isEmpty) {
      return Text(sentence.en, style: Theme.of(context).textTheme.titleMedium);
    }
    return Wrap(
      spacing: 4,
      runSpacing: 6,
      children: <Widget>[
        for (int i = 0; i < words.length; i++)
          Builder(
            builder: (BuildContext context) {
              final ShadowWordResult? r = i < results.length
                  ? results[i]
                  : null;
              Color bg = scheme.surfaceContainerHighest.withValues(alpha: 0.5);
              Color fg = scheme.onSurface;
              String? tip;
              if (r != null) {
                switch (r.status) {
                  case ShadowWordStatus.correct:
                    bg = scheme.primaryContainer;
                    fg = scheme.onPrimaryContainer;
                    tip = '读对';
                  case ShadowWordStatus.wrong:
                    bg = scheme.errorContainer;
                    fg = scheme.onErrorContainer;
                    tip = '读成「${r.recognized}」';
                  case ShadowWordStatus.missing:
                    bg = scheme.surfaceContainerHighest;
                    fg = scheme.onSurfaceVariant;
                    tip = '漏读';
                }
              } else if (i == liveWordIndex) {
                bg = scheme.primary;
                fg = scheme.onPrimary;
                tip = '实时识别进度';
              } else if (i <= liveWordIndex) {
                bg = scheme.primaryContainer;
                fg = scheme.onPrimaryContainer;
              } else if (i == playWordIndex) {
                bg = scheme.primary;
                fg = scheme.onPrimary;
              } else if (playWordIndex >= 0 && i < playWordIndex) {
                bg = scheme.primaryContainer.withValues(alpha: 0.7);
                fg = scheme.onPrimaryContainer;
              }
              return Semantics(
                label: tip == null ? words[i] : '${words[i]}，$tip',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    words[i],
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score, required this.recordedMs});

  final ShadowingScore score;
  final int recordedMs;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '${score.total}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: score.passed ? scheme.primary : scheme.error,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '/ 100 · ${score.passed ? '完成不错' : '继续加油'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '录音 ${(recordedMs / 1000).toStringAsFixed(1)}s',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ScoreBar(
              label: '文本准确度',
              value: score.textScore,
              max: 60,
              color: scheme.primary,
            ),
            const SizedBox(height: 8),
            _ScoreBar(
              label: '完整度',
              value: score.completenessScore,
              max: 20,
              color: scheme.tertiary,
            ),
            const SizedBox(height: 8),
            _ScoreBar(
              label: '流利度',
              value: score.fluencyScore,
              max: 20,
              color: scheme.secondary,
            ),
            const SizedBox(height: 10),
            Text(
              'WER ${(score.wer * 100).toStringAsFixed(0)}% · 读对 ${score.matchedWords}/${score.words.length} 词',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              score.recognizedText.isEmpty
                  ? '（未识别到语音）'
                  : '识别文本：${score.recognizedText}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final String fb in score.feedback)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '· $fb',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              '说明：本评分为文本/完整度/流利度层面的离线参考分，不等同于专业发音评测（不含音素级评分）。',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        SizedBox(
          width: 78,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: max <= 0 ? 0 : (value / max).clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text(
            '$value/$max',
            textAlign: TextAlign.right,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
