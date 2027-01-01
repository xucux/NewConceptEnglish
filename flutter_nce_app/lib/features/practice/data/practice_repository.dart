import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/database.dart' as db;
import '../../books/domain/book.dart';
import '../../lesson/data/lesson_repository.dart';
import '../../lesson/domain/lesson_detail.dart';
import '../../lesson/domain/word.dart';
import '../domain/practice_question.dart';
import '../domain/practice_source.dart';
import '../domain/practice_stats.dart';
import '../domain/sm2.dart';

@immutable
class PracticeAttemptRecord {
  const PracticeAttemptRecord({
    required this.kind,
    required this.refType,
    required this.refKey,
    required this.isCorrect,
    required this.score,
    required this.userAnswer,
    required this.createdAt,
    required this.durationMs,
  });

  final String kind;
  final String refType;
  final String refKey;
  final bool isCorrect;
  final double score;
  final String userAnswer;
  final DateTime createdAt;
  final int durationMs;
}

/// 练习数据仓库抽象（测试可替换为假实现；默认 [DriftPracticeRepository]）。
abstract interface class PracticeRepository {
  Future<PracticeLessonSource?> loadLessonSource(int bookId, int lessonId);

  Future<List<PracticeWordData>> loadAllWords();

  Future<List<DueReviewWord>> loadDueWords(DateTime now, {int limit = 50});

  Future<Sm2State?> loadWordReview(int wordId);

  Future<void> saveWordReview(int wordId, Sm2State state, int grade);

  Future<void> recordAttempt(PracticeAttemptRecord attempt);

  Future<void> addWrongQuestion({
    required String kind,
    required String refType,
    required String refKey,
    required String payloadJson,
    required DateTime now,
  });

  Future<void> resolveWrongByRef(
    String kind,
    String refType,
    String refKey,
    DateTime now,
  );

  Future<void> resolveWrongById(int id, DateTime now);

  Future<List<WrongQuestionItem>> loadWrongQuestions({int? bookId});

  Future<int> createSession({
    required String type,
    required DateTime startedAt,
    required int total,
  });

  Future<void> finishSession(
    int id, {
    required DateTime finishedAt,
    required int total,
    required int correct,
    required double score,
  });

  Future<String?> readValue(String key);

  Future<void> writeValue(String key, String value);

  Future<void> deleteValue(String key);

  Future<DailyProgress> loadDailyProgress(DateTime now);

  Future<PracticeStats> loadStats(DateTime now);

  Future<List<Book>> loadBooks();
}

class DriftPracticeRepository implements PracticeRepository {
  DriftPracticeRepository(this._db);

  final db.AppDatabase _db;

  late final DriftLessonRepository _lessons = DriftLessonRepository(_db);

  // ---------------------------------------------------------------------------
  // 出题数据
  // ---------------------------------------------------------------------------

  @override
  Future<PracticeLessonSource?> loadLessonSource(
    int bookId,
    int lessonId,
  ) async {
    final LessonDetail detail;
    try {
      detail = await _lessons.loadLesson(bookId, lessonId);
    } on LessonLoadException {
      return null;
    }
    final List<int> lessonWordIds = detail.words
        .map((LessonWord w) => w.word.id)
        .toList();
    final Map<int, List<String>> forms = await _loadForms(lessonWordIds);
    final List<PracticeWordData> words = detail.words.map((LessonWord lw) {
      final Word w = lw.word;
      return PracticeWordData(
        id: w.id,
        bookId: bookId,
        lessonId: lessonId,
        word: w.display,
        lemma: w.lemma,
        meaningCn: lw.meaningCn,
        phoneticUs: w.phoneticUs,
        phoneticUk: w.phoneticUk,
        pos: w.pos,
        exampleEn: lw.exampleEn,
        exampleCn: lw.exampleCn,
        exampleRefSeq: lw.exampleRefSentenceSeq,
        forms: forms[w.id] ?? const <String>[],
        tags: w.tags,
        cefr: w.cefr,
      );
    }).toList();

    final List<db.LessonWord> links = await (_db.select(
      _db.lessonWords,
    )..where((t) => t.bookId.equals(bookId))).get();
    final List<int> poolIds = links
        .map((db.LessonWord l) => l.wordId)
        .toSet()
        .toList();
    final List<db.Word> poolRows = poolIds.isEmpty
        ? const <db.Word>[]
        : await (_db.select(
            _db.words,
          )..where((t) => t.wordId.isIn(poolIds))).get();
    final List<PracticeWordData> pool = poolRows
        .map(
          (db.Word w) => PracticeWordData(
            id: w.wordId,
            bookId: bookId,
            lessonId: 0,
            word: w.display,
            lemma: w.lemma,
            meaningCn: w.meaningCn,
            phoneticUs: w.phoneticUs,
            phoneticUk: w.phoneticUk,
            pos: w.pos,
            tags: _parseTags(w.tagsJson),
            cefr: w.cefr,
          ),
        )
        .toList();

    return PracticeLessonSource(
      bookId: bookId,
      lessonId: lessonId,
      title: detail.lesson.title,
      indexText: detail.lesson.indexText,
      usAudio: detail.lesson.usAudio,
      sentences: detail.sentences,
      words: words,
      wordPool: pool,
    );
  }

  @override
  Future<List<PracticeWordData>> loadAllWords() async {
    final List<db.Word> rows = await _db.select(_db.words).get();
    return rows
        .map(
          (db.Word w) => PracticeWordData(
            id: w.wordId,
            bookId: 0,
            lessonId: 0,
            word: w.display,
            lemma: w.lemma,
            meaningCn: w.meaningCn,
            phoneticUs: w.phoneticUs,
            phoneticUk: w.phoneticUk,
            pos: w.pos,
            tags: _parseTags(w.tagsJson),
            cefr: w.cefr,
          ),
        )
        .toList();
  }

  @override
  Future<List<DueReviewWord>> loadDueWords(
    DateTime now, {
    int limit = 50,
  }) async {
    final List<db.WordReviewData> rows = await _db
        .select(_db.wordReview)
        .get();
    final List<db.WordReviewData> due =
        rows
            .where(
              (db.WordReviewData r) =>
                  r.dueAt != null && !r.dueAt!.isAfter(now),
            )
            .toList()
          ..sort(
            (db.WordReviewData a, db.WordReviewData b) =>
                a.dueAt!.compareTo(b.dueAt!),
          );
    final List<db.WordReviewData> picked = due.take(limit).toList();
    if (picked.isEmpty) return const <DueReviewWord>[];

    final List<int> ids = picked.map((db.WordReviewData r) => r.wordId).toList();
    final List<db.Word> wordRows = await (_db.select(
      _db.words,
    )..where((t) => t.wordId.isIn(ids))).get();
    final Map<int, db.Word> wordById = <int, db.Word>{
      for (final db.Word w in wordRows) w.wordId: w,
    };
    final List<db.LessonWord> links = await (_db.select(
      _db.lessonWords,
    )..where((t) => t.wordId.isIn(ids))).get();
    final Map<int, db.LessonWord> linkByWord = <int, db.LessonWord>{};
    for (final db.LessonWord link in links) {
      final db.LessonWord? existing = linkByWord[link.wordId];
      if (existing == null ||
          link.bookId < existing.bookId ||
          (link.bookId == existing.bookId &&
              link.lessonId < existing.lessonId)) {
        linkByWord[link.wordId] = link;
      }
    }
    final Map<int, List<String>> forms = await _loadForms(ids);

    final List<DueReviewWord> out = <DueReviewWord>[];
    for (final db.WordReviewData r in picked) {
      final db.Word? w = wordById[r.wordId];
      if (w == null) continue;
      final db.LessonWord? link = linkByWord[r.wordId];
      out.add(
        DueReviewWord(
          word: PracticeWordData(
            id: w.wordId,
            bookId: link?.bookId ?? 0,
            lessonId: link?.lessonId ?? 0,
            word: w.display,
            lemma: w.lemma,
            meaningCn: (link?.meaningInLesson ?? '').isNotEmpty
                ? link!.meaningInLesson!
                : w.meaningCn,
            phoneticUs: w.phoneticUs,
            phoneticUk: w.phoneticUk,
            pos: w.pos,
            exampleEn: link?.exampleEn,
            exampleCn: link?.exampleCn,
            exampleRefSeq: link?.exampleRefSentenceSeq,
            forms: forms[w.wordId] ?? const <String>[],
            tags: _parseTags(w.tagsJson),
            cefr: w.cefr,
          ),
          dueAt: r.dueAt!,
          reps: r.reps,
          lapses: r.lapses,
          ease: r.ease,
        ),
      );
    }
    return out;
  }

  Future<Map<int, List<String>>> _loadForms(List<int> wordIds) async {
    if (wordIds.isEmpty) return <int, List<String>>{};
    final List<db.WordForm> rows = await (_db.select(
      _db.wordForms,
    )..where((t) => t.wordId.isIn(wordIds))).get();
    final Map<int, List<String>> out = <int, List<String>>{};
    for (final db.WordForm row in rows) {
      out.putIfAbsent(row.wordId, () => <String>[]).add(row.surface);
    }
    return out;
  }

  static List<String> _parseTags(String raw) {
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((dynamic e) => '$e').toList();
      }
    } catch (_) {
      // 忽略脏数据
    }
    return const <String>[];
  }

  // ---------------------------------------------------------------------------
  // 复习调度（word_review）
  // ---------------------------------------------------------------------------

  @override
  Future<Sm2State?> loadWordReview(int wordId) async {
    final db.WordReviewData? row = await (_db.select(
      _db.wordReview,
    )..where((t) => t.wordId.equals(wordId))).getSingleOrNull();
    if (row == null) return null;
    return Sm2State(
      ease: row.ease,
      intervalDays: row.intervalDays,
      reps: row.reps,
      lapses: row.lapses,
      dueAt: row.dueAt,
      lastGrade: row.lastGrade,
    );
  }

  @override
  Future<void> saveWordReview(int wordId, Sm2State state, int grade) async {
    await _db
        .into(_db.wordReview)
        .insertOnConflictUpdate(
          db.WordReviewCompanion.insert(
            wordId: Value<int>(wordId),
            ease: Value<double>(state.ease),
            intervalDays: Value<double>(state.intervalDays),
            dueAt: Value<DateTime?>(state.dueAt),
            reps: Value<int>(state.reps),
            lapses: Value<int>(state.lapses),
            lastGrade: Value<int?>(grade),
          ),
        );
  }

  // ---------------------------------------------------------------------------
  // 作答记录 / 错题本 / 会话
  // ---------------------------------------------------------------------------

  @override
  Future<void> recordAttempt(PracticeAttemptRecord attempt) async {
    await _db
        .into(_db.practiceAttempts)
        .insert(
          db.PracticeAttemptsCompanion.insert(
            kind: attempt.kind,
            refType: attempt.refType,
            refKey: attempt.refKey,
            isCorrect: Value<bool>(attempt.isCorrect),
            score: Value<double>(attempt.score),
            userAnswer: Value<String?>(attempt.userAnswer),
            createdAt: attempt.createdAt,
            durationMs: Value<int?>(attempt.durationMs),
          ),
        );
  }

  @override
  Future<void> addWrongQuestion({
    required String kind,
    required String refType,
    required String refKey,
    required String payloadJson,
    required DateTime now,
  }) async {
    final db.WrongQuestion? existing =
        await (_db.select(_db.wrongQuestions)..where(
              (t) =>
                  t.kind.equals(kind) &
                  t.refType.equals(refType) &
                  t.refKey.equals(refKey) &
                  t.resolvedAt.isNull(),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await (_db.update(
        _db.wrongQuestions,
      )..where((t) => t.id.equals(existing.id))).write(
        db.WrongQuestionsCompanion(
          wrongCount: Value<int>(existing.wrongCount + 1),
          lastWrongAt: Value<DateTime>(now),
          payloadJson: Value<String>(payloadJson),
        ),
      );
      return;
    }
    await _db
        .into(_db.wrongQuestions)
        .insert(
          db.WrongQuestionsCompanion.insert(
            kind: kind,
            refType: refType,
            refKey: refKey,
            payloadJson: payloadJson,
            wrongCount: const Value<int>(1),
            lastWrongAt: now,
          ),
        );
  }

  @override
  Future<void> resolveWrongByRef(
    String kind,
    String refType,
    String refKey,
    DateTime now,
  ) async {
    await (_db.update(_db.wrongQuestions)..where(
          (t) =>
              t.kind.equals(kind) &
              t.refType.equals(refType) &
              t.refKey.equals(refKey) &
              t.resolvedAt.isNull(),
        ))
        .write(db.WrongQuestionsCompanion(resolvedAt: Value<DateTime?>(now)));
  }

  @override
  Future<void> resolveWrongById(int id, DateTime now) async {
    await (_db.update(
      _db.wrongQuestions,
    )..where((t) => t.id.equals(id))).write(
      db.WrongQuestionsCompanion(resolvedAt: Value<DateTime?>(now)),
    );
  }

  @override
  Future<List<WrongQuestionItem>> loadWrongQuestions({int? bookId}) async {
    final List<db.WrongQuestion> rows =
        await (_db.select(_db.wrongQuestions)
              ..where((t) => t.resolvedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.lastWrongAt)]))
            .get();
    final List<WrongQuestionItem> out = <WrongQuestionItem>[];
    for (final db.WrongQuestion row in rows) {
      PracticeQuestion? question;
      try {
        final dynamic decoded = jsonDecode(row.payloadJson);
        question = PracticeQuestion.tryFromJson(decoded);
      } catch (_) {
        question = null;
      }
      if (bookId != null && question?.bookId != bookId) continue;
      out.add(
        WrongQuestionItem(
          id: row.id,
          kind: row.kind,
          refType: row.refType,
          refKey: row.refKey,
          payloadJson: row.payloadJson,
          wrongCount: row.wrongCount,
          lastWrongAt: row.lastWrongAt,
          question: question,
        ),
      );
    }
    return out;
  }

  @override
  Future<int> createSession({
    required String type,
    required DateTime startedAt,
    required int total,
  }) {
    return _db
        .into(_db.practiceSessions)
        .insert(
          db.PracticeSessionsCompanion.insert(
            type: type,
            startedAt: startedAt,
            total: Value<int>(total),
          ),
        );
  }

  @override
  Future<void> finishSession(
    int id, {
    required DateTime finishedAt,
    required int total,
    required int correct,
    required double score,
  }) async {
    await (_db.update(
      _db.practiceSessions,
    )..where((t) => t.id.equals(id))).write(
      db.PracticeSessionsCompanion(
        finishedAt: Value<DateTime?>(finishedAt),
        total: Value<int>(total),
        correct: Value<int>(correct),
        score: Value<double?>(score),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // app_settings key-value（会话状态/结果/每日目标）
  // ---------------------------------------------------------------------------

  @override
  Future<String?> readValue(String key) async {
    final db.AppSetting? row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> writeValue(String key, String value) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          db.AppSettingsCompanion.insert(key: key, value: value),
        );
  }

  @override
  Future<void> deleteValue(String key) async {
    await (_db.delete(_db.appSettings)..where((t) => t.key.equals(key))).go();
  }

  // ---------------------------------------------------------------------------
  // 每日进度 / 统计
  // ---------------------------------------------------------------------------

  @override
  Future<DailyProgress> loadDailyProgress(DateTime now) async {
    final DateTime dayStart = DateTime(now.year, now.month, now.day);
    final DateTime dayEnd = dayStart.add(const Duration(days: 1));
    final List<db.PracticeAttempt> attempts = await (_db.select(
      _db.practiceAttempts,
    )..where(
          (t) =>
              t.createdAt.isBiggerOrEqualValue(dayStart) &
              t.createdAt.isSmallerThanValue(dayEnd),
        ))
        .get();
    final Set<String> newWords = <String>{};
    final Set<String> reviewWords = <String>{};
    for (final db.PracticeAttempt a in attempts) {
      if (a.refType == 'word') newWords.add(a.refKey);
      if (a.refType == 'review') reviewWords.add(a.refKey);
    }
    final List<db.StudyProgressData> progressRows = await _db
        .select(_db.studyProgress)
        .get();
    final int lessons = progressRows
        .where(
          (db.StudyProgressData r) =>
              r.completed &&
              r.lastStudiedAt != null &&
              !r.lastStudiedAt!.isBefore(dayStart) &&
              r.lastStudiedAt!.isBefore(dayEnd),
        )
        .length;
    return DailyProgress(
      day: dayStart,
      newWords: newWords.length,
      reviewWords: reviewWords.length,
      lessonsCompleted: lessons,
    );
  }

  @override
  Future<PracticeStats> loadStats(DateTime now) async {
    final List<db.PracticeAttempt> attempts = await _db
        .select(_db.practiceAttempts)
        .get();
    final List<db.WordReviewData> reviews = await _db
        .select(_db.wordReview)
        .get();
    final List<db.WrongQuestion> wrongs = await _db
        .select(_db.wrongQuestions)
        .get();
    final List<db.PracticeSession> sessions =
        await (_db.select(_db.practiceSessions)..orderBy([
              (t) => OrderingTerm.desc(t.startedAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    final List<db.StudyProgressData> progressRows = await _db
        .select(_db.studyProgress)
        .get();
    final List<db.Book> bookRows = await (_db.select(
      _db.books,
    )..orderBy([(t) => OrderingTerm.asc(t.bookId)])).get();

    final Set<String> learned = <String>{};
    int correct = 0;
    for (final db.PracticeAttempt a in attempts) {
      if (a.isCorrect == true) {
        correct++;
        if (a.refType == 'word') learned.add(a.refKey);
      }
    }
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<DayStat> days = <DayStat>[];
    for (int i = 6; i >= 0; i--) {
      final DateTime day = today.subtract(Duration(days: i));
      final DateTime next = day.add(const Duration(days: 1));
      int dayAttempts = 0;
      int dayCorrect = 0;
      for (final db.PracticeAttempt a in attempts) {
        if (!a.createdAt.isBefore(day) && a.createdAt.isBefore(next)) {
          dayAttempts++;
          if (a.isCorrect == true) dayCorrect++;
        }
      }
      days.add(DayStat(day: day, attempts: dayAttempts, correct: dayCorrect));
    }
    final int due = reviews
        .where(
          (db.WordReviewData r) => r.dueAt != null && !r.dueAt!.isAfter(now),
        )
        .length;
    final int wrongUnresolved = wrongs
        .where((db.WrongQuestion w) => w.resolvedAt == null)
        .length;
    final List<BookProgress> books = <BookProgress>[];
    for (final db.Book b in bookRows) {
      final int completed = progressRows
          .where(
            (db.StudyProgressData r) => r.bookId == b.bookId && r.completed,
          )
          .length;
      books.add(
        BookProgress(
          bookId: b.bookId,
          name: b.name,
          totalLessons: b.totalLessons,
          completedLessons: completed,
        ),
      );
    }
    return PracticeStats(
      totalAttempts: attempts.length,
      correctAttempts: correct,
      wordsLearned: learned.length,
      wordsTracked: reviews.length,
      wordsDue: due,
      wrongUnresolved: wrongUnresolved,
      sessionsTotal: sessions.length,
      sessionsFinished: sessions
          .where((db.PracticeSession s) => s.finishedAt != null)
          .length,
      last7Days: days,
      books: books,
      recentSessions: sessions
          .take(10)
          .map(
            (db.PracticeSession s) => SessionStat(
              id: s.id,
              type: s.type,
              startedAt: s.startedAt,
              finishedAt: s.finishedAt,
              total: s.total,
              correct: s.correct,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<List<Book>> loadBooks() async {
    final List<db.Book> rows = await (_db.select(
      _db.books,
    )..orderBy([(t) => OrderingTerm.asc(t.bookId)])).get();
    return rows
        .map(
          (db.Book row) => Book(
            bookId: row.bookId,
            name: row.name,
            subtitle: row.subtitle,
            totalLessons: row.totalLessons,
            coverUrl: row.coverUrl,
            voices: _parseTags(row.voicesJson),
          ),
        )
        .toList();
  }
}
