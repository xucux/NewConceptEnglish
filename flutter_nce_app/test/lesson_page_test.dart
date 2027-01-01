import 'dart:io';

import 'package:drift/native.dart';
import 'package:english_learn/app/app.dart';
import 'package:english_learn/core/db/database.dart' show AppDatabase;
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/app/router.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/core/tts/word_tts.dart';
import 'package:english_learn/features/books/application/books_providers.dart';
import 'package:english_learn/features/books/data/books_repository.dart';
import 'package:english_learn/features/books/domain/book.dart';
import 'package:english_learn/features/books/domain/lesson.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/playback_preferences.dart';
import 'package:english_learn/features/lesson/domain/player_state.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:english_learn/features/lesson/domain/word.dart';
import 'package:english_learn/features/lesson/presentation/widgets/sentence_list.dart';
import 'package:english_learn/features/words/data/wordbook_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/test_fakes.dart';

class _FakeBooksRepository implements BooksRepository {
  _FakeBooksRepository({required this.lessons});

  final List<Lesson> lessons;

  static const Book _book = Book(
    bookId: 1,
    name: '新概念英语第1册',
    subtitle: '英语初阶',
    totalLessons: 2,
    voices: <String>['us', 'uk'],
  );

  @override
  Future<List<Book>> getBooks() async => const <Book>[_book];

  @override
  Future<Book?> getBook(int bookId) async => bookId == 1 ? _book : null;

  @override
  Future<List<Lesson>> getLessons(int bookId) async =>
      bookId == 1 ? lessons : const <Lesson>[];
}

LessonDetail _lesson2({
  List<Sentence>? sentences,
  List<String>? bookVoices,
  String? ukAudio = 'audio/uk/l002.mp3',
}) {
  return LessonDetail(
    lesson: Lesson(
      id: 2,
      bookId: 1,
      title: 'Sorry, Sir.',
      indexText: '3&4',
      sentenceCount: (sentences ?? const <Sentence>[]).isEmpty
          ? 2
          : sentences!.length,
      usAudio: 'audio/us/l002.mp3',
      ukAudio: ukAudio,
      durationMs: 5000,
      ukDurationMs: 4000,
    ),
    sentences:
        sentences ??
        const <Sentence>[
          Sentence(
            seq: 1,
            en: 'Sorry, sir.',
            cn: '对不起，先生。',
            startMs: 500,
            endMs: 2500,
          ),
          Sentence(
            seq: 2,
            en: 'Is this your umbrella?',
            cn: '这是你的雨伞吗？',
            startMs: 2500,
            endMs: 4800,
          ),
        ],
    words: const <LessonWord>[],
    bookVoices: bookVoices ?? const <String>['us', 'uk'],
  );
}

class PageHarness {
  PageHarness({
    required this.tester,
    required this.container,
    required this.router,
    required this.engines,
    required this.dir,
    required this.prefsStore,
    required this.progressStore,
    required this.storage,
    required this.wordTts,
  });

  final WidgetTester tester;
  final ProviderContainer container;
  final GoRouter router;
  final List<FakeAudioEngine> engines;
  final Directory dir;
  final MemoryPlaybackPrefsStore prefsStore;
  final MemoryStudyProgressStore progressStore;
  final ResourceStorage storage;
  final FakeWordTts wordTts;

  FakeAudioEngine get engine => engines.first;

  PlaybackPreferences get prefs => container.read(playbackPrefsProvider);

  LessonPlayerState stateFor(int lessonId) =>
      container.read(lessonPlayerProvider((bookId: 1, lessonId: lessonId)));

  bool _disposed = false;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    router.dispose();
    await tester.pump(const Duration(milliseconds: 10));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}

Future<PageHarness> pumpLessonPage(
  WidgetTester tester, {
  List<LessonDetail>? details,
  PlaybackPreferences prefs = const PlaybackPreferences(),
  List<Lesson>? lessons,
  String initialLocation = '/lesson/1/1',
  bool createUsFiles = true,
  bool createUkFiles = true,
  FakeWordTts? wordTts,
  AppDatabase? appDatabase,
}) async {
  final Directory dir = Directory.systemTemp.createTempSync('nce_page_test_');
  final List<LessonDetail> list =
      details ?? <LessonDetail>[buildDetail(), _lesson2()];
  final Map<int, LessonDetail> map = <int, LessonDetail>{
    for (final LessonDetail d in list) d.lesson.id: d,
  };
  final ResourceStorage storage = prepareStorage(
    dir: dir,
    details: list,
    createUsFiles: createUsFiles,
    createUkFiles: createUkFiles,
  );
  final List<FakeAudioEngine> engines = <FakeAudioEngine>[];
  final MemoryPlaybackPrefsStore prefsStore = MemoryPlaybackPrefsStore(prefs);
  final MemoryStudyProgressStore progressStore = MemoryStudyProgressStore();
  final FakeWordTts fakeWordTts = wordTts ?? FakeWordTts();
  final GoRouter router = createAppRouter(initialLocation: initialLocation);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      wordTtsProvider.overrideWithValue(fakeWordTts),
      booksRepositoryProvider.overrideWithValue(
        _FakeBooksRepository(
          lessons:
              lessons ??
              const <Lesson>[
                Lesson(
                  id: 1,
                  bookId: 1,
                  title: 'Excuse Me!',
                  indexText: '1&2',
                  sentenceCount: 3,
                ),
                Lesson(
                  id: 2,
                  bookId: 1,
                  title: 'Sorry, Sir.',
                  indexText: '3&4',
                  sentenceCount: 2,
                ),
              ],
        ),
      ),
      lessonRepositoryProvider.overrideWithValue(FakeLessonRepository(map)),
      resourceStorageProvider.overrideWith((Ref ref) async => storage),
      playbackPrefsStoreProvider.overrideWithValue(prefsStore),
      studyProgressStoreProvider.overrideWithValue(progressStore),
      audioEngineFactoryProvider.overrideWithValue(() {
        final FakeAudioEngine engine = FakeAudioEngine();
        engines.add(engine);
        return engine;
      }),
      appRouterProvider.overrideWithValue(router),
      if (appDatabase != null)
        appDatabaseProvider.overrideWithValue(appDatabase),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NceApp()),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();

  final PageHarness harness = PageHarness(
    tester: tester,
    container: container,
    router: router,
    engines: engines,
    dir: dir,
    prefsStore: prefsStore,
    progressStore: progressStore,
    storage: storage,
    wordTts: fakeWordTts,
  );
  addTearDown(harness.dispose);
  return harness;
}

List<LessonWord> _wordsFixture() => const <LessonWord>[
  LessonWord(
    word: Word(
      id: 1,
      lemma: 'excuse',
      display: 'excuse',
      phoneticUk: '/ikˈskjuːz/',
      phoneticUs: '/ikˈskjuːs/',
      pos: 'v.',
      meaningCn: '原谅，申辩',
      cefr: 'A2',
      tags: <String>['核心词', '动词', '中考', 'recurring'],
    ),
    meaningCn: '原谅；打扰',
    exampleEn: 'Excuse me!',
    exampleCn: '打扰一下！',
    exampleRefSentenceSeq: 2,
  ),
  LessonWord(
    word: Word(
      id: 2,
      lemma: 'thank',
      display: 'thank',
      phoneticUk: '/θæŋk/',
      phoneticUs: '/θæŋk/',
      pos: 'v.',
      meaningCn: '感谢',
      cefr: 'A1',
      tags: <String>['核心词', '动词'],
    ),
    meaningCn: '感谢',
    exampleEn: 'Thank you very much.',
    exampleCn: '非常感谢您。',
    exampleRefSentenceSeq: 3,
  ),
];

void main() {
  testWidgets('课文页初始渲染：标题/句子/中文/播放条/首句高亮/默认字号', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    expect(find.text('Lesson 1&2（美）'), findsOneWidget);
    expect(find.text('Excuse Me!'), findsOneWidget); // 标题栏副标题
    expect(find.text('Lesson 1'), findsOneWidget);
    expect(find.text('Excuse me!'), findsOneWidget);
    expect(find.text('Thank you very much.'), findsOneWidget);
    expect(find.text('打扰一下！'), findsOneWidget);

    final List<SentenceTile> tiles = tester
        .widgetList<SentenceTile>(find.byType(SentenceTile))
        .toList();
    expect(tiles, hasLength(3));
    expect(tiles[0].isActive, isTrue);
    expect(tiles[1].isActive, isFalse);

    expect(h.engines, hasLength(1));
    expect(h.engine.loadedPaths, hasLength(1));
    expect(h.engine.loadedPaths.last, endsWith('l001.mp3'));
    expect(h.engine.lastInitialPosition, const Duration(milliseconds: 600));
    expect(h.stateFor(1).status, PlayerStatus.ready);

    // 默认字号 16px
    final Text en = tester.widget<Text>(find.text('Excuse me!'));
    expect(en.style?.fontSize, 16);

    // 播放条按钮
    expect(find.byTooltip('播放'), findsOneWidget);
    expect(find.byTooltip('上一句'), findsOneWidget);
    expect(find.byTooltip('下一句'), findsOneWidget);
    expect(find.byTooltip('上一课'), findsOneWidget);
    expect(find.byTooltip('下一课'), findsOneWidget);
    expect(find.byTooltip('阅读模式：连读'), findsOneWidget);
    expect(find.text('1.0x'), findsOneWidget);
  });

  testWidgets('三 Tab 切换：句子 / 单词空态 / 本课练习入口', (WidgetTester tester) async {
    await pumpLessonPage(tester);

    await tester.tap(find.text('单词'));
    await tester.pumpAndSettle();
    expect(find.text('暂无单词数据'), findsOneWidget);
    expect(find.text('当前资源包未包含本课词表，请重新导入最新资源包（含词表）'), findsOneWidget);
    expect(find.text('Excuse me!'), findsNothing);

    await tester.tap(find.text('练习'));
    await tester.pumpAndSettle();
    expect(find.text('第1&2课 · 本课练习'), findsOneWidget);
    expect(find.text('开始混合练习（10 题）'), findsOneWidget);
    expect(find.text('专项练习'), findsOneWidget);
    for (final String label in <String>[
      '词义选择',
      '单词拼写',
      '句子填空',
      '听音选句',
      '句子排序',
      '句子听写',
      '中英互译匹配',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('句子'));
    await tester.pumpAndSettle();
    expect(find.text('Excuse me!'), findsOneWidget);
  });

  testWidgets('文本显示模式：EN+CN → CN → EN → EN+CN 循环', (WidgetTester tester) async {
    await pumpLessonPage(tester);

    expect(find.text('EN+CN'), findsOneWidget);
    expect(find.text('打扰一下！'), findsOneWidget);

    await tester.tap(find.byTooltip('切换文本显示'));
    await tester.pump();
    expect(find.text('CN'), findsOneWidget);
    expect(find.text('Excuse me!'), findsNothing);
    expect(find.text('打扰一下！'), findsOneWidget);

    await tester.tap(find.byTooltip('切换文本显示'));
    await tester.pump();
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('Excuse me!'), findsOneWidget);
    expect(find.text('打扰一下！'), findsNothing);

    await tester.tap(find.byTooltip('切换文本显示'));
    await tester.pump();
    expect(find.text('EN+CN'), findsOneWidget);
    expect(find.text('Excuse me!'), findsOneWidget);
    expect(find.text('打扰一下！'), findsOneWidget);
  });

  testWidgets('点击句子播放并高亮；播放/暂停；上一句/下一句与首尾提示', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.text('Excuse me!'));
    await tester.pump();
    expect(h.engine.seeks, <Duration>[const Duration(milliseconds: 2600)]);
    expect(h.engine.playCalls, 1);
    expect(h.stateFor(1).status, PlayerStatus.playing);
    expect(
      tester
          .widgetList<SentenceTile>(find.byType(SentenceTile))
          .elementAt(1)
          .isActive,
      isTrue,
    );
    expect(find.byTooltip('暂停'), findsOneWidget);

    await tester.tap(find.byTooltip('暂停'));
    await tester.pumpAndSettle();
    expect(h.engine.pauseCalls, 1);
    expect(h.stateFor(1).status, PlayerStatus.paused);
    expect(find.byTooltip('播放'), findsOneWidget);

    await tester.tap(find.byTooltip('下一句'));
    await tester.pump();
    expect(h.stateFor(1).currentIndex, 2);
    expect(h.engine.seeks.last, const Duration(milliseconds: 5600));

    await tester.tap(find.byTooltip('下一句'));
    await tester.pump();
    expect(find.text('已经是最后一句'), findsOneWidget);

    await tester.tap(find.byTooltip('上一句'));
    await tester.pump();
    expect(h.stateFor(1).currentIndex, 1);

    await tester.tap(find.byTooltip('上一句'));
    await tester.pump();
    expect(h.stateFor(1).currentIndex, 0);

    await tester.tap(find.byTooltip('上一句'));
    await tester.pump();
    expect(find.text('已经是第一句'), findsOneWidget);
    expect(h.stateFor(1).currentIndex, 0);
  });

  testWidgets('字号弹层：滑杆调整实时生效并持久化', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.byTooltip('字体大小'));
    await tester.pumpAndSettle();
    expect(find.text('字体大小'), findsOneWidget);
    expect(find.text('Preview Text 预览文本'), findsOneWidget);

    await tester.drag(find.byType(Slider), const Offset(200, 0));
    await tester.pumpAndSettle();

    final double changed = h.prefs.fontSize;
    expect(changed, greaterThan(16));
    expect(h.prefsStore.load().fontSize, changed);
    expect(
      tester.widget<Text>(find.text('Preview Text 预览文本')).style?.fontSize,
      changed,
    );

    // 关闭弹层
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Preview Text 预览文本'), findsNothing);
    expect(tester.widget<Text>(find.text('Excuse me!')).style?.fontSize, changed);
  });

  testWidgets('设置面板：英音切换（重新加载音源）、点读/整篇循环/不跟随/预卷持久化', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('发音选择'), findsOneWidget);

    await tester.tap(find.text('英式发音'));
    await tester.pumpAndSettle();
    expect(h.prefs.pronunciation, Pronunciation.uk);
    expect(h.stateFor(1).effectivePronunciation, Pronunciation.uk);
    expect(h.engine.loadedPaths, hasLength(2));
    expect(h.engine.loadedPaths.last, endsWith('l001.mp3'));
    expect(h.engine.loadedPaths.last, contains('uk'));
    expect(find.text('Lesson 1&2（英）'), findsOneWidget);

    await tester.tap(find.text('点读'));
    await tester.pump();
    expect(h.prefs.readingMode, ReadingMode.point);

    await tester.tap(find.text('整篇循环'));
    await tester.pump();
    expect(h.prefs.afterPlaybackMode, AfterPlaybackMode.articleLoop);

    await tester.tap(find.text('不跟随'));
    await tester.pump();
    expect(h.prefs.autoFollowMode, AutoFollowMode.noFollow);

    await tester.ensureVisible(find.text('100ms 预卷'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('100ms 预卷'));
    await tester.pump();
    expect(h.prefs.preRollMs, 100);

    await tester.pumpAndSettle();
    expect(h.prefsStore.load().pronunciation, Pronunciation.uk);
    expect(h.prefsStore.load().readingMode, ReadingMode.point);
    expect(h.prefsStore.load().afterPlaybackMode, AfterPlaybackMode.articleLoop);
    expect(h.prefsStore.load().autoFollowMode, AutoFollowMode.noFollow);
    expect(h.prefsStore.load().preRollMs, 100);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('发音选择'), findsNothing);
  });

  testWidgets('搜索弹层：英文/中文子串搜索、无结果提示、选中后跳播并定位', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.byTooltip('搜索句子'));
    await tester.pumpAndSettle();
    expect(find.text('输入关键词开始搜索'), findsOneWidget);

    Finder inResults(String text) => find.descendant(
      of: find.byType(ListView),
      matching: find.text(text),
    );

    await tester.enterText(find.byType(TextField), 'THANK');
    await tester.pump();
    expect(inResults('Thank you very much.'), findsOneWidget);

    await tester.tap(inResults('Thank you very much.'));
    await tester.pumpAndSettle();
    expect(find.text('输入关键词开始搜索'), findsNothing);
    expect(h.engine.seeks.last, const Duration(milliseconds: 5600));
    expect(h.stateFor(1).currentIndex, 2);
    expect(
      tester
          .widgetList<SentenceTile>(find.byType(SentenceTile))
          .elementAt(2)
          .isActive,
      isTrue,
    );

    // 中文搜索
    await tester.tap(find.byTooltip('搜索句子'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '打扰');
    await tester.pump();
    expect(inResults('Excuse me!'), findsOneWidget);
    await tester.tap(inResults('打扰一下！'));
    await tester.pumpAndSettle();
    expect(h.stateFor(1).currentIndex, 1);
    expect(h.engine.seeks.last, const Duration(milliseconds: 2600));

    // 无结果
    await tester.tap(find.byTooltip('搜索句子'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('未找到匹配的句子'), findsOneWidget);
  });

  testWidgets('倍速弹层：选择 1.5x 后作用于引擎并更新播放条', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.text('1.0x'));
    await tester.pumpAndSettle();
    expect(find.text('选择播放倍速'), findsOneWidget);

    await tester.tap(find.text('1.5x'));
    await tester.pumpAndSettle();
    expect(h.prefs.speed, 1.5);
    expect(h.engine.speedCalls, <double>[1.5]);
    expect(find.text('1.5x'), findsOneWidget);
    expect(h.prefsStore.load().speed, 1.5);
  });

  testWidgets('听读模式：英文遮盖 + 单句「显示」，中文隐藏', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('听读'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(h.prefs.readingMode, ReadingMode.listen);

    expect(find.text('显示'), findsNWidgets(3));
    expect(find.text('Thank you very much.'), findsNothing);
    expect(find.text('打扰一下！'), findsNothing);

    // 点「显示」显示该句英文（不触发播放）
    await tester.tap(find.text('显示').first);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 1'), findsOneWidget);
    expect(find.text('显示'), findsNWidgets(2));
    expect(h.engine.playCalls, 0);

    // 点击被遮盖的句子仍可播放
    await tester.tap(find.byType(SentenceTile).at(1));
    await tester.pump();
    expect(h.engine.seeks.last, const Duration(milliseconds: 2600));
    expect(h.engine.playCalls, 1);
  });

  testWidgets('上一课/下一课导航；首课提示「已经是第一课」', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester);

    await tester.tap(find.byTooltip('上一课'));
    await tester.pump();
    expect(find.text('已经是第一课'), findsOneWidget);

    await tester.tap(find.byTooltip('下一课'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson 3&4（美）'), findsOneWidget);
    expect(find.text('Sorry, sir.'), findsOneWidget);
    expect(h.engines, hasLength(2));
    expect(h.engines[1].loadedPaths.last, endsWith('l002.mp3'));
    expect(h.stateFor(2).status, PlayerStatus.ready);

    await tester.tap(find.byTooltip('上一课'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson 1&2（美）'), findsOneWidget);
    expect(h.engines, hasLength(3));
    expect(h.stateFor(1).status, PlayerStatus.ready);
  });

  testWidgets('自动续集：末句播完自动切下一课并自动播放', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(
      tester,
      prefs: const PlaybackPreferences(
        afterPlaybackMode: AfterPlaybackMode.autoContinue,
      ),
    );

    await tester.tap(find.text('Thank you very much.'));
    await tester.pump();
    expect(h.stateFor(1).currentIndex, 2);
    expect(h.engine.seeks.last, const Duration(milliseconds: 5600));

    // 末句播到结尾 → autoContinueTick → 页面切到下一课并 autoplay
    h.engine.emitPosition(8600);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Lesson 3&4（美）'), findsOneWidget);
    expect(find.text('Sorry, sir.'), findsOneWidget);
    expect(h.engines, hasLength(2));
    expect(h.stateFor(2).status, PlayerStatus.playing);
    expect(h.engines[1].playCalls, 1);
  });

  testWidgets('自动跟随：当前句变化时滚动到该句；不跟随时不滚动', (WidgetTester tester) async {
    final List<Sentence> many = List<Sentence>.generate(40, (int i) {
      final int start = 600 + i * 2000;
      return Sentence(
        seq: i + 1,
        en: 'Sentence number ${i + 1}',
        cn: '第 ${i + 1} 句',
        startMs: start,
        endMs: start + 1800,
      );
    });
    final LessonDetail longDetail = buildDetail(
      sentences: many,
      durationMs: 40 * 2000 + 1000,
    );

    // 1) 跟随（默认）
    final PageHarness h1 = await pumpLessonPage(
      tester,
      details: <LessonDetail>[longDetail],
    );
    await h1.container
        .read(lessonPlayerProvider((bookId: 1, lessonId: 1)).notifier)
        .playSentence(25);
    await tester.pumpAndSettle();
    final SingleChildScrollView scroll1 = tester
        .widgetList<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .first;
    expect(scroll1.controller!.offset, greaterThan(0));

    // 2) 不跟随
    await h1.dispose();
    final PageHarness h2 = await pumpLessonPage(
      tester,
      details: <LessonDetail>[longDetail],
      prefs: const PlaybackPreferences(autoFollowMode: AutoFollowMode.noFollow),
    );
    await h2.container
        .read(lessonPlayerProvider((bookId: 1, lessonId: 1)).notifier)
        .playSentence(25);
    await tester.pumpAndSettle();
    final SingleChildScrollView scroll2 = tester
        .widgetList<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .first;
    expect(scroll2.controller!.offset, 0);
  });

  testWidgets('音频文件缺失：显示句子并出现错误条与重试', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(tester, createUsFiles: false);

    expect(h.stateFor(1).status, PlayerStatus.error);
    expect(find.textContaining('音频文件缺失'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
    expect(find.text('Excuse me!'), findsOneWidget);
  });

  testWidgets('课文不存在：加载错误页与返回按钮', (WidgetTester tester) async {
    await pumpLessonPage(
      tester,
      details: <LessonDetail>[buildDetail()],
      initialLocation: '/lesson/1/9',
    );

    expect(find.text('未找到课文数据'), findsOneWidget);
    expect(find.textContaining('未找到第 9 课'), findsOneWidget);
    expect(find.text('返回上一页'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('单词 Tab：词卡展示、口音切换音标、TTS 朗读（失败不回退课文音频）', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(
      tester,
      details: <LessonDetail>[
        buildDetail(words: _wordsFixture()),
        _lesson2(),
      ],
    );
    await tester.tap(find.text('单词'));
    await tester.pumpAndSettle();

    expect(find.text('excuse'), findsOneWidget);
    expect(find.text('thank'), findsOneWidget);
    expect(find.text('/ikˈskjuːs/'), findsOneWidget); // 默认美音音标
    expect(find.text('CEFR A2'), findsOneWidget);
    expect(find.text('CEFR A1'), findsOneWidget);
    expect(find.text('原谅；打扰'), findsOneWidget);
    expect(find.text('例：Excuse me!'), findsOneWidget);
    expect(find.text('打扰一下！'), findsOneWidget);
    expect(find.text('核心词'), findsNWidgets(2));
    expect(find.text('跨课复现'), findsOneWidget);
    expect(find.byTooltip('朗读单词'), findsNWidgets(2));

    // 播放课文时点喇叭：先暂停课文音频，再用系统 TTS 朗读单词 + 释义
    final controller = h.container.read(
      lessonPlayerProvider((bookId: 1, lessonId: 1)).notifier,
    );
    await controller.play();
    await tester.pump();
    await tester.tap(find.byTooltip('朗读单词').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(h.stateFor(1).status, PlayerStatus.paused);
    expect(h.engine.pauseCalls, 1);
    expect(h.wordTts.calls, hasLength(1));
    expect(h.wordTts.calls.last.word, 'excuse');
    expect(h.wordTts.calls.last.meaningCn, '原谅；打扰');
    expect(h.wordTts.calls.last.pronunciation, Pronunciation.us);
    expect(h.engine.playCalls, 1); // 只有上面一次 play，无回退播放

    // 切到英音：音标跟随切换为 UK 音标，朗读口音传 uk
    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('英式发音'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('/ikˈskjuːz/'), findsOneWidget);
    expect(find.text('/ikˈskjuːs/'), findsNothing);
    await tester.tap(find.byTooltip('朗读单词').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(h.wordTts.calls.last.pronunciation, Pronunciation.uk);

    // TTS 不可用：仅提示，不再回退播放课文句子音频
    h.wordTts.succeed = false;
    await tester.ensureVisible(find.byTooltip('朗读单词').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('朗读单词').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(h.engine.playCalls, 1);
    expect(h.engine.seeks, isEmpty);
    expect(
      find.textContaining('未找到可用的语音朗读引擎'),
      findsOneWidget,
    );
    expect(find.text('去下载'), findsOneWidget);
  });

  testWidgets('单词 Tab：点击单词与书签按钮收录/移出单词本', (WidgetTester tester) async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final WordbookRepository repo = WordbookRepository(db);
    await pumpLessonPage(
      tester,
      details: <LessonDetail>[buildDetail(words: _wordsFixture())],
      appDatabase: db,
    );
    await tester.tap(find.text('单词'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('收录到单词本'), findsNWidgets(2));

    // 点击单词标题收录
    await tester.tap(find.text('excuse'));
    await tester.pump();
    bool excuseAdded = false;
    await tester.runAsync(() async {
      for (int i = 0; i < 20; i++) {
        if (await repo.contains('excuse')) {
          excuseAdded = true;
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(excuseAdded, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('已收录到单词本：excuse'), findsOneWidget);
    expect(find.byTooltip('移出单词本'), findsOneWidget);

    // 点击书签按钮收录另一个单词
    await tester.tap(find.byTooltip('收录到单词本'));
    await tester.pump();
    bool thankAdded = false;
    await tester.runAsync(() async {
      for (int i = 0; i < 20; i++) {
        if (await repo.contains('thank')) {
          thankAdded = true;
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(thankAdded, isTrue);
    await tester.pumpAndSettle();
    expect(find.byTooltip('移出单词本'), findsNWidgets(2));

    // 再点一次移出
    await tester.tap(find.byTooltip('移出单词本').last);
    await tester.pump();
    bool thankRemoved = false;
    await tester.runAsync(() async {
      for (int i = 0; i < 20; i++) {
        if (!await repo.contains('thank')) {
          thankRemoved = true;
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(thankRemoved, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('已移出单词本'), findsOneWidget);
  });

  testWidgets('从「我的」进入播放设置页，与课文页共用偏好存储', (WidgetTester tester) async {
    final PageHarness h = await pumpLessonPage(
      tester,
      initialLocation: '/me',
      details: <LessonDetail>[buildDetail(), _lesson2()],
    );

    expect(find.text('单词本'), findsOneWidget);
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('播放设置').first);
    await tester.pumpAndSettle();
    expect(find.text('播放设置'), findsOneWidget);
    expect(find.text('发音选择'), findsOneWidget);

    await tester.tap(find.text('英式发音'));
    await tester.pumpAndSettle();
    expect(h.prefs.pronunciation, Pronunciation.uk);
    expect(h.prefsStore.load().pronunciation, Pronunciation.uk);
  });
}
