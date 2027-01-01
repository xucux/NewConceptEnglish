import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/words/application/wordbook_providers.dart';
import 'package:english_learn/features/words/data/wordbook_repository.dart';
import 'package:english_learn/features/words/domain/wordbook_entry.dart';
import 'package:english_learn/features/words/presentation/wordbook_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fakes.dart';

WordbookEntry _entry(
  String lemma, {
  String? display,
  String meaning = '释义',
  DateTime? addedAt,
  String? exampleEn,
  String? exampleCn,
}) => WordbookEntry(
  lemma: lemma,
  display: display ?? lemma,
  meaningCn: meaning,
  addedAt: addedAt ?? DateTime(2026, 1, 1),
  phoneticUk: '/uk/',
  phoneticUs: '/us/',
  pos: 'n.',
  exampleEn: exampleEn,
  exampleCn: exampleCn,
  bookId: 1,
  lessonId: 2,
  wordId: 3,
);

void main() {
  group('WordbookEntry', () {
    test('音标按口音回退，JSON 往返保留字段', () {
      final WordbookEntry e = _entry(
        'excuse',
        meaning: '原谅；打扰',
        exampleEn: 'Excuse me!',
        exampleCn: '打扰一下！',
      );
      expect(e.phoneticFor(uk: true), '/uk/');
      expect(e.phoneticFor(uk: false), '/us/');

      final WordbookEntry fallback = WordbookEntry(
        lemma: 'only',
        display: 'only',
        meaningCn: '只有',
        addedAt: DateTime(2026, 2, 3),
        phoneticUs: '/ˈoʊnli/',
      );
      expect(fallback.phoneticFor(uk: true), '/ˈoʊnli/');

      final WordbookEntry back = WordbookEntry.fromJson(e.toJson());
      expect(back.lemma, 'excuse');
      expect(back.display, 'excuse');
      expect(back.meaningCn, '原谅；打扰');
      expect(back.phoneticUk, '/uk/');
      expect(back.phoneticUs, '/us/');
      expect(back.pos, 'n.');
      expect(back.exampleEn, 'Excuse me!');
      expect(back.exampleCn, '打扰一下！');
      expect(back.bookId, 1);
      expect(back.lessonId, 2);
      expect(back.wordId, 3);
      expect(back.addedAt, e.addedAt);
    });
  });

  group('WordbookRepository（SQLite）', () {
    late AppDatabase db;
    late WordbookRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = WordbookRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('新增、查询、去重、切换、移除与清空', () async {
      expect(await repo.list(), isEmpty);
      expect(await repo.contains('excuse'), isFalse);

      final WordbookEntry a = _entry(
        'excuse',
        addedAt: DateTime(2026, 1, 1),
      );
      final WordbookEntry b = _entry('thank', addedAt: DateTime(2026, 1, 2));
      await repo.add(a);
      await repo.add(b);
      expect(await repo.contains('excuse'), isTrue);
      expect(await repo.list(), hasLength(2));
      // 按 addedAt 倒序
      expect((await repo.list()).first.lemma, 'thank');

      // 同 lemma 覆盖更新（主键冲突更新）
      await repo.add(
        _entry('excuse', display: 'EXCUSE', meaning: '新释义'),
      );
      final List<WordbookEntry> list = await repo.list();
      expect(list, hasLength(2));
      expect(
        list.firstWhere((WordbookEntry e) => e.lemma == 'excuse').meaningCn,
        '新释义',
      );

      // toggle：存在则移除返回 false；不存在则新增返回 true
      expect(await repo.toggle(b), isFalse);
      expect(await repo.contains('thank'), isFalse);
      expect(await repo.toggle(b), isTrue);
      expect(await repo.contains('thank'), isTrue);

      await repo.remove('excuse');
      expect(await repo.contains('excuse'), isFalse);

      await repo.clear();
      expect(await repo.list(), isEmpty);
    });

    test('watchAll 随数据变更发出新列表', () async {
      final List<List<String>> emissions = <List<String>>[];
      final sub = repo.watchAll().listen(
        (List<WordbookEntry> rows) =>
            emissions.add(rows.map((WordbookEntry e) => e.lemma).toList()),
      );
      await repo.add(_entry('alpha'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.add(_entry('beta'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(emissions.last, containsAll(<String>['alpha', 'beta']));
    });
  });

  group('WordbookPage', () {
    testWidgets('空态与搜索过滤展示', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final List<WordbookEntry> entries = <WordbookEntry>[
        _entry('excuse', meaning: '原谅；打扰', exampleEn: 'Excuse me!'),
        _entry('thank', meaning: '感谢'),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sp),
            playbackPrefsStoreProvider.overrideWithValue(
              MemoryPlaybackPrefsStore(),
            ),
            wordbookListProvider.overrideWith(
              (Ref ref) => Stream<List<WordbookEntry>>.value(entries),
            ),
          ],
          child: const MaterialApp(home: WordbookPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('单词本（2）'), findsOneWidget);
      expect(find.text('excuse'), findsOneWidget);
      expect(find.text('thank'), findsOneWidget);
      expect(find.text('原谅；打扰'), findsOneWidget);
      expect(find.text('例：Excuse me!'), findsOneWidget);
      expect(find.byTooltip('朗读单词'), findsNWidgets(2));
      expect(find.byTooltip('移出单词本'), findsNWidgets(2));

      // 搜索单词
      await tester.enterText(find.byType(TextField), 'tha');
      await tester.pump();
      expect(find.text('thank'), findsOneWidget);
      expect(find.text('excuse'), findsNothing);

      // 搜索中文释义
      await tester.enterText(find.byType(TextField), '原谅');
      await tester.pump();
      expect(find.text('excuse'), findsOneWidget);
      expect(find.text('thank'), findsNothing);

      // 无匹配
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.textContaining('没有找到匹配'), findsOneWidget);
    });

    testWidgets('空单词本展示引导', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sp),
            playbackPrefsStoreProvider.overrideWithValue(
              MemoryPlaybackPrefsStore(),
            ),
            wordbookListProvider.overrideWith(
              (Ref ref) => Stream<List<WordbookEntry>>.value(
                const <WordbookEntry>[],
              ),
            ),
          ],
          child: const MaterialApp(home: WordbookPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('单词本'), findsOneWidget);
      expect(find.text('单词本还是空的'), findsOneWidget);
      expect(find.textContaining('点击单词或书签按钮'), findsOneWidget);
    });
  });

}
