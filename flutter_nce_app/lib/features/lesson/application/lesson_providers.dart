import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_engine.dart';
import '../../../core/audio/just_audio_engine.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/storage/storage_providers.dart';
import '../data/lesson_repository.dart';
import '../data/playback_prefs_store.dart';
import '../data/study_progress_store.dart';
import '../domain/lesson_detail.dart';
import '../domain/playback_options.dart';
import '../domain/playback_preferences.dart';
import '../domain/player_state.dart';
import 'player_controller.dart';

/// 课文页定位键：(册, 课)。
typedef LessonKey = ({int bookId, int lessonId});

/// 音频引擎工厂：默认创建 just_audio 引擎；测试覆盖为假引擎。
final audioEngineFactoryProvider = Provider<AudioEngine Function()>(
  (Ref ref) => () => JustAudioEngine(),
);

final lessonRepositoryProvider = Provider<LessonRepository>(
  (Ref ref) => DriftLessonRepository(ref.watch(appDatabaseProvider)),
);

final studyProgressStoreProvider = Provider<StudyProgressStore>(
  (Ref ref) => DriftStudyProgressStore(ref.watch(appDatabaseProvider)),
);

final playbackPrefsStoreProvider = Provider<PlaybackPrefsStore>(
  (Ref ref) => SharedPrefsPlaybackStore(ref.watch(sharedPreferencesProvider)),
);

/// 播放偏好（全局唯一，设置面板 / 播放设置页 / 播放内核共用）。
class PlaybackPrefsNotifier extends Notifier<PlaybackPreferences> {
  PlaybackPrefsStore get _store => ref.read(playbackPrefsStoreProvider);

  @override
  PlaybackPreferences build() => _store.load();

  void _update(PlaybackPreferences next) {
    if (next == state) return;
    state = next;
    unawaited(_store.save(next));
  }

  void setPronunciation(Pronunciation value) =>
      _update(state.copyWith(pronunciation: value));

  void setReadingMode(ReadingMode value) =>
      _update(state.copyWith(readingMode: value));

  void cycleReadingMode() {
    const List<ReadingMode> modes = ReadingMode.values;
    final int next = (modes.indexOf(state.readingMode) + 1) % modes.length;
    setReadingMode(modes[next]);
  }

  void setAfterPlaybackMode(AfterPlaybackMode value) =>
      _update(state.copyWith(afterPlaybackMode: value));

  void setAutoFollowMode(AutoFollowMode value) =>
      _update(state.copyWith(autoFollowMode: value));

  void setTextDisplayMode(TextDisplayMode value) =>
      _update(state.copyWith(textDisplayMode: value));

  void toggleTextDisplay() => setTextDisplayMode(state.textDisplayMode.next);

  void setFontSize(double value) {
    final double clamped = value
        .clamp(PlaybackPreferences.minFontSize, PlaybackPreferences.maxFontSize)
        .toDouble();
    _update(state.copyWith(fontSize: clamped));
  }

  void setSpeed(double value) {
    if (!PlaybackPreferences.speedOptions.contains(value)) return;
    _update(state.copyWith(speed: value));
  }

  void setPreRollMs(int value) {
    if (!PlaybackPreferences.preRollOptions.contains(value)) return;
    _update(state.copyWith(preRollMs: value));
  }

  void setSmartCalibrate(bool value) {
    _update(state.copyWith(smartCalibrate: value));
  }
}

/// 墙钟毫秒提供者（测试可覆盖为可控时钟，用于运行时静音校准）。
final wallClockMsProvider = Provider<int Function()>((Ref ref) {
  return () => DateTime.now().millisecondsSinceEpoch;
});

final playbackPrefsProvider =
    NotifierProvider<PlaybackPrefsNotifier, PlaybackPreferences>(
      PlaybackPrefsNotifier.new,
    );

/// 课文详情（课次 + 句子 + 单词 + 发音列表）。
final lessonDetailProvider = FutureProvider.autoDispose
    .family<LessonDetail, LessonKey>(
      (Ref ref, LessonKey key) =>
          ref.watch(lessonRepositoryProvider).loadLesson(key.bookId, key.lessonId),
    );

/// 课文播放内核（位置驱动状态机）。离开页面自动释放并保存进度。
final lessonPlayerProvider = NotifierProvider.autoDispose
    .family<LessonPlayerController, LessonPlayerState, LessonKey>(
      LessonPlayerController.new,
    );
