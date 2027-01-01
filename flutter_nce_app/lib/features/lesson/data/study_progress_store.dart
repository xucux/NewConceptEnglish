import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/db/database.dart';

/// 学习进度记录（对应 study_progress 表）。
@immutable
class StudyProgressRecord {
  const StudyProgressRecord({
    required this.lastSentenceSeq,
    required this.lastPositionMs,
    this.lastStudiedAt,
    this.completed = false,
  });

  final int lastSentenceSeq;
  final int lastPositionMs;
  final DateTime? lastStudiedAt;
  final bool completed;
}

abstract interface class StudyProgressStore {
  Future<StudyProgressRecord?> load(int bookId, int lessonId);

  Future<void> save(
    int bookId,
    int lessonId, {
    required int lastSentenceSeq,
    required int lastPositionMs,
    required bool completed,
  });
}

/// Drift 实现：写入 study_progress（按 bookId+lessonId upsert）。
class DriftStudyProgressStore implements StudyProgressStore {
  DriftStudyProgressStore(this._db);

  final AppDatabase _db;

  @override
  Future<StudyProgressRecord?> load(int bookId, int lessonId) async {
    final StudyProgressData? row = await (_db.select(_db.studyProgress)
          ..where((t) => t.bookId.equals(bookId) & t.lessonId.equals(lessonId)))
        .getSingleOrNull();
    if (row == null) return null;
    return StudyProgressRecord(
      lastSentenceSeq: row.lastSentenceSeq,
      lastPositionMs: row.lastPositionMs,
      lastStudiedAt: row.lastStudiedAt,
      completed: row.completed,
    );
  }

  @override
  Future<void> save(
    int bookId,
    int lessonId, {
    required int lastSentenceSeq,
    required int lastPositionMs,
    required bool completed,
  }) async {
    await _db
        .into(_db.studyProgress)
        .insertOnConflictUpdate(
          StudyProgressCompanion.insert(
            bookId: bookId,
            lessonId: lessonId,
            lastSentenceSeq: Value<int>(lastSentenceSeq),
            lastPositionMs: Value<int>(lastPositionMs),
            lastStudiedAt: Value<DateTime?>(DateTime.now()),
            completed: Value<bool>(completed),
          ),
        );
  }
}

/// 内存实现（测试用）。
class MemoryStudyProgressStore implements StudyProgressStore {
  final Map<String, StudyProgressRecord> records =
      <String, StudyProgressRecord>{};

  static String _key(int bookId, int lessonId) => '$bookId:$lessonId';

  @override
  Future<StudyProgressRecord?> load(int bookId, int lessonId) async =>
      records[_key(bookId, lessonId)];

  @override
  Future<void> save(
    int bookId,
    int lessonId, {
    required int lastSentenceSeq,
    required int lastPositionMs,
    required bool completed,
  }) async {
    records[_key(bookId, lessonId)] = StudyProgressRecord(
      lastSentenceSeq: lastSentenceSeq,
      lastPositionMs: lastPositionMs,
      lastStudiedAt: DateTime.now(),
      completed: completed,
    );
  }
}
