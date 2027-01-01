import 'dart:convert';

import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/backup/data/backup_service.dart';
import 'package:english_learn/features/backup/presentation/backup_page.dart';
import 'package:english_learn/features/words/data/wordbook_repository.dart';
import 'package:english_learn/features/words/domain/wordbook_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BackupService', () {
    late AppDatabase db;
    late SharedPreferences prefs;
    late BackupService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      prefs = await SharedPreferences.getInstance();
      db = AppDatabase(NativeDatabase.memory());
      service = BackupService(db: db, prefs: prefs);
    });

    tearDown(() async {
      await db.close();
    });

    test('导出包含用户表与偏好，导入可恢复单词本与设置且保留无关偏好', () async {
      final WordbookRepository repo = WordbookRepository(db);
      await repo.add(
        WordbookEntry(
          lemma: 'excuse',
          display: 'excuse',
          meaningCn: '原谅；打扰',
          addedAt: DateTime(2026, 1, 2, 3, 4, 5),
          phoneticUs: '/ikˈskjuːs/',
          exampleEn: 'Excuse me!',
          bookId: 1,
          lessonId: 1,
          wordId: 1,
        ),
      );
      await prefs.setString('appearance.themeStyle', 'scroll');
      await prefs.setString('profile.nickname', '小明');
      await prefs.setString('unrelated.key', 'keep-me');

      final String json = await service.exportJson();
      final Map<String, dynamic> decoded =
          jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['app'], 'english_learn');
      expect(decoded['formatVersion'], 1);
      expect(decoded['exportedAt'], isA<String>());
      final Map<String, dynamic> tables =
          decoded['tables'] as Map<String, dynamic>;
      expect(tables.keys, containsAll(kBackupTables));
      final List<dynamic> wordRows = tables['wordbook'] as List<dynamic>;
      expect(wordRows, hasLength(1));
      expect((wordRows.first as Map<String, dynamic>)['lemma'], 'excuse');
      final Map<String, dynamic> prefMap =
          decoded['prefs'] as Map<String, dynamic>;
      expect(prefMap['appearance.themeStyle'], 'scroll');
      expect(prefMap['profile.nickname'], '小明');
      expect(prefMap.containsKey('unrelated.key'), isFalse);

      // 破坏当前数据
      await repo.clear();
      await prefs.setString('appearance.themeStyle', 'mint');
      await prefs.setString('profile.nickname', '其他人');

      final BackupImportResult result = await service.importJson(json);
      expect(result.tables, kBackupTables.length);
      expect(result.rows, 1);
      expect(result.prefs, 2);
      final List<WordbookEntry> restored = await repo.list();
      expect(restored, hasLength(1));
      expect(restored.first.lemma, 'excuse');
      expect(restored.first.meaningCn, '原谅；打扰');
      expect(restored.first.phoneticUs, '/ikˈskjuːs/');
      expect(prefs.getString('appearance.themeStyle'), 'scroll');
      expect(prefs.getString('profile.nickname'), '小明');
      expect(prefs.getString('unrelated.key'), 'keep-me');
    });

    test('拒绝无效 JSON、非本应用备份与非法列名', () async {
      await expectLater(
        () => service.importJson('not-json'),
        throwsA(isA<BackupException>()),
      );
      await expectLater(
        () => service.importJson('{"app":"other","tables":{}}'),
        throwsA(isA<BackupException>()),
      );
      await expectLater(
        () => service.importJson(
          '{"app":"english_learn","tables":{"wordbook":[{"bad-col":1}]}}',
        ),
        throwsA(isA<BackupException>()),
      );
    });
  });

  testWidgets('备份页面展示导出/导入/复制入口', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(home: BackupPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('数据备份与恢复'), findsOneWidget);
    expect(find.text('本地备份内容'), findsOneWidget);
    expect(find.text('导出备份到文件'), findsOneWidget);
    expect(find.text('从备份文件导入'), findsOneWidget);
    expect(find.text('复制备份 JSON 到剪贴板'), findsOneWidget);
  });
}

