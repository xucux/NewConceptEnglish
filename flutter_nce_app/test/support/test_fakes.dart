import 'dart:async';
import 'dart:io';

import 'package:english_learn/core/audio/audio_engine.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:english_learn/core/tts/word_tts.dart';
import 'package:english_learn/features/books/domain/lesson.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/lesson/application/player_controller.dart';
import 'package:english_learn/features/lesson/data/lesson_repository.dart';
import 'package:english_learn/features/lesson/data/playback_prefs_store.dart';
import 'package:english_learn/features/lesson/data/study_progress_store.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/playback_preferences.dart';
import 'package:english_learn/features/lesson/domain/player_state.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:english_learn/features/lesson/data/playback_prefs_store.dart';
export 'package:english_learn/features/lesson/data/study_progress_store.dart';

/// 假音频引擎：记录所有调用，并允许测试手动推送位置/状态/错误事件。
class FakeAudioEngine implements AudioEngine {
  final StreamController<Duration> _positions =
      StreamController<Duration>.broadcast();
  final StreamController<AudioEngineStatus> _statuses =
      StreamController<AudioEngineStatus>.broadcast();
  final StreamController<String> _errors = StreamController<String>.broadcast();

  final List<String> loadedPaths = <String>[];
  final List<Duration> seeks = <Duration>[];
  final List<double> speedCalls = <double>[];
  double? lastSpeed;
  Duration? lastInitialPosition;
  int playCalls = 0;
  int pauseCalls = 0;
  bool disposed = false;
  Object? loadError;

  @override
  Stream<Duration> get positionStream => _positions.stream;

  @override
  Stream<AudioEngineStatus> get statusStream => _statuses.stream;

  @override
  Stream<String> get errorStream => _errors.stream;

  @override
  Future<void> load(
    String filePath, {
    double speed = 1.0,
    Duration initialPosition = Duration.zero,
  }) async {
    if (loadError != null) throw loadError!;
    loadedPaths.add(filePath);
    lastSpeed = speed;
    lastInitialPosition = initialPosition;
    _statuses.add(AudioEngineStatus.loading);
    _statuses.add(AudioEngineStatus.paused);
  }

  @override
  Future<void> play() async {
    playCalls++;
    _statuses.add(AudioEngineStatus.playing);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    _statuses.add(AudioEngineStatus.paused);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _positions.add(position);
  }

  @override
  Future<void> setSpeed(double speed) async {
    speedCalls.add(speed);
    lastSpeed = speed;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _positions.close();
    await _statuses.close();
    await _errors.close();
  }

  void emitPosition(int ms) {
    if (!_positions.isClosed) _positions.add(Duration(milliseconds: ms));
  }

  void emitStatus(AudioEngineStatus status) {
    if (!_statuses.isClosed) _statuses.add(status);
  }

  void emitError(String message) {
    if (!_errors.isClosed) _errors.add(message);
  }
}

/// 假单词朗读：记录每次调用；`succeed=false` 模拟设备 TTS 不可用（触发例句音频回退）。
class FakeWordTts implements WordTts {
  FakeWordTts({this.succeed = true});

  bool succeed;
  final List<({String word, String meaningCn, Pronunciation pronunciation})>
  calls = <({String word, String meaningCn, Pronunciation pronunciation})>[];
  int stopCalls = 0;

  List<({String word, String meaningCn, Pronunciation pronunciation})> get speakCalls =>
      calls;

  @override
  Future<bool> speakWord({
    required String word,
    required String meaningCn,
    required Pronunciation pronunciation,
  }) async {
    calls.add((word: word, meaningCn: meaningCn, pronunciation: pronunciation));
    return succeed;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {}
}

class FakeLessonRepository implements LessonRepository {
  FakeLessonRepository(this.details);

  final Map<int, LessonDetail> details;

  @override
  Future<LessonDetail> loadLesson(int bookId, int lessonId) async {
    final LessonDetail? detail = details[lessonId];
    if (detail == null) {
      throw LessonLoadException('未找到第 $lessonId 课');
    }
    return detail;
  }
}

/// 等待微任务/事件队列排空（FakeAsync 下使用 Duration.zero 多次）。
Future<void> settle([int times = 12]) async {
  for (int i = 0; i < times; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

List<Sentence> defaultSentences() => const <Sentence>[
  Sentence(
    seq: 1,
    kind: 'title',
    en: 'Lesson 1',
    cn: '第1课',
    startMs: 600,
    endMs: 2600,
  ),
  Sentence(
    seq: 2,
    en: 'Excuse me!',
    cn: '打扰一下！',
    startMs: 2600,
    endMs: 5600,
  ),
  Sentence(
    seq: 3,
    en: 'Thank you very much.',
    cn: '非常感谢您。',
    startMs: 5600,
    endMs: 8600,
  ),
];

LessonDetail buildDetail({
  int id = 1,
  int bookId = 1,
  String title = 'Excuse Me!',
  String indexText = '1&2',
  List<Sentence>? sentences,
  List<String> bookVoices = const <String>['us', 'uk'],
  String? ukAudio = 'audio/uk/l001.mp3',
  String? usAudio = 'audio/us/l001.mp3',
  int durationMs = 10000,
  int? ukDurationMs = 8000,
  List<LessonWord> words = const <LessonWord>[],
  List<SilenceRange> silencesUs = const <SilenceRange>[],
  List<SilenceRange> silencesUk = const <SilenceRange>[],
  List<AlignmentWord> wordsUs = const <AlignmentWord>[],
  List<AlignmentWord> wordsUk = const <AlignmentWord>[],
}) {
  final List<Sentence> list = sentences ?? defaultSentences();
  return LessonDetail(
    lesson: Lesson(
      id: id,
      bookId: bookId,
      title: title,
      indexText: indexText,
      sentenceCount: list.length,
      usAudio: usAudio ?? '',
      ukAudio: ukAudio,
      durationMs: durationMs,
      ukDurationMs: ukDurationMs,
    ),
    sentences: list,
    words: words,
    bookVoices: bookVoices,
    silencesUs: silencesUs,
    silencesUk: silencesUk,
    wordsUs: wordsUs,
    wordsUk: wordsUk,
  );
}

/// 在临时目录下准备资源包的音频文件，返回 storage。
ResourceStorage prepareStorage({
  required Directory dir,
  List<LessonDetail> details = const <LessonDetail>[],
  bool createUsFiles = true,
  bool createUkFiles = true,
}) {
  final ResourceStorage storage = ResourceStorage(rootDir: dir);
  for (final LessonDetail detail in details) {
    final String packKey = 'NCE${detail.lesson.bookId}';
    final List<String> rels = <String>[
      if (createUsFiles && detail.lesson.usAudio.isNotEmpty)
        detail.lesson.usAudio,
      if (createUkFiles &&
          detail.lesson.ukAudio != null &&
          detail.lesson.ukAudio!.isNotEmpty)
        detail.lesson.ukAudio!,
    ];
    for (final String rel in rels) {
      final File file = File(storage.resolvePackFile(packKey, rel));
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(<int>[0, 1, 2, 3]);
    }
  }
  return storage;
}

/// 播放内核测试脚手架：真实控制器 + 假引擎/假仓库/内存进度与偏好存储 + 临时目录。
class PlayerHarness {
  PlayerHarness({
    required this.container,
    required this.engine,
    required this.progressStore,
    required this.prefsStore,
    required this.storage,
    required this.dir,
    required this.lessonKey,
    required this.subscription,
  });

  final ProviderContainer container;
  final FakeAudioEngine engine;
  final MemoryStudyProgressStore progressStore;
  final MemoryPlaybackPrefsStore prefsStore;
  final ResourceStorage storage;
  final Directory dir;
  final LessonKey lessonKey;
  final ProviderSubscription<LessonPlayerState> subscription;

  LessonPlayerController get controller =>
      container.read(lessonPlayerProvider(lessonKey).notifier);

  LessonPlayerState get state => container.read(lessonPlayerProvider(lessonKey));

  PlaybackPrefsNotifier get prefs =>
      container.read(playbackPrefsProvider.notifier);

  bool _disposed = false;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    subscription.close();
    container.dispose();
    await settle();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}

Future<PlayerHarness> createPlayerHarness({
  LessonDetail? detail,
  List<LessonDetail>? details,
  PlaybackPreferences prefs = const PlaybackPreferences(),
  StudyProgressRecord? progress,
  bool createUsFiles = true,
  bool createUkFiles = true,
  bool waitInit = true,
  LessonKey key = (bookId: 1, lessonId: 1),
  int Function()? wallClock,
  SharedPreferences? sharedPreferences,
}) async {
  final Directory dir = Directory.systemTemp.createTempSync('nce_player_test_');
  final LessonDetail primary = detail ?? buildDetail();
  final Map<int, LessonDetail> map = <int, LessonDetail>{
    primary.lesson.id: primary,
    for (final LessonDetail d in details ?? const <LessonDetail>[])
      d.lesson.id: d,
  };
  final ResourceStorage storage = prepareStorage(
    dir: dir,
    details: map.values.toList(),
    createUsFiles: createUsFiles,
    createUkFiles: createUkFiles,
  );
  final FakeAudioEngine engine = FakeAudioEngine();
  final MemoryStudyProgressStore progressStore = MemoryStudyProgressStore();
  if (progress != null) {
    progressStore.records['${key.bookId}:${key.lessonId}'] = progress;
  }
  final MemoryPlaybackPrefsStore prefsStore = MemoryPlaybackPrefsStore(prefs);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      lessonRepositoryProvider.overrideWithValue(FakeLessonRepository(map)),
      resourceStorageProvider.overrideWith((Ref ref) async => storage),
      studyProgressStoreProvider.overrideWithValue(progressStore),
      playbackPrefsStoreProvider.overrideWithValue(prefsStore),
      audioEngineFactoryProvider.overrideWithValue(() => engine),
      if (wallClock != null) wallClockMsProvider.overrideWithValue(wallClock),
      if (sharedPreferences != null)
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    ],
  );
  final ProviderSubscription<LessonPlayerState> sub = container.listen(
    lessonPlayerProvider(key),
    (_, _) {},
  );
  final LessonPlayerController controller = container.read(
    lessonPlayerProvider(key).notifier,
  );
  if (waitInit) {
    await controller.initialized;
    await settle();
  }
  return PlayerHarness(
    container: container,
    engine: engine,
    progressStore: progressStore,
    prefsStore: prefsStore,
    storage: storage,
    dir: dir,
    lessonKey: key,
    subscription: sub,
  );
}
