import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../domain/wordbook_entry.dart';

/// 单词本数据仓库（SQLite wordbook 表）。
class WordbookRepository {
  WordbookRepository(this._db);

  final AppDatabase _db;

  Stream<List<WordbookEntry>> watchAll() {
    try {
      final query = _db.select(_db.wordbook)
        ..orderBy(<OrderClauseGenerator<$WordbookTable>>[
          ($WordbookTable t) => OrderingTerm.desc(t.addedAt),
          ($WordbookTable t) => OrderingTerm.asc(t.lemma),
        ]);
      return query.watch().map(_mapRows).handleError((Object _) {});
    } catch (_) {
      return Stream<List<WordbookEntry>>.value(const <WordbookEntry>[]);
    }
  }

  Future<List<WordbookEntry>> list() async {
    try {
      final query = _db.select(_db.wordbook)
        ..orderBy(<OrderClauseGenerator<$WordbookTable>>[
          ($WordbookTable t) => OrderingTerm.desc(t.addedAt),
          ($WordbookTable t) => OrderingTerm.asc(t.lemma),
        ]);
      return _mapRows(await query.get());
    } catch (_) {
      return const <WordbookEntry>[];
    }
  }

  Future<bool> contains(String lemma) async {
    try {
      final row = await (_db.select(
        _db.wordbook,
      )..where((Wordbook t) => t.lemma.equals(lemma))).getSingleOrNull();
      return row != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> add(WordbookEntry entry) async {
    await _db
        .into(_db.wordbook)
        .insertOnConflictUpdate(
          WordbookCompanion.insert(
            lemma: entry.lemma,
            display: entry.display,
            meaningCn: entry.meaningCn,
            addedAt: entry.addedAt,
            phoneticUk: Value<String?>(entry.phoneticUk),
            phoneticUs: Value<String?>(entry.phoneticUs),
            pos: Value<String?>(entry.pos),
            exampleEn: Value<String?>(entry.exampleEn),
            exampleCn: Value<String?>(entry.exampleCn),
            bookId: Value<int?>(entry.bookId),
            lessonId: Value<int?>(entry.lessonId),
            wordId: Value<int?>(entry.wordId),
          ),
        );
  }

  Future<void> remove(String lemma) async {
    await (_db.delete(
      _db.wordbook,
    )..where((Wordbook t) => t.lemma.equals(lemma))).go();
  }

  /// 切换收录状态，返回切换后是否在单词本中。
  Future<bool> toggle(WordbookEntry entry) async {
    if (await contains(entry.lemma)) {
      await remove(entry.lemma);
      return false;
    }
    await add(entry);
    return true;
  }

  Future<void> clear() async {
    await _db.delete(_db.wordbook).go();
  }

  List<WordbookEntry> _mapRows(List<WordbookData> rows) => rows
      .map(
        (WordbookData r) => WordbookEntry(
          lemma: r.lemma,
          display: r.display,
          meaningCn: r.meaningCn,
          addedAt: r.addedAt,
          phoneticUk: r.phoneticUk,
          phoneticUs: r.phoneticUs,
          pos: r.pos,
          exampleEn: r.exampleEn,
          exampleCn: r.exampleCn,
          bookId: r.bookId,
          lessonId: r.lessonId,
          wordId: r.wordId,
        ),
      )
      .toList();
}
