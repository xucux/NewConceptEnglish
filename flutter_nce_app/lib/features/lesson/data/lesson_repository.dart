import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/database.dart' as db;
import '../../books/domain/lesson.dart';
import '../domain/lesson_detail.dart';
import '../domain/sentence.dart';
import '../domain/word.dart';

/// 课文页数据来源抽象（测试可注入假实现）。
abstract interface class LessonRepository {
  Future<LessonDetail> loadLesson(int bookId, int lessonId);
}

/// 从本地 SQLite（资源包导入的数据）读取课文、句子与单词。
class DriftLessonRepository implements LessonRepository {
  DriftLessonRepository(this._db);

  final db.AppDatabase _db;

  @override
  Future<LessonDetail> loadLesson(int bookId, int lessonId) async {
    final db.Lesson? lessonRow =
        await (_db.select(_db.lessons)
              ..where((t) => t.bookId.equals(bookId) & t.id.equals(lessonId)))
            .getSingleOrNull();
    if (lessonRow == null) {
      throw LessonLoadException('未找到第 $lessonId 课，请确认资源包已导入（我的 → 离线资源管理）');
    }

    final List<db.Sentence> sentenceRows =
        await (_db.select(_db.sentences)
              ..where(
                (t) => t.bookId.equals(bookId) & t.lessonId.equals(lessonId),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
            .get();

    final db.Book? bookRow = await (_db.select(
      _db.books,
    )..where((t) => t.bookId.equals(bookId))).getSingleOrNull();

    final List<LessonWord> words = await _loadWords(bookId, lessonId);

    final List<db.AlignmentSilence> silenceRows =
        await (_db.select(_db.alignmentSilences)..where(
              (t) => t.bookId.equals(bookId) & t.lessonId.equals(lessonId),
            ))
            .get();
    final List<db.AlignmentWord> wordTimeRows =
        await (_db.select(_db.alignmentWords)..where(
              (t) => t.bookId.equals(bookId) & t.lessonId.equals(lessonId),
            ))
            .get();

    List<SilenceRange> silences(String voice) {
      final List<SilenceRange> list =
          silenceRows
              .where((db.AlignmentSilence r) => r.voice == voice)
              .map(
                (db.AlignmentSilence r) =>
                    SilenceRange(startMs: r.startMs, endMs: r.endMs),
              )
              .toList()
            ..sort(
              (SilenceRange a, SilenceRange b) =>
                  a.startMs.compareTo(b.startMs),
            );
      return list;
    }

    List<AlignmentWord> alignmentWords(String voice) {
      final List<AlignmentWord> list =
          wordTimeRows
              .where((db.AlignmentWord r) => r.voice == voice)
              .map(
                (db.AlignmentWord r) => AlignmentWord(
                  sentenceSeq: r.sentenceSeq,
                  seq: r.seq,
                  word: r.word,
                  startMs: r.startMs,
                  endMs: r.endMs,
                ),
              )
              .toList()
            ..sort((AlignmentWord a, AlignmentWord b) {
              final int c = a.sentenceSeq.compareTo(b.sentenceSeq);
              return c != 0 ? c : a.seq.compareTo(b.seq);
            });
      return list;
    }

    return LessonDetail(
      lesson: Lesson(
        id: lessonRow.id,
        bookId: lessonRow.bookId,
        title: lessonRow.title,
        indexText: lessonRow.indexText,
        displayNo: lessonRow.displayNo,
        sentenceCount: lessonRow.sentenceCount,
        wordCount: lessonRow.wordCount,
        usAudio: lessonRow.usAudio,
        ukAudio: lessonRow.ukAudio,
        durationMs: lessonRow.durationMs,
        ukDurationMs: lessonRow.ukDurationMs,
      ),
      sentences: sentenceRows
          .map(
            (db.Sentence row) => Sentence(
              seq: row.seq,
              kind: row.kind,
              en: row.en,
              cn: row.cn,
              startMs: row.startMs,
              endMs: row.endMs,
              ukStartMs: row.ukStartMs,
              ukEndMs: row.ukEndMs,
              alignConf: row.alignConf,
            ),
          )
          .toList(),
      words: words,
      bookVoices: bookRow == null
          ? const <String>[]
          : _parseVoices(bookRow.voicesJson),
      silencesUs: silences('us'),
      silencesUk: silences('uk'),
      wordsUs: alignmentWords('us'),
      wordsUk: alignmentWords('uk'),
    );
  }

  Future<List<LessonWord>> _loadWords(int bookId, int lessonId) async {
    final List<db.LessonWord> links =
        await (_db.select(_db.lessonWords)
              ..where(
                (t) => t.bookId.equals(bookId) & t.lessonId.equals(lessonId),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
            .get();
    if (links.isEmpty) return const <LessonWord>[];

    final List<int> wordIds = links.map((db.LessonWord l) => l.wordId).toList();
    final List<db.Word> wordRows = await (_db.select(
      _db.words,
    )..where((t) => t.wordId.isIn(wordIds))).get();
    final Map<int, db.Word> byId = <int, db.Word>{
      for (final db.Word w in wordRows) w.wordId: w,
    };

    final List<LessonWord> out = <LessonWord>[];
    for (final db.LessonWord link in links) {
      final db.Word? w = byId[link.wordId];
      if (w == null) continue;
      final String meaning =
          (link.meaningInLesson != null && link.meaningInLesson!.isNotEmpty)
          ? link.meaningInLesson!
          : w.meaningCn;
      out.add(
        LessonWord(
          word: Word(
            id: w.wordId,
            lemma: w.lemma,
            display: w.display,
            phoneticUk: w.phoneticUk,
            phoneticUs: w.phoneticUs,
            pos: w.pos,
            meaningCn: w.meaningCn,
            cefr: w.cefr,
            tags: _parseStringList(w.tagsJson),
          ),
          meaningCn: meaning,
          exampleEn: link.exampleEn,
          exampleCn: link.exampleCn,
          exampleRefSentenceSeq: link.exampleRefSentenceSeq,
        ),
      );
    }
    return out;
  }

  static List<String> _parseVoices(String raw) {
    final List<String> parsed = _parseStringList(raw);
    if (parsed.isNotEmpty) return parsed;
    return const <String>['us', 'uk'];
  }

  static List<String> _parseStringList(String raw) {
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
}
