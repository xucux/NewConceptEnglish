import 'dart:io';

import 'package:english_learn/app/app.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/books/application/books_providers.dart';
import 'package:english_learn/features/books/data/books_repository.dart';
import 'package:english_learn/features/books/domain/book.dart';
import 'package:english_learn/features/books/domain/lesson.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:english_learn/features/practice/application/practice_providers.dart';
import 'package:english_learn/features/practice/domain/practice_stats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_fakes.dart';

/// 测试用假仓库：封面 URL 置空，避免 widget 测试里访问网络。
class _FakeBooksRepository implements BooksRepository {
  static const List<Book> _books = <Book>[
    Book(bookId: 1, name: '新概念英语第1册', subtitle: '英语初阶', totalLessons: 72),
    Book(bookId: 2, name: '新概念英语第2册', subtitle: '实践与进步', totalLessons: 96),
    Book(bookId: 3, name: '新概念英语第3册', subtitle: '培养技能', totalLessons: 60),
    Book(bookId: 4, name: '新概念英语第4册', subtitle: '流利英语', totalLessons: 48),
  ];

  @override
  Future<List<Book>> getBooks() async => _books;

  @override
  Future<Book?> getBook(int bookId) async {
    for (final Book book in _books) {
      if (book.bookId == bookId) return book;
    }
    return null;
  }

  @override
  Future<List<Lesson>> getLessons(int bookId) async {
    if (bookId != 1) return const <Lesson>[];
    return const <Lesson>[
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
    ];
  }
}

LessonDetail _detailOne() => LessonDetail(
  lesson: const Lesson(
    id: 1,
    bookId: 1,
    title: 'Excuse Me!',
    indexText: '1&2',
    sentenceCount: 3,
    usAudio: 'audio/us/l001.mp3',
    ukAudio: 'audio/uk/l001.mp3',
    durationMs: 10000,
    ukDurationMs: 8000,
  ),
  sentences: const <Sentence>[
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
  ],
  words: const <LessonWord>[],
  bookVoices: const <String>['us', 'uk'],
);

void main() {
  late Directory tempDir;
  late ResourceStorage storage;
  final List<FakeAudioEngine> engines = <FakeAudioEngine>[];

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('nce_flow_test_');
    storage = prepareStorage(
      dir: tempDir,
      details: <LessonDetail>[_detailOne()],
    );
  });

  tearDownAll(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Widget buildApp() {
    engines.clear();
    return ProviderScope(
      overrides: [
        booksRepositoryProvider.overrideWithValue(_FakeBooksRepository()),
        lessonRepositoryProvider.overrideWithValue(
          FakeLessonRepository(<int, LessonDetail>{1: _detailOne()}),
        ),
        resourceStorageProvider.overrideWith((Ref ref) async => storage),
        playbackPrefsStoreProvider.overrideWithValue(
          MemoryPlaybackPrefsStore(),
        ),
        studyProgressStoreProvider.overrideWithValue(
          MemoryStudyProgressStore(),
        ),
        audioEngineFactoryProvider.overrideWithValue(() {
          final FakeAudioEngine engine = FakeAudioEngine();
          engines.add(engine);
          return engine;
        }),
        practiceDashboardProvider.overrideWith(
          (Ref ref) async => PracticeDashboard(
            progress: DailyProgress(day: DateTime(2026, 12, 29)),
            goals: const DailyGoals(),
            dueCount: 0,
            wrongCount: 0,
            books: const <Never>[],
          ),
        ),
      ],
      child: const NceApp(),
    );
  }

  testWidgets('课程列表展示 4 册，可进入册详情与课文页', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('新概念英语课程'), findsOneWidget);
    expect(find.text('共 4 册 · 276 课 · 点击进入课程详情'), findsOneWidget);
    for (final String name in <String>[
      '新概念英语第1册',
      '新概念英语第2册',
      '新概念英语第3册',
      '新概念英语第4册',
    ]) {
      expect(find.text(name), findsOneWidget);
    }

    // 进入册详情
    await tester.tap(find.text('新概念英语第1册'));
    await tester.pumpAndSettle();
    expect(find.text('课次'), findsOneWidget);
    expect(find.text('共 72 课 · 美音 / 英音'), findsOneWidget);
    expect(find.text('Excuse Me!'), findsOneWidget);
    expect(find.text('第1&2课'), findsOneWidget);

    // 进入课文页（M2：句子列表 + 播放条）
    await tester.tap(find.text('Excuse Me!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Lesson 1&2（美）'), findsOneWidget);
    expect(find.text('Excuse me!'), findsOneWidget);
    expect(find.text('打扰一下！'), findsOneWidget);
    expect(find.byTooltip('播放'), findsOneWidget);
    expect(engines, hasLength(1));

    // 返回册详情
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('课次'), findsOneWidget);
  });

  testWidgets('底部 3 个 Tab：课程 / 练习 / 我的 可切换', (WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('练习'));
    await tester.pumpAndSettle();
    expect(find.text('练习中心'), findsOneWidget);
    expect(find.text('每日目标'), findsOneWidget);

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.text('单词本'), findsOneWidget);
    expect(find.text('学习统计'), findsOneWidget);
    expect(find.text('数据备份与恢复'), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('常用功能'), findsOneWidget);
    expect(find.text('外观字体'), findsOneWidget);
    expect(find.text('播放设置'), findsWidgets);
    expect(find.text('模型中心'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('检查更新'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('检查更新'), findsOneWidget);

    // 返回「我的」后再切回课程 Tab
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('课程'));
    await tester.pumpAndSettle();
    expect(find.text('新概念英语课程'), findsOneWidget);
  });
}
