import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart'
    hide Sentence, AlignmentWord;
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:english_learn/features/lesson/domain/playback_timeline.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/shadowing/application/speech_engines.dart';
import 'package:english_learn/features/shadowing/domain/audio_stats.dart';
import 'package:english_learn/features/shadowing/domain/realtime_align_tracker.dart';
import 'package:english_learn/features/shadowing/domain/shadowing_scorer.dart';
import 'package:english_learn/features/shadowing/presentation/shadowing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fakes.dart';

Uint8List makeWav({
  required int toneMs,
  int silenceMs = 0,
  int tone2Ms = 0,
  int sampleRate = 16000,
  double amplitude = 0.25,
}) {
  final List<int> pcm = <int>[];
  void addTone(int ms) {
    final int n = sampleRate * ms ~/ 1000;
    for (int i = 0; i < n; i++) {
      final double v = amplitude * (i % 2 == 0 ? 1 : -1);
      final int s = (v * 32767).round().clamp(-32768, 32767);
      pcm.add(s & 0xff);
      pcm.add((s >> 8) & 0xff);
    }
  }

  addTone(toneMs);
  for (int i = 0; i < sampleRate * silenceMs ~/ 1000; i++) {
    pcm.add(0);
    pcm.add(0);
  }
  if (tone2Ms > 0) addTone(tone2Ms);
  final int dataLen = pcm.length;
  final ByteData header = ByteData(44);
  void ascii(int off, String s) {
    for (int i = 0; i < s.length; i++) {
      header.setUint8(off + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + dataLen, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, 1, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, dataLen, Endian.little);
  return Uint8List.fromList(<int>[...header.buffer.asUint8List(), ...pcm]);
}

class FakeRecorder implements ShadowingRecorder {
  FakeRecorder(this.wavBytes);

  final Uint8List wavBytes;
  bool permission = true;
  String? currentPath;
  int startCalls = 0;
  int stopCalls = 0;
  bool cancelled = false;

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<void> startRecording(String wavPath) async {
    startCalls++;
    currentPath = wavPath;
    File(wavPath).parent.createSync(recursive: true);
    File(wavPath).writeAsBytesSync(wavBytes);
  }

  @override
  Future<Stream<Uint8List>?> startPcmStream() async => null;

  @override
  Future<String?> stop() async {
    stopCalls++;
    return currentPath;
  }

  @override
  Future<void> cancel() async {
    cancelled = true;
  }

  @override
  Future<void> dispose() async {}
}

class FakeOfflineAsr implements OfflineAsrEngine {
  FakeOfflineAsr(this.text);

  String text;
  int calls = 0;
  String? lastModelDir;

  @override
  Future<AsrTranscript> transcribeWav(
    String wavPath, {
    required String modelDir,
  }) async {
    calls++;
    lastModelDir = modelDir;
    return AsrTranscript(text: text);
  }

  @override
  Future<void> dispose() async {}
}

class FakeStreamingSession implements StreamingAsrSession {
  String _text = '';

  @override
  String acceptPcm16(Uint8List bytes) {
    _text = 'excuse me';
    return _text;
  }

  @override
  String get text => _text;

  @override
  void reset() => _text = '';

  @override
  Future<void> dispose() async {}
}

class FakeStreamingEngine implements StreamingAsrEngine {
  @override
  Future<StreamingAsrSession> open({required String modelDir}) async =>
      FakeStreamingSession();
}

class StreamingFakeRecorder implements ShadowingRecorder {
  final StreamController<Uint8List> _pcm = StreamController<Uint8List>();
  int startCalls = 0;
  int streamCalls = 0;
  int stopCalls = 0;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> startRecording(String wavPath) async {
    startCalls++;
  }

  @override
  Future<Stream<Uint8List>?> startPcmStream() async {
    streamCalls++;
    return _pcm.stream;
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    return null;
  }

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {
    if (!_pcm.isClosed) await _pcm.close();
  }

  void emitPcm(Uint8List bytes) {
    if (!_pcm.isClosed) _pcm.add(bytes);
  }
}

class FakePlayer implements ShadowingPlayer {
  final List<({String path, int startMs, int? endMs})> plays =
      <({String path, int startMs, int? endMs})>[];
  final StreamController<bool> _playing = StreamController<bool>.broadcast();
  int stopCalls = 0;

  @override
  Stream<bool> get playingStream => _playing.stream;

  @override
  Future<void> playFile(String path, {int startMs = 0, int? endMs}) async {
    plays.add((path: path, startMs: startMs, endMs: endMs));
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    await _playing.close();
  }
}

Future<void> _writeFakeModel(Directory modelsDir, String id) async {
  final Directory dir = Directory(p.join(modelsDir.path, id));
  await dir.create(recursive: true);
  final File f = File(p.join(dir.path, 'encoder.onnx'));
  await f.writeAsBytes(<int>[1, 2, 3, 4]);
  await File(p.join(dir.path, '.verified.json')).writeAsString(
    jsonEncode(<String, dynamic>{
      'zipSha256': 'x',
      'files': <String, dynamic>{
        'encoder.onnx': <String, dynamic>{'size': 4, 'sha256': 'ignored'},
      },
    }),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ShadowingScorer（文本 60 + 完整度 20 + 流利度 20）', () {
    test('完全正确：文本 60、时长比例合适完整度 20、流利度按静音/停顿/电平评分', () {
      final ShadowingScore s = ShadowingScorer.score(
        targetText: 'Excuse me!',
        recognizedText: 'excuse me',
        recordedDurationMs: 2400,
        targetDurationMs: 3000,
        audioStats: const AudioStats(
          durationMs: 2400,
          activeMs: 2200,
          pauseCount: 0,
          rms: 0.15,
        ),
      );
      expect(s.textScore, 60);
      expect(s.completenessScore, 20);
      expect(s.fluencyScore, greaterThanOrEqualTo(18));
      expect(s.total, s.textScore + s.completenessScore + s.fluencyScore);
      expect(s.wer, 0);
      expect(s.passed, isTrue);
      expect(
        s.words.map((ShadowWordResult w) => w.status),
        everyElement(ShadowWordStatus.correct),
      );
      expect(s.feedback, contains('朗读完整流利，继续保持'));
    });

    test('读错一个词：WER=0.5 → 文本 30，词级标记 wrong 并带识别词', () {
      final ShadowingScore s = ShadowingScorer.score(
        targetText: 'Excuse me!',
        recognizedText: 'excuse you',
        recordedDurationMs: 2400,
        targetDurationMs: 3000,
      );
      expect(s.wer, 0.5);
      expect(s.textScore, 30);
      expect(s.words[0].status, ShadowWordStatus.correct);
      expect(s.words[1].status, ShadowWordStatus.wrong);
      expect(s.words[1].recognized, 'you');
      expect(s.feedback.any((String f) => f.contains('读错 1 个词')), isTrue);
    });

    test('漏词与多词计入 WER；空识别得 0 分文本', () {
      final ShadowingScore s = ShadowingScorer.score(
        targetText: 'Is this your handbag?',
        recognizedText: 'is this handbag',
        recordedDurationMs: 2600,
        targetDurationMs: 3000,
      );
      expect(s.wer, 0.25);
      expect(s.textScore, 45);
      expect(s.words[2].status, ShadowWordStatus.missing);
      expect(s.feedback.any((String f) => f.contains('漏读 1 个词')), isTrue);

      final ShadowingScore empty = ShadowingScorer.score(
        targetText: 'Excuse me!',
        recognizedText: '',
        recordedDurationMs: 0,
        targetDurationMs: 3000,
      );
      expect(empty.textScore, 0);
      expect(empty.total, 12);
      expect(empty.passed, isFalse);
    });

    test('完整度随时长比例：过短偏低，过长衰减', () {
      final ShadowingScore short = ShadowingScorer.score(
        targetText: 'Excuse me',
        recognizedText: 'excuse me',
        recordedDurationMs: 500,
        targetDurationMs: 3000,
      );
      expect(short.completenessScore, lessThan(10));
      final ShadowingScore long = ShadowingScorer.score(
        targetText: 'Excuse me',
        recognizedText: 'excuse me',
        recordedDurationMs: 6000,
        targetDurationMs: 3000,
      );
      expect(long.completenessScore, lessThan(20));
      expect(long.completenessScore, greaterThan(0));
    });

    test('流利度随静音占比与停顿次数下降', () {
      final ShadowingScore good = ShadowingScorer.score(
        targetText: 'Excuse me',
        recognizedText: 'excuse me',
        recordedDurationMs: 2500,
        targetDurationMs: 3000,
        audioStats: const AudioStats(
          durationMs: 2500,
          activeMs: 2400,
          pauseCount: 0,
          rms: 0.2,
        ),
      );
      final ShadowingScore bad = ShadowingScorer.score(
        targetText: 'Excuse me',
        recognizedText: 'excuse me',
        recordedDurationMs: 2500,
        targetDurationMs: 3000,
        audioStats: const AudioStats(
          durationMs: 2500,
          activeMs: 1000,
          pauseCount: 5,
          rms: 0.005,
        ),
      );
      expect(bad.fluencyScore, lessThan(good.fluencyScore));
      expect(good.fluencyScore, lessThanOrEqualTo(20));
      expect(bad.feedback.any((String f) => f.contains('停顿偏多')), isTrue);
    });

    test('JSON 往返', () {
      final ShadowingScore s = ShadowingScorer.score(
        targetText: 'Thank you',
        recognizedText: 'thank you',
        recordedDurationMs: 1500,
        targetDurationMs: 2000,
      );
      final ShadowingScore back = ShadowingScore.fromJson(s.toJson());
      expect(back.total, s.total);
      expect(back.words.length, 2);
      expect(back.textScore, s.textScore);
    });
  });

  group('AudioStats 分析', () {
    test('发声帧/停顿/电平统计', () {
      final Uint8List wav = makeWav(toneMs: 500, silenceMs: 400, tone2Ms: 500);
      final AudioStats stats = analyzePcm16Wav(wav);
      expect(stats.durationMs, 1400);
      expect(stats.activeMs, inInclusiveRange(900, 1050));
      expect(stats.pauseCount, 1);
      expect(stats.rms, greaterThan(0.05));
    });

    test('空/非法 wav 返回零值', () {
      final AudioStats stats = analyzePcm16Wav(Uint8List(4));
      expect(stats.durationMs, 0);
    });

    test('裸 PCM 封装 WAV：RIFF 头正确且可被静音分析解析', () {
      final Uint8List wav = makeWav(toneMs: 300, silenceMs: 300, tone2Ms: 300);
      final Uint8List pcm = Uint8List.sublistView(wav, 44);
      final Uint8List encoded = encodePcm16Wav(pcm);
      expect(encoded.length, 44 + pcm.length);
      expect(String.fromCharCodes(encoded.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(encoded.sublist(8, 12)), 'WAVE');
      final AudioStats stats = analyzePcm16Wav(encoded);
      expect(stats.durationMs, 900);
      expect(stats.activeMs, greaterThan(400));
      expect(stats.rms, greaterThan(0.05));
    });
  });

  group('RealtimeAlignTracker 实时纠偏', () {
    test('连续 2 次命中下一句 → corrected=true 信号', () {
      final RealtimeAlignTracker t = RealtimeAlignTracker(
        sentenceWords: <List<String>>[
          <String>['lesson', 'one'],
          <String>['how', 'are', 'you'],
        ],
      );
      expect(t.observe('how are', highlightedIndex: 0), isNull);
      final RealtimeAlignSignal? s = t.observe(
        'how are you',
        highlightedIndex: 0,
      );
      expect(s, isNotNull);
      expect(s!.sentenceIndex, 1);
      expect(s.corrected, isTrue);
      expect(s.hitRate, greaterThanOrEqualTo(0.6));
    });

    test('命中当前句 → corrected=false 并给出词进度', () {
      final RealtimeAlignTracker t = RealtimeAlignTracker(
        sentenceWords: <List<String>>[
          <String>['excuse', 'me'],
          <String>['thank', 'you'],
        ],
      );
      t.observe('excuse', highlightedIndex: 0);
      final RealtimeAlignSignal? s = t.observe(
        'excuse me',
        highlightedIndex: 0,
      );
      expect(s, isNotNull);
      expect(s!.corrected, isFalse);
      expect(s.lastMatchedWordIndex, 1);
    });

    test('低命中率/空文本不触发', () {
      final RealtimeAlignTracker t = RealtimeAlignTracker(
        sentenceWords: <List<String>>[
          <String>['excuse', 'me'],
        ],
      );
      for (int i = 0; i < 5; i++) {
        expect(t.observe('banana apple orange', highlightedIndex: 0), isNull);
        expect(t.observe('', highlightedIndex: 0), isNull);
      }
    });
  });

  group('英音独立时间轴', () {
    test('存在 ukStartMs/ukEndMs 时直接用英音对齐边界（不再缩放）', () {
      const List<Sentence> sentences = <Sentence>[
        Sentence(
          seq: 1,
          en: 'A',
          startMs: 100,
          endMs: 900,
          ukStartMs: 150,
          ukEndMs: 950,
        ),
        Sentence(
          seq: 2,
          en: 'B',
          startMs: 1000,
          endMs: 2000,
          ukStartMs: 1100,
          ukEndMs: 2100,
        ),
      ];
      final PlaybackTimeline t = PlaybackTimeline.build(
        sentences: sentences,
        voice: Pronunciation.uk,
        durationMs: 5000,
        ukDurationMs: 4000,
      );
      expect(t.scaled, isFalse);
      expect(t.sentences[0].startMs, 150);
      expect(t.sentences[0].endMs, 950);
      expect(t.sentences[1].startMs, 1100);
      expect(t.audioDurationMs, 4000);
    });

    test('旧包无英音对齐时回退近似缩放（scaled=true）', () {
      const List<Sentence> sentences = <Sentence>[
        Sentence(seq: 1, en: 'A', startMs: 100, endMs: 900),
        Sentence(seq: 2, en: 'B', startMs: 1000, endMs: 2000),
      ];
      final PlaybackTimeline t = PlaybackTimeline.build(
        sentences: sentences,
        voice: Pronunciation.uk,
        durationMs: 5000,
        ukDurationMs: 4000,
      );
      expect(t.scaled, isTrue);
      expect(t.sentences[1].startMs, 800);
      expect(t.sentences[1].endMs, 1600);
    });
  });

  group('ShadowingPage 跟读闭环', () {
    late Directory dir;
    late AppDatabase db;
    late SharedPreferences sp;
    late ResourceStorage storage;
    late FakeRecorder recorder;
    late FakeOfflineAsr asr;
    late FakePlayer player;

    Future<Widget> buildPage({
      bool withModel = true,
      bool scoreEnabled = true,
      bool withRealtimeModel = false,
      ShadowingRecorder? recorderOverride,
      bool withUk = false,
    }) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      sp = await SharedPreferences.getInstance();
      dir = Directory.systemTemp.createTempSync('nce_shadowing_test_');
      db = AppDatabase(NativeDatabase.memory());
      storage = ResourceStorage(rootDir: dir);
      final File audio = File(
        storage.resolvePackFile('NCE1', 'audio/us/l001.mp3'),
      );
      audio.parent.createSync(recursive: true);
      audio.writeAsBytesSync(<int>[0, 1, 2, 3]);
      if (withUk) {
        final File uk = File(
          storage.resolvePackFile('NCE1', 'audio/uk/l001.mp3'),
        );
        uk.parent.createSync(recursive: true);
        uk.writeAsBytesSync(<int>[4, 5, 6, 7]);
      }
      if (withModel) {
        await _writeFakeModel(
          Directory(p.join(dir.path, 'models')),
          'model-offline',
        );
        await db
            .into(db.asrModels)
            .insert(
              AsrModelsCompanion.insert(
                id: 'model-offline',
                role: 'shadowing_score',
                version: '1.0.0',
                localPath: Value<String?>(
                  p.join(dir.path, 'models', 'model-offline'),
                ),
                sha256: const Value<String?>('x'),
                sizeBytes: const Value<int?>(4),
                status: 'downloaded',
                enabled: Value<bool>(scoreEnabled),
              ),
            );
      }
      if (withRealtimeModel) {
        await _writeFakeModel(
          Directory(p.join(dir.path, 'models')),
          'model-realtime',
        );
        await db
            .into(db.asrModels)
            .insert(
              AsrModelsCompanion.insert(
                id: 'model-realtime',
                role: 'realtime_align',
                version: '1.0.0',
                localPath: Value<String?>(
                  p.join(dir.path, 'models', 'model-realtime'),
                ),
                sha256: const Value<String?>('x'),
                sizeBytes: const Value<int?>(4),
                status: 'downloaded',
                enabled: const Value<bool>(true),
              ),
            );
      }
      final LessonDetail detail = buildDetail(
        sentences: const <Sentence>[
          Sentence(
            seq: 2,
            en: 'Excuse me!',
            cn: '打扰一下！',
            startMs: 2600,
            endMs: 5600,
            ukStartMs: 2400,
            ukEndMs: 5400,
          ),
        ],
        wordsUs: const <AlignmentWord>[
          AlignmentWord(
            sentenceSeq: 2,
            seq: 1,
            word: 'excuse',
            startMs: 2700,
            endMs: 3300,
          ),
          AlignmentWord(
            sentenceSeq: 2,
            seq: 2,
            word: 'me',
            startMs: 3300,
            endMs: 3900,
          ),
        ],
        wordsUk: const <AlignmentWord>[
          AlignmentWord(
            sentenceSeq: 2,
            seq: 1,
            word: 'excuse',
            startMs: 2500,
            endMs: 3000,
          ),
          AlignmentWord(
            sentenceSeq: 2,
            seq: 2,
            word: 'me',
            startMs: 3000,
            endMs: 3500,
          ),
        ],
      );
      recorder = FakeRecorder(makeWav(toneMs: 600));
      asr = FakeOfflineAsr('excuse me');
      player = FakePlayer();
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          appDatabaseProvider.overrideWithValue(db),
          resourceStorageProvider.overrideWith((Ref ref) async => storage),
          lessonRepositoryProvider.overrideWithValue(
            FakeLessonRepository(<int, LessonDetail>{1: detail}),
          ),
          offlineAsrEngineProvider.overrideWithValue(asr),
          streamingAsrEngineProvider.overrideWithValue(FakeStreamingEngine()),
          shadowingRecorderProvider.overrideWithValue(
            recorderOverride ?? recorder,
          ),
          shadowingPlayerProvider.overrideWithValue(player),
        ],
        child: const MaterialApp(
          home: ShadowingPage(bookId: 1, lessonId: 1, seq: 2),
        ),
      );
    }

    testWidgets('录音 → 评分 → 落 practice_attempts / shadowing_records → 回放', (
      WidgetTester tester,
    ) async {
      late Widget page;
      await tester.runAsync(() async {
        page = await buildPage();
      });
      await tester.pumpWidget(page);
      for (int i = 0; i < 12; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        });
        await tester.pump();
      }
      expect(find.text('打扰一下！'), findsOneWidget);
      expect(find.text('excuse'), findsOneWidget);
      expect(find.text('me'), findsOneWidget);
      expect(find.textContaining('尚未启用「跟读评分模型」'), findsNothing);

      // 播放原音（片段）
      await tester.tap(find.text('听原音'));
      await tester.pump();
      expect(player.plays, hasLength(1));
      expect(player.plays.first.startMs, 2600);
      expect(player.plays.first.endMs, 5600);
      // 停止原音（同时取消原音逐词高亮 Timer，避免测试悬挂）
      await tester.tap(find.text('停止原音'));
      await tester.pump();
      expect(player.stopCalls, greaterThanOrEqualTo(1));

      // 开始跟读 → 停止并评分
      await tester.tap(find.text('开始跟读'));
      for (int i = 0; i < 4; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pump();
      }
      expect(recorder.startCalls, 1);
      expect(find.text('停止并评分'), findsOneWidget);

      await tester.tap(find.text('停止并评分'));
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();
      }
      expect(recorder.stopCalls, 1);
      expect(asr.calls, 1);
      expect(asr.lastModelDir, p.join(dir.path, 'models', 'model-offline'));
      expect(find.textContaining('识别文本：excuse me'), findsOneWidget);
      expect(find.textContaining('/ 100'), findsOneWidget);

      // 落库：practice_attempts + shadowing_records
      final List<PracticeAttempt> attempts = await db
          .select(db.practiceAttempts)
          .get();
      expect(attempts, hasLength(1));
      expect(attempts.single.kind, 'shadowing');
      expect(attempts.single.refType, 'sentence');
      expect(attempts.single.refKey, '1:1:2');
      expect(attempts.single.score, isNotNull);
      final List<ShadowingRecord> records = await db
          .select(db.shadowingRecords)
          .get();
      expect(records, hasLength(1));
      expect(records.single.sentenceSeq, 2);
      expect(records.single.detailJson, contains('Excuse me!'));

      // 听我的录音
      await tester.tap(find.text('听我的录音'));
      await tester.pump();
      expect(
        player.plays.any(
          (({String path, int startMs, int? endMs}) e) =>
              e.path.endsWith('.wav'),
        ),
        isTrue,
      );
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    testWidgets('未启用评分模型：提示去模型中心，点击录音给出提示不启动', (WidgetTester tester) async {
      late Widget page;
      await tester.runAsync(() async {
        page = await buildPage(withModel: false);
      });
      await tester.pumpWidget(page);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await tester.pump();
      expect(find.textContaining('尚未启用「跟读评分模型」'), findsOneWidget);
      expect(find.text('去模型中心'), findsOneWidget);
      await tester.tap(find.text('开始跟读'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(recorder.startCalls, 0);
      expect(find.textContaining('请先在模型中心下载并启用跟读评分模型'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    testWidgets('评分模型停用后提示并禁止录音', (WidgetTester tester) async {
      late Widget page;
      await tester.runAsync(() async {
        page = await buildPage(scoreEnabled: false);
      });
      await tester.pumpWidget(page);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await tester.pump();
      expect(find.textContaining('尚未启用「跟读评分模型」'), findsOneWidget);
      await tester.tap(find.text('开始跟读'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(recorder.startCalls, 0);
      await tester.pump(const Duration(seconds: 5));
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    testWidgets('切换英音：使用英音独立时间轴与英音对齐词', (WidgetTester tester) async {
      late Widget page;
      await tester.runAsync(() async {
        page = await buildPage(withUk: true);
      });
      await tester.pumpWidget(page);
      for (int i = 0; i < 12; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pump();
      }
      await tester.tap(find.text('英音'));
      for (int i = 0; i < 12; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pump();
      }
      expect(find.textContaining('目标句长 3.0s'), findsOneWidget);
      await tester.tap(find.text('听原音'));
      await tester.pump();
      expect(player.plays.first.startMs, 2400);
      expect(player.plays.first.endMs, 5400);
      await tester.tap(find.text('停止原音'));
      await tester.pump();
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    testWidgets('实时纠偏流式录音：累积 PCM 封装 WAV 并评分', (WidgetTester tester) async {
      final StreamingFakeRecorder streaming = StreamingFakeRecorder();
      late Widget page;
      await tester.runAsync(() async {
        page = await buildPage(
          withRealtimeModel: true,
          recorderOverride: streaming,
        );
      });
      await tester.pumpWidget(page);
      for (int i = 0; i < 12; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();
      }
      await tester.tap(find.text('开始跟读'));
      for (int i = 0; i < 4; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 60));
        });
        await tester.pump();
      }
      expect(streaming.streamCalls, 1);
      expect(streaming.startCalls, 0);
      expect(find.text('停止并评分'), findsOneWidget);

      final Uint8List wav = makeWav(toneMs: 600);
      final Uint8List pcm = Uint8List.sublistView(wav, 44);
      await tester.runAsync(() async {
        streaming.emitPcm(pcm);
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
      await tester.pump();
      expect(find.textContaining('实时识别：excuse me'), findsOneWidget);

      await tester.tap(find.text('停止并评分'));
      for (int i = 0; i < 20; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        });
        await tester.pump();
      }
      expect(streaming.stopCalls, 1);
      expect(asr.calls, 1);
      expect(find.textContaining('识别文本：excuse me'), findsOneWidget);
      await tester.tap(find.text('听我的录音'));
      await tester.pump();
      final String path = player.plays.last.path;
      expect(path.endsWith('.wav'), isTrue);
      final Uint8List bytes = File(path).readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      await tester.runAsync(() async {
        await streaming.dispose();
      });
      await db.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
  });
}
