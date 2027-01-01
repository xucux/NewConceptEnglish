import 'package:flutter/foundation.dart';

import 'practice_question.dart';

enum PracticeSessionType {
  lesson('本课练习'),
  review('今日复习'),
  wrong('错题重练'),
  drill('专项练习');

  const PracticeSessionType(this.label);

  final String label;

  static PracticeSessionType fromName(String? name) {
    for (final PracticeSessionType t in values) {
      if (t.name == name) return t;
    }
    return PracticeSessionType.lesson;
  }
}

/// 一道题的作答记录（持久化在会话状态 JSON 中）。
@immutable
class PracticeAnswerRecord {
  const PracticeAnswerRecord({
    required this.questionId,
    required this.userAnswer,
    required this.isCorrect,
    required this.score,
    required this.durationMs,
    this.usedHint = false,
  });

  final String questionId;
  final String userAnswer;
  final bool isCorrect;

  /// 0..1（选择题为 0/1；听写为词命中率；配对题为配对正确率）。
  final double score;
  final int durationMs;
  final bool usedHint;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'questionId': questionId,
    'userAnswer': userAnswer,
    'isCorrect': isCorrect,
    'score': score,
    'durationMs': durationMs,
    'usedHint': usedHint,
  };

  static PracticeAnswerRecord? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final String? questionId = raw['questionId'] is String
        ? raw['questionId'] as String
        : null;
    if (questionId == null) return null;
    return PracticeAnswerRecord(
      questionId: questionId,
      userAnswer: raw['userAnswer'] is String ? raw['userAnswer'] as String : '',
      isCorrect: raw['isCorrect'] == true,
      score: raw['score'] is num ? (raw['score'] as num).toDouble() : 0,
      durationMs: raw['durationMs'] is num
          ? (raw['durationMs'] as num).toInt()
          : 0,
      usedHint: raw['usedHint'] == true,
    );
  }
}

/// 练习会话状态：创建时落 `app_settings`（`practice.session.<id>`），每答一题更新，
/// 因此中途退出/杀进程后可从「继续上次练习」恢复。
@immutable
class PracticeSessionState {
  const PracticeSessionState({
    required this.id,
    required this.type,
    required this.title,
    required this.originRoute,
    required this.bookId,
    required this.lessonId,
    required this.questions,
    required this.startedAt,
    this.drillType,
    this.answers = const <PracticeAnswerRecord>[],
  });

  final int id;
  final PracticeSessionType type;
  final String title;

  /// 结果页「完成」返回的去向（'/practice' 或 '/lesson/:bookId/:lessonId' 等）。
  final String originRoute;
  final int bookId;
  final int lessonId;

  /// 专项练习的题型（混合/复习/错题为空）。
  final QuestionType? drillType;
  final List<PracticeQuestion> questions;
  final DateTime startedAt;
  final List<PracticeAnswerRecord> answers;

  int get total => questions.length;

  int get answeredCount => answers.length;

  int get correctCount =>
      answers.where((PracticeAnswerRecord a) => a.isCorrect).length;

  bool get isCompleted => answers.length >= questions.length;

  double get accuracy =>
      answers.isEmpty ? 0 : correctCount / answers.length;

  PracticeQuestion? get currentQuestion =>
      answers.length < questions.length ? questions[answers.length] : null;

  PracticeAnswerRecord? get lastAnswer =>
      answers.isEmpty ? null : answers.last;

  PracticeAnswerRecord? answerFor(String questionId) {
    for (final PracticeAnswerRecord a in answers) {
      if (a.questionId == questionId) return a;
    }
    return null;
  }

  PracticeSessionState withAnswer(PracticeAnswerRecord record) {
    return PracticeSessionState(
      id: id,
      type: type,
      title: title,
      originRoute: originRoute,
      bookId: bookId,
      lessonId: lessonId,
      drillType: drillType,
      questions: questions,
      startedAt: startedAt,
      answers: <PracticeAnswerRecord>[...answers, record],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type.name,
    'title': title,
    'originRoute': originRoute,
    'bookId': bookId,
    'lessonId': lessonId,
    'drillType': drillType?.name,
    'questions': questions.map((PracticeQuestion q) => q.toJson()).toList(),
    'startedAt': startedAt.toIso8601String(),
    'answers': answers.map((PracticeAnswerRecord a) => a.toJson()).toList(),
  };

  static PracticeSessionState? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final int? id = raw['id'] is num ? (raw['id'] as num).toInt() : null;
    if (id == null) return null;
    final List<PracticeQuestion> questions = <PracticeQuestion>[];
    for (final dynamic item in raw['questions'] is List
        ? raw['questions'] as List
        : const <dynamic>[]) {
      final PracticeQuestion? q = PracticeQuestion.tryFromJson(item);
      if (q != null) questions.add(q);
    }
    final List<PracticeAnswerRecord> answers = <PracticeAnswerRecord>[];
    for (final dynamic item in raw['answers'] is List
        ? raw['answers'] as List
        : const <dynamic>[]) {
      final PracticeAnswerRecord? a = PracticeAnswerRecord.tryFromJson(item);
      if (a != null) answers.add(a);
    }
    final DateTime startedAt =
        DateTime.tryParse('${raw['startedAt'] ?? ''}') ?? DateTime.now();
    return PracticeSessionState(
      id: id,
      type: PracticeSessionType.fromName(raw['type']?.toString()),
      title: raw['title'] is String ? raw['title'] as String : '练习',
      originRoute: raw['originRoute'] is String
          ? raw['originRoute'] as String
          : '/practice',
      bookId: raw['bookId'] is num ? (raw['bookId'] as num).toInt() : 0,
      lessonId: raw['lessonId'] is num ? (raw['lessonId'] as num).toInt() : 0,
      drillType: QuestionType.fromName(raw['drillType']?.toString()),
      questions: questions,
      startedAt: startedAt,
      answers: answers,
    );
  }
}

@immutable
class PracticeWrongItem {
  const PracticeWrongItem({
    required this.questionId,
    required this.type,
    required this.prompt,
    required this.userAnswer,
    required this.correctAnswer,
  });

  final String questionId;
  final QuestionType type;
  final String prompt;
  final String userAnswer;
  final String correctAnswer;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'questionId': questionId,
    'type': type.name,
    'prompt': prompt,
    'userAnswer': userAnswer,
    'correctAnswer': correctAnswer,
  };

  static PracticeWrongItem? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final QuestionType? type = QuestionType.fromName(raw['type']?.toString());
    if (type == null) return null;
    return PracticeWrongItem(
      questionId: raw['questionId'] is String ? raw['questionId'] as String : '',
      type: type,
      prompt: raw['prompt'] is String ? raw['prompt'] as String : '',
      userAnswer: raw['userAnswer'] is String ? raw['userAnswer'] as String : '',
      correctAnswer: raw['correctAnswer'] is String
          ? raw['correctAnswer'] as String
          : '',
    );
  }
}

/// 完成后的成绩单（落 `app_settings` 的 `practice.result.<id>`）。
@immutable
class PracticeSessionResult {
  const PracticeSessionResult({
    required this.sessionId,
    required this.type,
    required this.title,
    required this.originRoute,
    required this.bookId,
    required this.lessonId,
    required this.total,
    required this.correct,
    required this.score,
    required this.durationMs,
    required this.completedAt,
    this.drillType,
    this.wrongItems = const <PracticeWrongItem>[],
  });

  final int sessionId;
  final PracticeSessionType type;
  final String title;
  final String originRoute;
  final int bookId;
  final int lessonId;
  final QuestionType? drillType;
  final int total;
  final int correct;

  /// 正确率 0..1（按题数）。
  final double score;
  final int durationMs;
  final DateTime completedAt;
  final List<PracticeWrongItem> wrongItems;

  int get accuracyPercent => (score * 100).round();

  Map<String, dynamic> toJson() => <String, dynamic>{
    'sessionId': sessionId,
    'type': type.name,
    'title': title,
    'originRoute': originRoute,
    'bookId': bookId,
    'lessonId': lessonId,
    'drillType': drillType?.name,
    'total': total,
    'correct': correct,
    'score': score,
    'durationMs': durationMs,
    'completedAt': completedAt.toIso8601String(),
    'wrongItems': wrongItems.map((PracticeWrongItem e) => e.toJson()).toList(),
  };

  static PracticeSessionResult? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final int? sessionId = raw['sessionId'] is num
        ? (raw['sessionId'] as num).toInt()
        : null;
    if (sessionId == null) return null;
    final List<PracticeWrongItem> wrongItems = <PracticeWrongItem>[];
    for (final dynamic item in raw['wrongItems'] is List
        ? raw['wrongItems'] as List
        : const <dynamic>[]) {
      final PracticeWrongItem? w = PracticeWrongItem.tryFromJson(item);
      if (w != null) wrongItems.add(w);
    }
    return PracticeSessionResult(
      sessionId: sessionId,
      type: PracticeSessionType.fromName(raw['type']?.toString()),
      title: raw['title'] is String ? raw['title'] as String : '练习',
      originRoute: raw['originRoute'] is String
          ? raw['originRoute'] as String
          : '/practice',
      bookId: raw['bookId'] is num ? (raw['bookId'] as num).toInt() : 0,
      lessonId: raw['lessonId'] is num ? (raw['lessonId'] as num).toInt() : 0,
      drillType: QuestionType.fromName(raw['drillType']?.toString()),
      total: raw['total'] is num ? (raw['total'] as num).toInt() : 0,
      correct: raw['correct'] is num ? (raw['correct'] as num).toInt() : 0,
      score: raw['score'] is num ? (raw['score'] as num).toDouble() : 0,
      durationMs: raw['durationMs'] is num
          ? (raw['durationMs'] as num).toInt()
          : 0,
      completedAt:
          DateTime.tryParse('${raw['completedAt'] ?? ''}') ?? DateTime.now(),
      wrongItems: wrongItems,
    );
  }
}
