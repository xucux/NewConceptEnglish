import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:english_learn/app/app.dart';
import 'package:english_learn/app/router.dart';
import 'package:english_learn/core/db/database.dart' as dbs;
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/core/tts/word_tts.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/practice/application/practice_audio_player.dart';
import 'package:english_learn/features/practice/application/practice_providers.dart';
import 'package:english_learn/features/practice/application/practice_service.dart';
import 'package:english_learn/features/practice/data/practice_repository.dart';
import 'package:english_learn/features/practice/domain/practice_question.dart';
import 'package:english_learn/features/practice/domain/practice_session.dart';
import 'package:english_learn/features/practice/domain/sm2.dart';
import 'package:english_learn/features/practice/presentation/widgets/question_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/practice_fixtures.dart';
import 'support/test_fakes.dart';

class FakePracticeAudioPlayer implements PracticeAudioPlayer {
  final List<PracticeAudio> played = <PracticeAudio>[];
  int stopCalls = 0;
  int disposeCalls = 0;

  @override
  Future<void> playSegment(PracticeAudio audio) async {
    played.add(audio);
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

class PracticeHarness {
  PracticeHarness({
    required this.tester,
    required this.container,
    required this.router,
    required this.fixture,
    required this.dir,
    required this.storage,
    required this.audioPlayer,
    required this.engines,
    required this.wordTts,
  });

  final WidgetTester tester;
  final ProviderContainer container;
  final GoRouter router;
  final PracticeFixture fixture;
  final Directory dir;
  final ResourceStorage storage;
  final FakePracticeAudioPlayer audioPlayer;
  final List<FakeAudioEngine> engines;
  final FakeWordTts wordTts;
  bool _disposed = false;

  PracticeService get service => container.read(practiceServiceProvider);
  PracticeRepository get repo => container.read(practiceRepositoryProvider);

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    router.dispose();
    await tester.pump(const Duration(milliseconds: 10));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    await fixture.db.close();
  }
}

Future<PracticeHarness> pumpPracticeApp(
  WidgetTester tester, {
  String initialLocation = '/practice',
}) async {
  final PracticeFixture fixture = await createPracticeFixture();
  final Directory dir = Directory.systemTemp.createTempSync('nce_practice_test_');
  final ResourceStorage storage = ResourceStorage(rootDir: dir);
  for (final String rel in <String>[
    'NCE1/audio/us/l001.mp3',
    'NCE1/audio/us/l002.mp3',
    'NCE2/audio/us/l001.mp3',
  ]) {
    final File f = File('${dir.path}/packs/$rel');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(<int>[0, 1, 2, 3]);
  }
  final FakePracticeAudioPlayer audioPlayer = FakePracticeAudioPlayer();
  final List<FakeAudioEngine> engines = <FakeAudioEngine>[];
  final FakeWordTts wordTts = FakeWordTts();
  final GoRouter router = createAppRouter(initialLocation: initialLocation);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(fixture.db),
      resourceStorageProvider.overrideWith((Ref ref) async => storage),
      practiceAudioPlayerProvider.overrideWithValue(audioPlayer),
      audioEngineFactoryProvider.overrideWithValue(() {
        final FakeAudioEngine engine = FakeAudioEngine();
        engines.add(engine);
        return engine;
      }),
      wordTtsProvider.overrideWithValue(wordTts),
      playbackPrefsStoreProvider.overrideWithValue(MemoryPlaybackPrefsStore()),
      studyProgressStoreProvider.overrideWithValue(MemoryStudyProgressStore()),
      appRouterProvider.overrideWithValue(router),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NceApp()),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
  final PracticeHarness harness = PracticeHarness(
    tester: tester,
    container: container,
    router: router,
    fixture: fixture,
    dir: dir,
    storage: storage,
    audioPlayer: audioPlayer,
    engines: engines,
    wordTts: wordTts,
  );
  addTearDown(harness.dispose);
  return harness;
}

PracticeAnswerRecord _recordFor(PracticeQuestion q, {required bool correct}) {
  switch (q.type) {
    case QuestionType.meaningChoice:
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: q.options[idx],
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 100,
      );
    case QuestionType.spelling:
    case QuestionType.cloze:
    case QuestionType.dictation:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: correct ? q.answer : 'wrong',
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 100,
      );
    case QuestionType.listeningChoice:
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: q.options[idx],
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 100,
      );
    case QuestionType.sentenceOrder:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: correct
            ? q.answerTokens.join(' ')
            : q.answerTokens.reversed.join(' '),
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 100,
      );
    case QuestionType.translationMatch:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: 'done',
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 100,
      );
  }
}

Future<PracticeSessionState> _submitViaService(
  PracticeHarness h,
  PracticeSessionState session, {
  required bool correct,
}) async {
  final PracticeQuestion q = session.currentQuestion!;
  final PracticeAnswerRecord a = _recordFor(q, correct: correct);
  return h.service.submitAnswer(
    session: session,
    userAnswer: a.userAnswer,
    isCorrect: a.isCorrect,
    score: a.score,
    durationMs: a.durationMs,
  );
}

/// 在当前会话页面上作答当前题（不点「下一题」）。
Future<void> answerCurrentInUi(
  WidgetTester tester,
  PracticeHarness h,
  int sessionId, {
  required bool correct,
}) async {
  final PracticeSessionState session = (await h.service.loadSession(
    sessionId,
  ))!;
  final PracticeQuestion q = session.currentQuestion!;
  switch (q.type) {
    case QuestionType.meaningChoice:
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      await tester.tap(find.text(q.options[idx]));
      await tester.pumpAndSettle();
    case QuestionType.listeningChoice:
      await tester.tap(find.text('播放音频'));
      await tester.pump();
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      await tester.ensureVisible(find.text(q.options[idx]));
      await tester.tap(find.text(q.options[idx]));
      await tester.pumpAndSettle();
    case QuestionType.spelling:
    case QuestionType.cloze:
    case QuestionType.dictation:
      await tester.enterText(
        find.byType(TextField),
        correct ? q.answer : 'wrong answer',
      );
      await tester.pump();
      await tester.ensureVisible(find.text('提交'));
      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();
    case QuestionType.sentenceOrder:
      final List<String> order = correct
          ? q.answerTokens
          : q.answerTokens.reversed.toList();
      for (final String token in order) {
        final Finder finder = find.widgetWithText(OutlinedButton, token);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump();
      }
      await tester.ensureVisible(find.text('提交'));
      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();
    case QuestionType.translationMatch:
      for (final TranslationPair pair in q.pairs) {
        await tester.ensureVisible(find.text(pair.en));
        await tester.tap(find.text(pair.en));
        await tester.pump();
        await tester.ensureVisible(find.text(pair.cn));
        await tester.tap(find.text(pair.cn));
        await tester.pumpAndSettle();
      }
  }
}

Future<void> tapNextOrResult(WidgetTester tester) async {
  final Finder next = find.widgetWithText(FilledButton, '下一题');
  final Finder finish = find.widgetWithText(FilledButton, '查看结果');
  final Finder target = next.evaluate().isNotEmpty ? next : finish;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Widget _wrapQuestion(
  PracticeQuestion q,
  QuestionAnswerCallback onAnswer,
  VoidCallback onPlay,
) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: QuestionView(
          key: ValueKey<String>(q.id),
          question: q,
          onAnswer: onAnswer,
          onPlayAudio: onPlay,
        ),
      ),
    ),
  );
}

void main() {
  group('七类题型交互视图', () {
    testWidgets('词义选择：点击选项即判分（正确/错误）', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'meaning:1',
        type: QuestionType.meaningChoice,
        bookId: 1,
        lessonId: 1,
        refType: 'word',
        refKey: '1',
        prompt: 'handbag',
        subPrompt: '/ˈhændbæg/ · n.',
        options: <String>['手提包', '雨伞', '外套', '票'],
        correctIndex: 0,
        answer: '手提包',
      );
      final List<(String, bool, double)> answers = <(String, bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score));
        }, () {}),
      );
      expect(find.text('选择正确的词义'), findsOneWidget);
      expect(find.text('handbag'), findsOneWidget);
      expect(find.text('/ˈhændbæg/ · n.'), findsOneWidget);
      await tester.tap(find.text('雨伞'));
      await tester.tap(find.text('手提包'));
      expect(answers, <(String, bool, double)>[
        ('雨伞', false, 0),
        ('手提包', true, 1),
      ]);
    });

    testWidgets('单词拼写：首字母提示可开关，输入判分并回传 usedHint', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'spelling:1',
        type: QuestionType.spelling,
        bookId: 1,
        lessonId: 1,
        refType: 'word',
        refKey: '1',
        prompt: '手提包',
        answer: 'handbag',
        acceptedAnswers: <String>['handbag'],
      );
      final List<(String, bool, double, bool)> answers = <(String, bool, double, bool)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score, usedHint));
        }, () {}),
      );
      expect(find.text('根据释义拼写单词'), findsOneWidget);
      await tester.tap(find.text('首字母提示'));
      await tester.pump();
      expect(find.text('提示：h______（7 个字母）'), findsOneWidget);
      await tester.tap(find.text('隐藏首字母提示'));
      await tester.pump();
      expect(find.text('提示：h______（7 个字母）'), findsNothing);
      await tester.tap(find.text('首字母提示'));
      await tester.pump();
      expect(find.text('提示：h______（7 个字母）'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Handbag');
      await tester.tap(find.text('提交'));
      expect(answers.single.$1, 'Handbag');
      expect(answers.single.$2, isTrue);
      expect(answers.single.$3, 1);
      expect(answers.single.$4, isTrue);
    });

    testWidgets('句子填空：保留语境、显示中文提示、输入词形判分', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'cloze:6',
        type: QuestionType.cloze,
        bookId: 1,
        lessonId: 1,
        refType: 'word',
        refKey: '6',
        prompt: 'I _____ to the theatre last week.',
        subPrompt: '去',
        answer: 'went',
        acceptedAnswers: <String>['went'],
      );
      final List<(String, bool, double)> answers = <(String, bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score));
        }, () {}),
      );
      expect(find.text('填入句中缺失的单词'), findsOneWidget);
      expect(find.text('I _____ to the theatre last week.'), findsOneWidget);
      expect(find.text('提示：去'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'go');
      await tester.tap(find.text('提交'));
      await tester.enterText(find.byType(TextField), 'Went');
      await tester.tap(find.text('提交'));
      expect(answers, <(String, bool, double)>[
        ('go', false, 0),
        ('Went', true, 1),
      ]);
    });

    testWidgets('听音选句：播放音频回调 + 选择句子判分', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'listening:2',
        type: QuestionType.listeningChoice,
        bookId: 1,
        lessonId: 1,
        refType: 'sentence',
        refKey: '2',
        prompt: '听音频，选出你听到的句子',
        options: <String>['Excuse me!', 'Thank you very much.'],
        correctIndex: 0,
      );
      int played = 0;
      final List<(String, bool, double)> answers = <(String, bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score));
        }, () => played++),
      );
      await tester.tap(find.text('播放音频'));
      expect(played, 1);
      await tester.tap(find.text('Thank you very much.'));
      await tester.tap(find.text('Excuse me!'));
      expect(answers, <(String, bool, double)>[
        ('Thank you very much.', false, 0),
        ('Excuse me!', true, 1),
      ]);
    });

    testWidgets('句子排序：点选词块组成句子（可撤回），全部放入后提交判分', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'order:5',
        type: QuestionType.sentenceOrder,
        bookId: 1,
        lessonId: 1,
        refType: 'sentence',
        refKey: '5',
        prompt: '把下列单词排成正确的句子',
        subPrompt: '非常感谢。',
        answerTokens: <String>['Thank', 'you', 'very', 'much.'],
        tokenPool: <String>['very', 'Thank', 'much.', 'you'],
      );
      final List<(String, bool, double)> answers = <(String, bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score));
        }, () {}),
      );
      expect(find.text('参考译文：非常感谢。'), findsOneWidget);
      // 提交按钮在未放满前不可用
      expect(
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, '提交')).onPressed,
        isNull,
      );
      // 先放错一个再撤回
      await tester.tap(find.widgetWithText(OutlinedButton, 'very'));
      await tester.pump();
      await tester.tap(find.byType(ActionChip));
      await tester.pump();
      expect(find.byType(ActionChip), findsNothing);
      for (final String token in q.answerTokens) {
        await tester.tap(find.widgetWithText(OutlinedButton, token));
        await tester.pump();
      }
      expect(find.text('提交'), findsOneWidget);
      await tester.tap(find.text('提交'));
      expect(answers.single.$1, 'Thank you very much.');
      expect(answers.single.$2, isTrue);
      expect(answers.single.$3, 1);
    });

    testWidgets('句子听写：播放音频、按词命中率给分与正确判定', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'dictation:5',
        type: QuestionType.dictation,
        bookId: 1,
        lessonId: 1,
        refType: 'sentence',
        refKey: '5',
        prompt: '听音频，写出你听到的句子',
        answer: 'Thank you very much.',
      );
      int played = 0;
      final List<(String, bool, double)> answers = <(String, bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((text, ok, score));
        }, () => played++),
      );
      await tester.tap(find.text('播放音频'));
      expect(played, 1);
      await tester.enterText(find.byType(TextField), 'Thank you');
      await tester.tap(find.text('提交'));
      expect(answers.last.$2, isFalse);
      expect(answers.last.$3, closeTo(0.5, 1e-9));
      await tester.enterText(find.byType(TextField), 'thank you very much');
      await tester.tap(find.text('提交'));
      expect(answers.last.$2, isTrue);
      expect(answers.last.$3, 1);
    });

    testWidgets('中英互译配对：错配提示并扣分，全部配对后回传结果', (WidgetTester tester) async {
      const PracticeQuestion q = PracticeQuestion(
        id: 'match:1',
        type: QuestionType.translationMatch,
        bookId: 1,
        lessonId: 1,
        refType: 'sentence',
        refKey: 'lesson-1',
        prompt: '把英文句子与中文译文配对',
        pairs: <TranslationPair>[
          TranslationPair(en: 'Hello.', cn: '你好。'),
          TranslationPair(en: 'Bye.', cn: '再见。'),
          TranslationPair(en: 'Thanks.', cn: '谢谢。'),
          TranslationPair(en: 'Sorry.', cn: '对不起。'),
        ],
      );
      final List<(bool, double)> answers = <(bool, double)>[];
      await tester.pumpWidget(
        _wrapQuestion(q, (String text, bool ok, double score, {bool usedHint = false}) {
          answers.add((ok, score));
        }, () {}),
      );
      expect(find.textContaining('剩余 4 对'), findsOneWidget);
      // 错配一次
      await tester.tap(find.text('Hello.'));
      await tester.tap(find.text('再见。'));
      await tester.pump();
      expect(find.text('配对错误，请重新选择'), findsOneWidget);
      expect(answers, isEmpty);
      // 正确配对全部 4 对
      for (final TranslationPair pair in q.pairs) {
        await tester.tap(find.text(pair.en));
        await tester.pump();
        await tester.tap(find.text(pair.cn));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(answers, hasLength(1));
      expect(answers.single.$1, isFalse);
      expect(answers.single.$2, closeTo(0.75, 1e-9));
    });
  });

  group('练习中心与页面流程', () {
    testWidgets('练习中心：每日目标、任务卡、按册选课并开始混合练习', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      expect(find.text('练习中心'), findsOneWidget);
      expect(find.text('每日目标'), findsOneWidget);
      expect(find.text('0/10词'), findsOneWidget);
      expect(find.text('0/20词'), findsOneWidget);
      expect(find.text('0/2课'), findsOneWidget);
      expect(find.text('今日复习'), findsOneWidget);
      expect(find.text('错题本'), findsOneWidget);

      // 切到第2册 → 课次列表更新
      await tester.ensureVisible(find.text('第2册'));
      await tester.tap(find.text('第2册'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('A Private Conversation'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('A Private Conversation'));
      await tester.pumpAndSettle();
      final PracticeSessionState? active = await h.service.loadActiveSession();
      expect(active, isNotNull);
      expect(active!.bookId, 2);
      expect(active.lessonId, 1);
      expect(find.text('第 1 / ${active.total} 题'), findsOneWidget);
      final sessions = await h.fixture.db
          .select(h.fixture.db.practiceSessions)
          .get();
      expect(sessions, hasLength(1));
      expect(sessions.single.type, 'lesson');
      expect(sessions.single.total, active.total);
    });

    testWidgets('调整每日目标：保存后进度条文案更新并持久化', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      await tester.tap(find.text('调整目标'));
      await tester.pumpAndSettle();
      expect(find.text('调整每日目标'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('goal-新学词')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15 词').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
      expect((await h.service.loadGoals()).newWords, 15);
      expect(find.text('0/15词'), findsOneWidget);
    });

    testWidgets('完整混合练习 10 题全对 → 结果页 → 返回练习中心（数据落库）', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      final int id = await h.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        originRoute: '/practice',
      );
      h.router.push('/practice/session/$id');
      await tester.pumpAndSettle();
      expect(find.text('第 1 / 10 题'), findsOneWidget);

      for (int i = 0; i < 10; i++) {
        await answerCurrentInUi(tester, h, id, correct: true);
        expect(find.text('回答正确'), findsOneWidget);
        await tapNextOrResult(tester);
      }

      // 结果页
      expect(find.text('练习结果'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('答对 10 / 10 题'), findsOneWidget);
      expect(find.text('全部答对，太棒了！'), findsOneWidget);
      expect(find.text('再练一组'), findsOneWidget);
      expect(h.audioPlayer.played, hasLength(2));
      expect(
        h.audioPlayer.played.every((a) => a.usAudio == 'audio/us/l001.mp3'),
        isTrue,
      );

      final attempts = await h.fixture.db
          .select(h.fixture.db.practiceAttempts)
          .get();
      expect(attempts, hasLength(10));
      expect(attempts.every((a) => a.isCorrect == true), isTrue);
      final sessions = await h.fixture.db
          .select(h.fixture.db.practiceSessions)
          .get();
      expect(sessions.single.finishedAt, isNotNull);
      expect(sessions.single.correct, 10);
      expect(sessions.single.score, 1);
      final reviews = await h.fixture.db.select(h.fixture.db.wordReview).get();
      expect(reviews, isNotEmpty); // 词义/填空涉及的单词进入 SM-2 跟踪
      expect(await h.repo.loadWrongQuestions(), isEmpty);

      await tester.tap(find.text('返回练习中心'));
      await tester.pumpAndSettle();
      expect(find.text('练习中心'), findsOneWidget);
      expect(find.text('7/10词'), findsOneWidget); // 词义 4 + 填空 3 个不同单词
      expect(find.text('完成课'), findsOneWidget);
    });

    testWidgets('答错 → 错题本收录 → 错题重练答对自动消除', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      final int id = await h.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        onlyType: QuestionType.meaningChoice,
        count: 1,
        originRoute: '/practice',
      );
      h.router.push('/practice/session/$id');
      await tester.pumpAndSettle();
      expect(find.text('第 1 / 1 题'), findsOneWidget);

      await answerCurrentInUi(tester, h, id, correct: false);
      expect(find.text('回答错误'), findsOneWidget);
      expect(find.text('正确答案'), findsOneWidget);
      await tapNextOrResult(tester);

      expect(find.text('练习结果'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('答对 0 / 1 题'), findsOneWidget);
      expect(find.text('错题回顾（1）'), findsOneWidget);
      expect(await h.repo.loadWrongQuestions(), hasLength(1));

      await tester.tap(find.text('返回练习中心'));
      await tester.pumpAndSettle();
      expect(find.text('练习中心'), findsOneWidget);
      // 进入错题本
      await tester.scrollUntilVisible(
        find.text('错题本'),
        -120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('错题本'));
      await tester.pumpAndSettle();
      expect(find.text('错题重练（1）'), findsOneWidget);
      expect(find.text('标记已掌握'), findsOneWidget);

      await tester.tap(find.text('错题重练（1）'));
      await tester.pumpAndSettle();
      expect(find.text('第 1 / 1 题'), findsOneWidget);
      await answerCurrentInUi(tester, h, id + 1, correct: true);
      expect(find.text('回答正确'), findsOneWidget);
      await tapNextOrResult(tester);
      expect(find.text('100%'), findsOneWidget);
      expect(await h.repo.loadWrongQuestions(), isEmpty);

      await tester.tap(find.text('返回错题本'));
      await tester.pumpAndSettle();
      expect(find.text('暂无错题'), findsOneWidget);
    });

    testWidgets('中途退出后练习中心显示「继续上次练习」，恢复后从下一题继续', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      final int id = await h.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        originRoute: '/practice',
      );
      PracticeSessionState session = (await h.service.loadSession(id))!;
      session = await _submitViaService(h, session, correct: true);
      expect(session.answeredCount, 1);

      // 刷新练习中心：显示继续上次练习
      h.container.invalidate(practiceDashboardProvider);
      await tester.pumpAndSettle();
      expect(find.text('继续上次练习'), findsOneWidget);
      expect(find.textContaining('已答 1/10 题'), findsOneWidget);

      await tester.tap(find.text('继续上次练习'));
      await tester.pumpAndSettle();
      // 恢复后停在已答题的反馈页，点「下一题」进入第 2 题
      expect(find.text('回答正确'), findsOneWidget);
      await tapNextOrResult(tester);
      expect(find.text('第 2 / 10 题'), findsOneWidget);
    });

    testWidgets('今日复习：到期词列表 → 开始复习 → 全对后队列清空', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester);
      final DateTime now = DateTime.now();
      for (final String lemma in <String>['handbag', 'excuse']) {
        await h.repo.saveWordReview(
          h.fixture.word(lemma),
          Sm2State(
            ease: 2.5,
            intervalDays: 1,
            reps: 1,
            lapses: 0,
            dueAt: now.subtract(const Duration(hours: 1)),
            lastGrade: 4,
          ),
          4,
        );
      }
      h.router.go('/practice/review');
      await tester.pumpAndSettle();
      expect(find.text('今日复习'), findsOneWidget);
      expect(find.text('共 2 个到期词（按到期时间排序）'), findsOneWidget);
      expect(find.text('handbag'), findsOneWidget);
      expect(find.text('excuse'), findsOneWidget);
      await tester.tap(find.text('开始复习'));
      await tester.pumpAndSettle();
      final PracticeSessionState? active = await h.service.loadActiveSession();
      expect(active, isNotNull);
      expect(active!.type, PracticeSessionType.review);
      expect(active.total, 2);
      expect(find.text('第 1 / 2 题'), findsOneWidget);
      for (int i = 0; i < 2; i++) {
        await answerCurrentInUi(tester, h, active.id, correct: true);
        expect(find.text('回答正确'), findsOneWidget);
        await tapNextOrResult(tester);
      }
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('再复习一组'), findsOneWidget);
      expect(find.text('返回复习队列'), findsOneWidget);
      final reviews = await h.fixture.db.select(h.fixture.db.wordReview).get();
      expect(reviews.every((r) => r.reps == 2 && r.dueAt!.isAfter(DateTime.now())), isTrue);

      await tester.tap(find.text('返回复习队列'));
      await tester.pumpAndSettle();
      expect(find.text('今日复习已完成'), findsOneWidget);
    });

    testWidgets('学习统计页：概览/7 天趋势/分册进度/最近练习；我的页入口可达', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(tester, initialLocation: '/me');
      final DateTime now = DateTime.now();
      await h.repo.recordAttempt(
        PracticeAttemptRecord(
          kind: 'meaningChoice',
          refType: 'word',
          refKey: '${h.fixture.word('handbag')}',
          isCorrect: true,
          score: 1,
          userAnswer: 'x',
          createdAt: now,
          durationMs: 100,
        ),
      );
      await h.repo.recordAttempt(
        PracticeAttemptRecord(
          kind: 'spelling',
          refType: 'word',
          refKey: '${h.fixture.word('excuse')}',
          isCorrect: false,
          score: 0,
          userAnswer: 'x',
          createdAt: now,
          durationMs: 100,
        ),
      );
      await h.fixture.db
          .into(h.fixture.db.studyProgress)
          .insertOnConflictUpdate(
            // ignore: invalid_use_of_protected_member
            _progressInsert(h, 1, 1, true, now),
          );
      await tester.tap(find.text('学习统计'));
      await tester.pumpAndSettle();
      expect(find.text('学习统计'), findsOneWidget);
      expect(find.text('累计答题'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.text('总正确率'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('最近 7 天'), findsOneWidget);
      expect(find.text('近 7 天共答题 2 题'), findsOneWidget);
      expect(find.text('分册学习进度'), findsOneWidget);
      expect(find.text('新概念英语第1册'), findsOneWidget);
      expect(find.text('1/2 课'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('最近练习'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('最近练习'), findsOneWidget);
    });

    testWidgets('课文页练习 Tab：开始混合练习 / 专项练习并跳转答题页', (WidgetTester tester) async {
      final PracticeHarness h = await pumpPracticeApp(
        tester,
        initialLocation: '/lesson/1/1',
      );
      expect(find.text('Lesson 1&2（美）'), findsOneWidget);
      await tester.tap(find.text('练习'));
      await tester.pumpAndSettle();
      expect(find.text('第1&2课 · 本课练习'), findsOneWidget);
      expect(find.text('开始混合练习（10 题）'), findsOneWidget);
      for (final QuestionType t in QuestionType.values) {
        expect(find.text(t.label), findsOneWidget);
      }
      await tester.ensureVisible(find.text('单词拼写'));
      await tester.tap(find.text('单词拼写'));
      await tester.pumpAndSettle();
      final PracticeSessionState? active = await h.service.loadActiveSession();
      expect(active, isNotNull);
      expect(active!.type, PracticeSessionType.drill);
      expect(active.drillType, QuestionType.spelling);
      expect(active.originRoute, '/lesson/1/1');
      expect(active.questions, hasLength(5));
      expect(find.text('第 1 / 5 题'), findsOneWidget);
    });
  });
}

dbs.StudyProgressCompanion _progressInsert(
  PracticeHarness h,
  int bookId,
  int lessonId,
  bool completed,
  DateTime? at,
) {
  return dbs.StudyProgressCompanion.insert(
    bookId: bookId,
    lessonId: lessonId,
    completed: Value<bool>(completed),
    lastStudiedAt: Value<DateTime?>(at),
  );
}
