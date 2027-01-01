import 'package:flutter/foundation.dart';

import 'practice_question.dart';
import 'practice_source.dart';

/// 每日目标（默认新学 10 词 / 复习 20 词 / 完成 2 课，可调）。
@immutable
class DailyGoals {
  const DailyGoals({
    this.newWords = 10,
    this.reviewWords = 20,
    this.lessons = 2,
  });

  final int newWords;
  final int reviewWords;
  final int lessons;

  static const List<int> newWordOptions = <int>[5, 10, 15, 20];
  static const List<int> reviewWordOptions = <int>[10, 20, 30, 50];
  static const List<int> lessonOptions = <int>[1, 2, 3, 5];

  DailyGoals copyWith({int? newWords, int? reviewWords, int? lessons}) {
    return DailyGoals(
      newWords: newWords ?? this.newWords,
      reviewWords: reviewWords ?? this.reviewWords,
      lessons: lessons ?? this.lessons,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'newWords': newWords,
    'reviewWords': reviewWords,
    'lessons': lessons,
  };

  static DailyGoals fromJson(dynamic raw) {
    if (raw is! Map) return const DailyGoals();
    int read(String key, int fallback) {
      final dynamic v = raw[key];
      if (v is num && v > 0) return v.toInt();
      return fallback;
    }

    return DailyGoals(
      newWords: read('newWords', 10),
      reviewWords: read('reviewWords', 20),
      lessons: read('lessons', 2),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyGoals &&
          other.newWords == newWords &&
          other.reviewWords == reviewWords &&
          other.lessons == lessons;

  @override
  int get hashCode => Object.hash(newWords, reviewWords, lessons);
}

/// 今日进度（来自 practice_attempts / study_progress）。
@immutable
class DailyProgress {
  const DailyProgress({
    required this.day,
    this.newWords = 0,
    this.reviewWords = 0,
    this.lessonsCompleted = 0,
  });

  final DateTime day;
  final int newWords;
  final int reviewWords;
  final int lessonsCompleted;

  bool get allDone =>
      newWords > 0 || reviewWords > 0 || lessonsCompleted > 0;
}

/// 错题本条目（wrong_questions + 解析出的题目）。
@immutable
class WrongQuestionItem {
  const WrongQuestionItem({
    required this.id,
    required this.kind,
    required this.refType,
    required this.refKey,
    required this.payloadJson,
    required this.wrongCount,
    required this.lastWrongAt,
    this.question,
  });

  final int id;
  final String kind;
  final String refType;
  final String refKey;
  final String payloadJson;
  final int wrongCount;
  final DateTime lastWrongAt;

  /// 由 payloadJson 解析出的原题；解析失败为 null（旧/脏数据时用于跳过重练）。
  final PracticeQuestion? question;

  int get bookId => question?.bookId ?? 0;

  int get lessonId => question?.lessonId ?? 0;

  String get typeLabel => question?.type.label ?? kind;

  String get promptText => question?.prompt ?? '(题目数据损坏，无法重练)';
}

/// 到期复习词条目（word_review + words/lesson_words）。
@immutable
class DueReviewWord {
  const DueReviewWord({
    required this.word,
    required this.dueAt,
    required this.reps,
    required this.lapses,
    required this.ease,
  });

  final PracticeWordData word;
  final DateTime dueAt;
  final int reps;
  final int lapses;
  final double ease;
}

@immutable
class DayStat {
  const DayStat({
    required this.day,
    required this.attempts,
    required this.correct,
  });

  final DateTime day;
  final int attempts;
  final int correct;

  double get accuracy => attempts == 0 ? 0 : correct / attempts;
}

@immutable
class BookProgress {
  const BookProgress({
    required this.bookId,
    required this.name,
    required this.totalLessons,
    required this.completedLessons,
  });

  final int bookId;
  final String name;
  final int totalLessons;
  final int completedLessons;

  double get ratio =>
      totalLessons <= 0 ? 0 : (completedLessons / totalLessons).clamp(0.0, 1.0);
}

@immutable
class SessionStat {
  const SessionStat({
    required this.id,
    required this.type,
    required this.startedAt,
    required this.finishedAt,
    required this.total,
    required this.correct,
  });

  final int id;
  final String type;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int total;
  final int correct;
}

/// 学习统计页聚合数据。
@immutable
class PracticeStats {
  const PracticeStats({
    this.totalAttempts = 0,
    this.correctAttempts = 0,
    this.wordsLearned = 0,
    this.wordsTracked = 0,
    this.wordsDue = 0,
    this.wrongUnresolved = 0,
    this.sessionsTotal = 0,
    this.sessionsFinished = 0,
    this.last7Days = const <DayStat>[],
    this.books = const <BookProgress>[],
    this.recentSessions = const <SessionStat>[],
  });

  final int totalAttempts;
  final int correctAttempts;
  final int wordsLearned;
  final int wordsTracked;
  final int wordsDue;
  final int wrongUnresolved;
  final int sessionsTotal;
  final int sessionsFinished;
  final List<DayStat> last7Days;
  final List<BookProgress> books;
  final List<SessionStat> recentSessions;

  double get accuracy =>
      totalAttempts == 0 ? 0 : correctAttempts / totalAttempts;
}
