import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/audio/audio_engine.dart';
import '../../../core/storage/resource_storage.dart';
import '../../../core/storage/storage_providers.dart';
import '../data/study_progress_store.dart';
import '../domain/lesson_detail.dart';
import '../domain/playback_options.dart';
import '../domain/playback_preferences.dart';
import '../domain/playback_timeline.dart';
import '../domain/player_state.dart';
import '../domain/silence_calibrator.dart';
import 'lesson_providers.dart';

/// 课文页播放内核：位置驱动状态机（对齐计划 §3.6）。
///
/// 核心原则：
/// 1. 单一数据源：当前句只由引擎 `positionStream`（50ms）驱动的位置决定，不使用任何 setTimeout 判句尾；
/// 2. 句边界规则：`pos >= current.endMs` 时按「播完后」与「阅读模式」推进：
///    - 单句循环 → 重播当前句（优先级最高，含最后一句）；
///    - 点读 → 停在当前句（paused，位置停在句尾；再次播放从本句开头重来）；
///    - 连读 / 听读 → 推进到下一句；时间轴连续时不 seek（自然越过边界），
///      有句间空隙或开启句首预卷时才 seek；最后一句播完按「播完后」处理：
///      整篇循环→回第一句；自动续集→completed + 递增 autoContinueTick（页面监听切下一课并自动播放）；
///      结束播放→completed 停住；
/// 3. 切换策略：同课内切句只 `seek(start - preRoll)`，不重设音源；仅切课 / 切换英美容时 `load`；
/// 4. 中断：引擎因来电/音频焦点被抢占/耳机拔出而暂停 → 状态转 paused 并保存进度；
/// 5. 持久化：句切换、暂停、整课完成、离开页面时写入 `study_progress`；再次进入按 `lastSentenceSeq`
///    + `lastPositionMs` 恢复（句内位置保留，句尾/越界则从该句开头开始）。
class LessonPlayerController extends Notifier<LessonPlayerState> {
  LessonPlayerController(this.key);

  final LessonKey key;

  late final AudioEngine _engine;
  final List<StreamSubscription<Object?>> _subs =
      <StreamSubscription<Object?>>[];
  final Completer<void> _initCompleter = Completer<void>();

  LessonDetail? _detail;
  ResourceStorage? _storage;
  StudyProgressStore? _progressStore;
  PlaybackTimeline _timeline = const PlaybackTimeline.empty();
  Pronunciation _voice = Pronunciation.us;
  bool _ukAvailable = false;
  bool _disposed = false;
  bool _busy = false;
  bool _completed = false;
  bool _autoPlayRequested = false;
  // 最近一次状态的镜像：Ref/state 在 onDispose 生命周期回调中不可访问，保存进度时读这里。
  LessonPlayerState _latest = const LessonPlayerState();

  // M5：运行时轻量静音区间校准（默认开，无模型）
  SilenceCalibrator? _calibrator;
  int Function() _wallClock = () => DateTime.now().millisecondsSinceEpoch;
  int _wallOriginMs = 0;
  int _anchorRealPosMs = 0;
  int _lastRawPosMs = 0;
  bool _hasLastRaw = false;
  bool _calAnomalyNotified = false;

  /// 初始化（加载课文/进度/音频）完成的 Future，供测试等待。
  Future<void> get initialized => _initCompleter.future;

  /// 当前生效的时间轴（测试可读；UI 只读 state）。
  PlaybackTimeline get timeline => _timeline;

  @override
  LessonPlayerState build() {
    _latest = const LessonPlayerState();
    final AudioEngine engine = ref.read(audioEngineFactoryProvider)();
    _engine = engine;
    _wallClock = ref.read(wallClockMsProvider);
    _subs.add(engine.positionStream.listen(_onPosition));
    _subs.add(engine.statusStream.listen(_onEngineStatus));
    _subs.add(engine.errorStream.listen(_onEngineError));
    ref.onDispose(_onDispose);
    ref.listen<PlaybackPreferences>(playbackPrefsProvider, _onPrefsChanged);
    Future<void>.microtask(() async {
      await _initialize();
      if (!_initCompleter.isCompleted) _initCompleter.complete();
    });
    return const LessonPlayerState();
  }

  // ---------------------------------------------------------------------------
  // 初始化
  // ---------------------------------------------------------------------------

  Future<void> _initialize() async {
    if (_disposed) return;
    _set(state.copyWith(status: PlayerStatus.loading, errorMessage: null));
    try {
      // 直接读仓库而不是读 autoDispose 的 lessonDetailProvider：
      // 控制器初始化是异步流程，不依赖页面监听生命周期，避免 future 中途被释放。
      final LessonDetail detail = await ref
          .read(lessonRepositoryProvider)
          .loadLesson(key.bookId, key.lessonId);
      if (_disposed) return;
      final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
      final ResourceStorage storage = await ref.read(
        resourceStorageProvider.future,
      );
      if (_disposed) return;
      final StudyProgressStore progressStore = ref.read(
        studyProgressStoreProvider,
      );

      _detail = detail;
      _storage = storage;
      _progressStore = progressStore;

      final String packKey = 'NCE${key.bookId}';
      _ukAvailable = _detectUkAvailable(detail, storage, packKey);
      _voice = _effectiveVoice(prefs.pronunciation);
      _timeline = _buildTimeline(detail, _voice);
      _initCalibrator();

      if (_timeline.isEmpty) {
        throw const LessonLoadException('本课暂无句子数据，请重新导入资源包');
      }
      final String? rel = _audioRel(_voice);
      if (rel == null || rel.isEmpty) {
        throw const LessonLoadException('未找到音频记录，请重新导入资源包');
      }
      final String audioPath = storage.resolvePackFile(packKey, rel);
      if (!File(audioPath).existsSync()) {
        throw LessonLoadException('音频文件缺失：$rel，请重新导入资源包');
      }

      final StudyProgressRecord? saved = await progressStore.load(
        key.bookId,
        key.lessonId,
      );
      if (_disposed) return;

      int startIndex = 0;
      int startPos = _timeline.sentences.first.startMs;
      bool restored = false;
      _completed = saved?.completed ?? false;
      if (saved != null && saved.lastSentenceSeq > 0) {
        final int idx = _timeline.sentences.indexWhere(
          (TimelineSentence s) => s.seq == saved.lastSentenceSeq,
        );
        if (idx >= 0) {
          final TimelineSentence s = _timeline.sentences[idx];
          if (saved.lastPositionMs >= s.startMs &&
              saved.lastPositionMs < s.endMs) {
            startIndex = idx;
            startPos = saved.lastPositionMs;
            restored =
                idx > 0 || startPos - _timeline.sentences.first.startMs >= 1500;
          } else if (idx > 0) {
            startIndex = idx;
            startPos = s.startMs;
            restored = true;
          }
        }
      }

      _set(
        state.copyWith(
          status: PlayerStatus.loading,
          currentIndex: startIndex,
          positionMs: startPos,
          durationMs: _timeline.audioDurationMs,
          totalSentences: _timeline.sentences.length,
          effectivePronunciation: _voice,
          restored: restored,
          errorMessage: null,
        ),
      );

      await _engine.load(
        audioPath,
        speed: prefs.speed,
        initialPosition: Duration(milliseconds: startPos),
      );
      if (_disposed) return;

      // 加载期间状态仍为 loading，引擎的 paused/ready 事件被忽略，这里统一置为 ready。
      if (state.status == PlayerStatus.loading) {
        _set(state.copyWith(status: PlayerStatus.ready));
      }

      if (restored) {
        _emitMessage('已恢复上次进度（第 ${startIndex + 1} 句）');
      } else if (prefs.pronunciation == Pronunciation.uk &&
          _voice == Pronunciation.us) {
        _emitMessage('该资源包不含英音，已使用美音');
      }

      if (_autoPlayRequested) {
        _autoPlayRequested = false;
        await play();
      }
    } catch (e) {
      if (_disposed) return;
      _set(
        state.copyWith(
          status: PlayerStatus.error,
          errorMessage: _friendlyError(e),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 对外操作
  // ---------------------------------------------------------------------------

  /// 进入页面后请求自动播放（自动续集切到下一课时使用）。
  void requestAutoPlay() {
    if (_disposed) return;
    if (state.status == PlayerStatus.ready ||
        state.status == PlayerStatus.paused ||
        state.status == PlayerStatus.completed) {
      unawaited(play());
      return;
    }
    if (state.status != PlayerStatus.playing) {
      _autoPlayRequested = true;
    }
  }

  /// 播放 / 继续播放。
  ///
  /// - 暂停在句内：从当前位置继续；
  /// - 停在句尾（点读结束）或整课播完：从当前句开头重播；
  /// - 位于句首预卷区间：直接继续，不重复 seek。
  Future<void> play() async {
    if (_disposed) return;
    if (_detail == null) {
      if (state.status == PlayerStatus.error) return;
      _autoPlayRequested = true;
      return;
    }
    if (state.status == PlayerStatus.playing ||
        state.status == PlayerStatus.loading ||
        state.status == PlayerStatus.idle ||
        state.status == PlayerStatus.error) {
      return;
    }
    final List<TimelineSentence> list = _timeline.sentences;
    if (list.isEmpty) return;

    final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
    final int cur = state.currentIndex.clamp(0, list.length - 1);
    final TimelineSentence s = list[cur];
    final int lower = math.max(0, s.startMs - prefs.preRollMs);
    int pos = state.positionMs;
    if (pos < lower || pos >= s.endMs) {
      pos = _sentenceStart(s, prefs.preRollMs);
      _set(state.copyWith(currentIndex: cur, positionMs: pos));
      try {
        await _engine.seek(Duration(milliseconds: pos));
      } catch (e) {
        _onEngineError('播放失败：$e');
        return;
      }
      if (_disposed) return;
    }
    _completed = false;
    _set(state.copyWith(status: PlayerStatus.playing, errorMessage: null));
    try {
      await _engine.play();
    } catch (e) {
      _onEngineError('播放失败：$e');
      return;
    }
    _resetCalibrationAnchor(pos + (_calibrator?.offsetMs ?? 0));
    _saveProgress();
  }

  /// 暂停（保持当前位置）。
  Future<void> pause() async {
    if (_disposed || state.status != PlayerStatus.playing) return;
    _set(state.copyWith(status: PlayerStatus.paused));
    try {
      await _engine.pause();
    } catch (e) {
      _onEngineError('暂停失败：$e');
    }
    _saveProgress();
  }

  Future<void> togglePlay() async {
    if (state.status == PlayerStatus.playing) {
      await pause();
    } else {
      await play();
    }
  }

  /// 点击句子 / 搜索选中 / 上一句 / 下一句：跳到该句起点并播放。
  ///
  /// 同课内只 seek，不重设音源；阅读模式保持不变（连读从该句往后连读，点读只读该句）。
  Future<void> playSentence(int index) async {
    if (_disposed || _detail == null) return;
    if (state.status == PlayerStatus.loading ||
        state.status == PlayerStatus.idle ||
        state.status == PlayerStatus.error) {
      return;
    }
    final List<TimelineSentence> list = _timeline.sentences;
    if (index < 0 || index >= list.length) return;

    final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
    final int target = _sentenceStart(list[index], prefs.preRollMs);
    _completed = false;
    _set(
      state.copyWith(
        currentIndex: index,
        positionMs: target,
        status: PlayerStatus.playing,
        errorMessage: null,
      ),
    );
    // seek 期间屏蔽位置流，避免旧位置事件在 seek 生效前再次触发句尾推进
    _busy = true;
    try {
      await _engine.seek(Duration(milliseconds: target));
    } catch (e) {
      _busy = false;
      _onEngineError('播放失败：$e');
      return;
    } finally {
      _busy = false;
    }
    if (_disposed) return;
    try {
      await _engine.play();
    } catch (e) {
      _onEngineError('播放失败：$e');
      return;
    }
    _resetCalibrationAnchor(target);
    _saveProgress();
  }

  Future<void> playNext() async {
    final int n = _timeline.sentences.length;
    if (n == 0) return;
    if (state.currentIndex >= n - 1) {
      _emitMessage('已经是最后一句');
      return;
    }
    await playSentence(state.currentIndex + 1);
  }

  Future<void> playPrevious() async {
    if (_timeline.sentences.isEmpty) return;
    if (state.currentIndex <= 0) {
      _emitMessage('已经是第一句');
      return;
    }
    await playSentence(state.currentIndex - 1);
  }

  // ---------------------------------------------------------------------------
  // 位置流驱动：高亮句 = f(position)，句边界按模式推进
  // ---------------------------------------------------------------------------

  void _onPosition(Duration position) {
    if (_disposed || _busy || _detail == null || _timeline.isEmpty) return;
    if (state.status != PlayerStatus.playing) return;
    final int raw = position.inMilliseconds;
    int effective = raw;
    final SilenceCalibrator? cal = _calibrator;
    if (cal != null && cal.hasSilences) {
      final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
      if (prefs.smartCalibrate) {
        final int elapsed = math.max(0, _wallClock() - _wallOriginMs);
        final int expected = _anchorRealPosMs + (elapsed * prefs.speed).round();
        final CalibrationUpdate? update = cal.observe(
          rawPositionMs: raw,
          expectedPositionMs: expected,
        );
        if (update != null) {
          if (update.anomaly && !_calAnomalyNotified) {
            _calAnomalyNotified = true;
            _emitMessage('本课音频对齐异常（偏移较大），已暂停自动校准；可在设置中关闭校准或反馈');
          }
          if (update.applied) _persistCalibrationOffset(cal.offsetMs);
        }
      }
      effective = cal.effectivePosition(raw);
    }
    _lastRawPosMs = raw;
    _hasLastRaw = true;
    _handlePlayingPosition(effective);
  }

  void _resetCalibrationAnchor(int realPositionMs) {
    _wallOriginMs = _wallClock();
    _anchorRealPosMs = math.max(0, realPositionMs);
  }

  void _initCalibrator() {
    final LessonDetail? detail = _detail;
    if (detail == null) return;
    final String voiceKey = _voice == Pronunciation.uk ? 'uk' : 'us';
    int initialOffset = 0;
    try {
      initialOffset =
          ref
              .read(sharedPreferencesProvider)
              .getInt(_calibrationKey(voiceKey)) ??
          0;
    } catch (_) {
      initialOffset = 0;
    }
    _calibrator = SilenceCalibrator(
      silences: detail.silencesFor(voiceKey),
      initialOffsetMs: initialOffset,
    );
    _hasLastRaw = false;
    _calAnomalyNotified = false;
    _resetCalibrationAnchor(0);
  }

  String _calibrationKey(String voiceKey) =>
      'alignment.calib.${key.bookId}.${key.lessonId}.$voiceKey';

  void _persistCalibrationOffset(int offsetMs) {
    if (_calibrator == null) return;
    final String voiceKey = _voice == Pronunciation.uk ? 'uk' : 'us';
    try {
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      unawaited(prefs.setInt(_calibrationKey(voiceKey), offsetMs));
    } catch (_) {
      // 测试或未初始化偏好存储时忽略持久化
    }
  }

  void _handlePlayingPosition(int ms) {
    int guard = 0;
    while (guard++ < 8) {
      if (_disposed || state.status != PlayerStatus.playing) return;
      final List<TimelineSentence> list = _timeline.sentences;
      if (list.isEmpty) return;
      final int cur = state.currentIndex.clamp(0, list.length - 1);
      final TimelineSentence current = list[cur];
      if (ms < current.endMs) {
        if (state.positionMs != ms) {
          _set(state.copyWith(positionMs: ms));
        }
        return;
      }
      final bool advanced = _handleSentenceBoundary(cur);
      if (!advanced) return;
      // 未 seek 的自然推进：继续用同一位置判定下一句（防 50ms 间隔 + 倍速跨过极短句）
    }
  }

  /// 处理「当前句播到句尾」。返回 true 表示已在时间轴上自然推进到下一句（调用方继续循环），
  /// false 表示已 seek / 暂停 / 完成（本次位置事件处理结束）。
  bool _handleSentenceBoundary(int cur) {
    final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
    final List<TimelineSentence> list = _timeline.sentences;
    final TimelineSentence current = list[cur];
    final bool isLast = cur == list.length - 1;

    // 1) 单句循环：不论模式，播完重播本句（优先级最高）
    if (prefs.afterPlaybackMode == AfterPlaybackMode.sentenceLoop) {
      final int target = _sentenceStart(current, prefs.preRollMs);
      _set(state.copyWith(currentIndex: cur, positionMs: target));
      _resetCalibrationAnchor(target);
      _runGuarded(() => _engine.seek(Duration(milliseconds: target)));
      return false;
    }

    // 2) 点读：只读当前句，播完即停（最后一句同样停住，不触发整课结束行为）
    if (prefs.readingMode == ReadingMode.point) {
      _set(
        state.copyWith(status: PlayerStatus.paused, positionMs: current.endMs),
      );
      _runGuarded(_engine.pause);
      _saveProgress();
      return false;
    }

    // 3) 连读 / 听读：还有下一句则推进
    if (!isLast) {
      final TimelineSentence next = list[cur + 1];
      final int target = _sentenceStart(next, prefs.preRollMs);
      final bool needSeek =
          prefs.preRollMs > 0 || next.startMs != current.endMs;
      if (!needSeek) {
        // 时间轴连续（v3 数据默认）：位置自然越过边界，只需切换高亮
        _set(state.copyWith(currentIndex: cur + 1, positionMs: current.endMs));
        _saveProgress();
        return true;
      }
      _set(state.copyWith(currentIndex: cur + 1, positionMs: target));
      _runGuarded(() => _engine.seek(Duration(milliseconds: target)));
      _saveProgress();
      return false;
    }

    // 4) 最后一句播完：按「播完后」处理
    _handleLessonFinished(prefs);
    return false;
  }

  void _handleLessonFinished(PlaybackPreferences prefs) {
    final List<TimelineSentence> list = _timeline.sentences;
    if (list.isEmpty) return;
    final TimelineSentence last = list.last;

    switch (prefs.afterPlaybackMode) {
      case AfterPlaybackMode.articleLoop:
        final TimelineSentence first = list.first;
        final int target = _sentenceStart(first, prefs.preRollMs);
        _completed = false;
        _set(
          state.copyWith(
            status: PlayerStatus.playing,
            currentIndex: 0,
            positionMs: target,
          ),
        );
        _resetCalibrationAnchor(target);
        _runGuarded(() => _engine.seek(Duration(milliseconds: target)));
        _saveProgress();
      case AfterPlaybackMode.autoContinue:
        _completed = true;
        _set(
          state.copyWith(
            status: PlayerStatus.completed,
            currentIndex: list.length - 1,
            positionMs: last.endMs,
            autoContinueTick: state.autoContinueTick + 1,
          ),
        );
        _runGuarded(_engine.pause);
        _saveProgress();
      case AfterPlaybackMode.endPlayback:
      case AfterPlaybackMode.sentenceLoop:
        _completed = true;
        _set(
          state.copyWith(
            status: PlayerStatus.completed,
            currentIndex: list.length - 1,
            positionMs: last.endMs,
          ),
        );
        _runGuarded(_engine.pause);
        _saveProgress();
    }
  }

  // ---------------------------------------------------------------------------
  // 引擎事件
  // ---------------------------------------------------------------------------

  void _onEngineStatus(AudioEngineStatus engineStatus) {
    if (_disposed) return;
    switch (engineStatus) {
      case AudioEngineStatus.playing:
        if (state.status == PlayerStatus.ready ||
            state.status == PlayerStatus.paused) {
          _set(
            state.copyWith(status: PlayerStatus.playing, errorMessage: null),
          );
          final int offset = _calibrator?.offsetMs ?? 0;
          _resetCalibrationAnchor(
            _hasLastRaw
                ? math.max(0, _lastRawPosMs - offset)
                : state.positionMs,
          );
        }
      case AudioEngineStatus.paused:
        if (state.status == PlayerStatus.playing) {
          // 外部中断（来电、其他 App 抢占、拔出耳机）：暂停并保留位置
          _set(state.copyWith(status: PlayerStatus.paused));
          _saveProgress();
          _emitMessage('播放已暂停');
        }
      case AudioEngineStatus.completed:
        if (state.status == PlayerStatus.playing && !_busy) {
          _handleAudioCompleted();
        }
      case AudioEngineStatus.error:
      case AudioEngineStatus.loading:
      case AudioEngineStatus.idle:
        break;
    }
  }

  void _handleAudioCompleted() {
    final List<TimelineSentence> list = _timeline.sentences;
    if (list.isEmpty) return;
    _busy = true;
    final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
    // 音频自然播完（正常不会发生：末句 endMs 早于音频尾静音）：按整课结束处理
    if (state.currentIndex != list.length - 1) {
      _set(state.copyWith(currentIndex: list.length - 1));
    }
    _handleLessonFinished(prefs);
  }

  void _onEngineError(String message) {
    if (_disposed) return;
    _set(state.copyWith(status: PlayerStatus.error, errorMessage: message));
  }

  // ---------------------------------------------------------------------------
  // 偏好变化（倍速 / 英美音）
  // ---------------------------------------------------------------------------

  void _onPrefsChanged(PlaybackPreferences? prev, PlaybackPreferences next) {
    if (_disposed || prev == null) return;
    if (next.speed != prev.speed) {
      unawaited(_safely(() => _engine.setSpeed(next.speed)));
      // 倍速变化后重置校准锚点，避免期望位置按新旧倍速混合推算产生漂移
      _resetCalibrationAnchor(_hasLastRaw ? _lastRawPosMs : state.positionMs);
    }
    if (next.pronunciation != prev.pronunciation) {
      unawaited(_switchVoice(next.pronunciation));
    }
  }

  Future<void> _switchVoice(Pronunciation requested) async {
    if (_disposed || _detail == null) return;
    final Pronunciation effective = _effectiveVoice(requested);
    if (effective == _voice) {
      if (requested == Pronunciation.uk && effective == Pronunciation.us) {
        _emitMessage('该资源包不含英音，已使用美音');
      }
      return;
    }

    final LessonDetail detail = _detail!;
    final PlaybackPreferences prefs = ref.read(playbackPrefsProvider);
    final bool wasPlaying = state.status == PlayerStatus.playing;
    final int idx = _timeline.isEmpty
        ? 0
        : state.currentIndex.clamp(0, _timeline.sentences.length - 1);
    final String? rel = _audioRel(effective);
    if (rel == null || rel.isEmpty) {
      _emitMessage('未找到对应音频文件');
      return;
    }
    final String audioPath = _storage!.resolvePackFile('NCE${key.bookId}', rel);
    if (!File(audioPath).existsSync()) {
      _emitMessage('未找到对应音频文件，已保留当前发音');
      return;
    }

    _voice = effective;
    _timeline = _buildTimeline(detail, effective);
    _initCalibrator();
    final TimelineSentence? sentence = _timeline.sentenceAt(idx);
    final int target = sentence == null
        ? 0
        : _sentenceStart(sentence, prefs.preRollMs);

    _set(
      state.copyWith(
        status: PlayerStatus.loading,
        currentIndex: idx,
        positionMs: target,
        durationMs: _timeline.audioDurationMs,
        totalSentences: _timeline.sentences.length,
        effectivePronunciation: effective,
        errorMessage: null,
      ),
    );

    _busy = true;
    try {
      await _engine.load(
        audioPath,
        speed: prefs.speed,
        initialPosition: Duration(milliseconds: target),
      );
      if (_disposed) return;
      if (wasPlaying) {
        _set(state.copyWith(status: PlayerStatus.playing));
        await _engine.play();
        _resetCalibrationAnchor(target);
      } else {
        _set(state.copyWith(status: PlayerStatus.paused));
      }
    } catch (e) {
      _onEngineError('切换发音失败：$e');
      return;
    } finally {
      _busy = false;
    }
    if (!_disposed) {
      _emitMessage(effective == Pronunciation.uk ? '已切换英式发音' : '已切换美式发音');
      _saveProgress();
    }
  }

  // ---------------------------------------------------------------------------
  // 工具
  // ---------------------------------------------------------------------------

  void _set(LessonPlayerState next) {
    if (_disposed) return;
    if (next == _latest) return;
    _latest = next;
    state = next;
  }

  void _emitMessage(String message) {
    if (_disposed) return;
    _set(state.copyWith(message: message, messageTick: state.messageTick + 1));
  }

  /// 执行一次需要屏蔽位置流的引擎操作（seek/pause），完成后恢复位置处理。
  void _runGuarded(Future<void> Function() operation) {
    _busy = true;
    unawaited(() async {
      try {
        await operation();
      } catch (e) {
        _onEngineError('音频操作失败：$e');
      } finally {
        _busy = false;
      }
    }());
  }

  Future<void> _safely(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (e) {
      _onEngineError('音频操作失败：$e');
    }
  }

  int _sentenceStart(TimelineSentence sentence, int preRollMs) =>
      math.max(0, sentence.startMs - preRollMs);

  PlaybackTimeline _buildTimeline(LessonDetail detail, Pronunciation voice) {
    return PlaybackTimeline.build(
      sentences: detail.sentences,
      voice: voice,
      durationMs: detail.lesson.durationMs,
      ukDurationMs: detail.lesson.ukDurationMs,
    );
  }

  bool _detectUkAvailable(
    LessonDetail detail,
    ResourceStorage storage,
    String packKey,
  ) {
    if (!detail.hasUkRecording) return false;
    final String rel = detail.lesson.ukAudio!;
    return File(storage.resolvePackFile(packKey, rel)).existsSync();
  }

  Pronunciation _effectiveVoice(Pronunciation requested) {
    if (requested == Pronunciation.uk && _ukAvailable) {
      return Pronunciation.uk;
    }
    return Pronunciation.us;
  }

  String? _audioRel(Pronunciation voice) {
    final LessonDetail? detail = _detail;
    if (detail == null) return null;
    return voice == Pronunciation.uk
        ? detail.lesson.ukAudio
        : detail.lesson.usAudio;
  }

  String _friendlyError(Object error) {
    if (error is LessonLoadException) return error.message;
    if (error is FileSystemException) return '读取音频文件失败：${error.message}';
    return '播放器初始化失败：$error';
  }

  void _saveProgress({bool? completed}) {
    final StudyProgressStore? store = _progressStore;
    if (store == null || _timeline.isEmpty) return;
    final LessonPlayerState snapshot = _latest;
    final int idx = snapshot.currentIndex.clamp(
      0,
      _timeline.sentences.length - 1,
    );
    final TimelineSentence sentence = _timeline.sentences[idx];
    int pos = snapshot.positionMs;
    if (pos < 0) pos = 0;
    final int duration = _timeline.audioDurationMs;
    if (duration > 0 && pos > duration) pos = duration;
    unawaited(
      _safely(
        () => store.save(
          key.bookId,
          key.lessonId,
          lastSentenceSeq: sentence.seq,
          lastPositionMs: pos,
          completed: completed ?? _completed,
        ),
      ),
    );
  }

  void _onDispose() {
    if (_disposed) return;
    // 退出/切课前保存进度（此时 state 仍可读；onDispose 中不能再用 ref）
    _saveProgress();
    _disposed = true;
    for (final StreamSubscription<Object?> sub in _subs) {
      unawaited(sub.cancel());
    }
    _subs.clear();
    unawaited(_engine.dispose());
    if (!_initCompleter.isCompleted) _initCompleter.complete();
  }
}
