import 'dart:convert';

import '../data/practice_repository.dart';
import '../domain/practice_generator.dart';
import '../domain/practice_question.dart';
import '../domain/practice_session.dart';
import '../domain/practice_source.dart';
import '../domain/practice_stats.dart';
import '../domain/sm2.dart';

class PracticeException implements Exception {
  const PracticeException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 练习业务编排：创建会话（课/专项/复习/错题）、提交作答（attempts + SM-2 + 错题本 + 会话状态）、
/// 完成会话（practice_sessions + 结果单）、每日目标读写、活跃会话恢复。
class PracticeService {
  PracticeService({
    required this.repository,
    PracticeGenerator? generator,
  }) : generator = generator ?? PracticeGenerator();

  final PracticeRepository repository;
  final PracticeGenerator generator;

  static const String goalsKey = 'practice.goals';
  static const String activeSessionKey = 'practice.activeSessionId';

  static String sessionKey(int id) => 'practice.session.$id';

  static String resultKey(int id) => 'practice.result.$id';

  // ---------------------------------------------------------------------------
  // 每日目标
  // ---------------------------------------------------------------------------

  Future<DailyGoals> loadGoals() async {
    final String? raw = await repository.readValue(goalsKey);
    if (raw == null || raw.isEmpty) return const DailyGoals();
    try {
      return DailyGoals.fromJson(jsonDecode(raw));
    } catch (_) {
      return const DailyGoals();
    }
  }

  Future<void> saveGoals(DailyGoals goals) {
    return repository.writeValue(goalsKey, jsonEncode(goals.toJson()));
  }

  // ---------------------------------------------------------------------------
  // 创建会话
  // ---------------------------------------------------------------------------

  Future<int> startLessonSession({
    required int bookId,
    required int lessonId,
    QuestionType? onlyType,
    int count = 5,
    String originRoute = '/practice',
  }) async {
    final source = await repository.loadLessonSource(bookId, lessonId);
    if (source == null) {
      throw const PracticeException('未找到课文数据，请先导入资源包');
    }
    final List<PracticeQuestion> questions = onlyType == null
        ? generator.generateLessonMixed(source)
        : generator.generateByType(onlyType, source, count: count);
    if (questions.isEmpty) {
      throw PracticeException(
        onlyType == null
            ? '本课暂无可用题目（可能缺少词表或句子）'
            : '本课暂时没有可用的「${onlyType.label}」题目',
      );
    }
    final String label = source.indexText.isEmpty
        ? '$lessonId'
        : source.indexText;
    return _createSession(
      type: onlyType == null
          ? PracticeSessionType.lesson
          : PracticeSessionType.drill,
      title: onlyType == null
          ? '第$label课 ${source.title}'
          : '${onlyType.label} · 第$label课',
      originRoute: originRoute,
      bookId: bookId,
      lessonId: lessonId,
      drillType: onlyType,
      questions: questions,
    );
  }

  Future<int?> startReviewSession({
    String originRoute = '/practice/review',
    int count = 10,
  }) async {
    final DateTime now = DateTime.now();
    final List<DueReviewWord> due = await repository.loadDueWords(
      now,
      limit: 50,
    );
    if (due.isEmpty) return null;
    final List<PracticeWordData> pool = await repository.loadAllWords();
    final List<PracticeQuestion> questions = generator.generateReview(
      due.map((DueReviewWord d) => d.word).toList(),
      pool,
      count: count,
    );
    if (questions.isEmpty) return null;
    return _createSession(
      type: PracticeSessionType.review,
      title: '今日复习',
      originRoute: originRoute,
      bookId: due.first.word.bookId,
      lessonId: due.first.word.lessonId,
      drillType: null,
      questions: questions,
    );
  }

  Future<int?> startWrongSession({
    int? bookId,
    String originRoute = '/practice/wrong',
  }) async {
    final List<WrongQuestionItem> wrongs = await repository.loadWrongQuestions(
      bookId: bookId,
    );
    final List<PracticeQuestion> questions = wrongs
        .map((WrongQuestionItem w) => w.question)
        .whereType<PracticeQuestion>()
        .take(20)
        .toList();
    if (questions.isEmpty) return null;
    return _createSession(
      type: PracticeSessionType.wrong,
      title: '错题重练',
      originRoute: originRoute,
      bookId: questions.first.bookId,
      lessonId: questions.first.lessonId,
      drillType: null,
      questions: questions,
    );
  }

  Future<int> _createSession({
    required PracticeSessionType type,
    required String title,
    required String originRoute,
    required int bookId,
    required int lessonId,
    required QuestionType? drillType,
    required List<PracticeQuestion> questions,
  }) async {
    final DateTime now = DateTime.now();
    final int id = await repository.createSession(
      type: type.name,
      startedAt: now,
      total: questions.length,
    );
    final PracticeSessionState state = PracticeSessionState(
      id: id,
      type: type,
      title: title,
      originRoute: originRoute,
      bookId: bookId,
      lessonId: lessonId,
      drillType: drillType,
      questions: questions,
      startedAt: now,
    );
    await repository.writeValue(sessionKey(id), jsonEncode(state.toJson()));
    await repository.writeValue(activeSessionKey, '$id');
    return id;
  }

  // ---------------------------------------------------------------------------
  // 读取会话 / 结果
  // ---------------------------------------------------------------------------

  Future<PracticeSessionState?> loadSession(int id) async {
    final String? raw = await repository.readValue(sessionKey(id));
    if (raw == null || raw.isEmpty) return null;
    try {
      return PracticeSessionState.tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<PracticeSessionState?> loadActiveSession() async {
    final String? rawId = await repository.readValue(activeSessionKey);
    final int? id = int.tryParse(rawId ?? '');
    if (id == null) return null;
    final PracticeSessionState? state = await loadSession(id);
    if (state == null || state.isCompleted) {
      await repository.deleteValue(activeSessionKey);
      return null;
    }
    return state;
  }

  Future<PracticeSessionResult?> loadResult(int id) async {
    final String? raw = await repository.readValue(resultKey(id));
    if (raw == null || raw.isEmpty) return null;
    try {
      return PracticeSessionResult.tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  /// 放弃当前练习：清理活跃标记与会话状态（保留未完成的 practice_sessions 行）。
  Future<void> abandonSession(int id) async {
    final String? active = await repository.readValue(activeSessionKey);
    if (active == '$id') {
      await repository.deleteValue(activeSessionKey);
    }
    await repository.deleteValue(sessionKey(id));
  }

  // ---------------------------------------------------------------------------
  // 作答与完成
  // ---------------------------------------------------------------------------

  /// 提交当前题目的作答：写 attempts → 词级 SM-2 → 错题本（答错）/ 消除错题（错题重练答对）
  /// → 更新并持久化会话状态。返回更新后的会话状态。
  Future<PracticeSessionState> submitAnswer({
    required PracticeSessionState session,
    required String userAnswer,
    required bool isCorrect,
    required double score,
    required int durationMs,
    bool usedHint = false,
  }) async {
    final PracticeQuestion? q = session.currentQuestion;
    if (q == null) {
      throw const PracticeException('当前没有待作答题目');
    }
    final DateTime now = DateTime.now();
    final double normalizedScore = score.clamp(0.0, 1.0).toDouble();
    final String attemptRefType = switch (session.type) {
      PracticeSessionType.review => 'review',
      PracticeSessionType.wrong => 'wrong',
      _ => q.refType,
    };
    await repository.recordAttempt(
      PracticeAttemptRecord(
        kind: q.type.name,
        refType: attemptRefType,
        refKey: q.refKey,
        isCorrect: isCorrect,
        score: normalizedScore,
        userAnswer: userAnswer,
        createdAt: now,
        durationMs: durationMs,
      ),
    );
    if (q.refType == 'word') {
      final int? wordId = int.tryParse(q.refKey);
      if (wordId != null) {
        final Sm2State? existing = await repository.loadWordReview(wordId);
        final int quality = Sm2.qualityFromResult(
          isCorrect: isCorrect,
          score: normalizedScore,
          usedHint: usedHint,
        );
        final Sm2State updated = Sm2.review(
          ease: existing?.ease ?? 2.5,
          intervalDays: existing?.intervalDays ?? 0,
          reps: existing?.reps ?? 0,
          lapses: existing?.lapses ?? 0,
          quality: quality,
          now: now,
        );
        await repository.saveWordReview(wordId, updated, quality);
      }
    }
    if (!isCorrect) {
      await repository.addWrongQuestion(
        kind: q.type.name,
        refType: q.refType,
        refKey: q.refKey,
        payloadJson: jsonEncode(q.toJson()),
        now: now,
      );
    } else if (session.type == PracticeSessionType.wrong) {
      await repository.resolveWrongByRef(q.type.name, q.refType, q.refKey, now);
    }
    final PracticeAnswerRecord record = PracticeAnswerRecord(
      questionId: q.id,
      userAnswer: userAnswer,
      isCorrect: isCorrect,
      score: normalizedScore,
      durationMs: durationMs,
      usedHint: usedHint,
    );
    final PracticeSessionState updatedSession = session.withAnswer(record);
    await repository.writeValue(
      sessionKey(session.id),
      jsonEncode(updatedSession.toJson()),
    );
    return updatedSession;
  }

  Future<PracticeSessionResult> finishSession(
    PracticeSessionState session,
  ) async {
    if (!session.isCompleted) {
      throw const PracticeException('还有题目未完成');
    }
    final DateTime now = DateTime.now();
    final int total = session.total;
    final int correct = session.correctCount;
    final double score = total == 0 ? 0 : correct / total;
    await repository.finishSession(
      session.id,
      finishedAt: now,
      total: total,
      correct: correct,
      score: score,
    );
    final List<PracticeWrongItem> wrongItems = <PracticeWrongItem>[];
    for (int i = 0; i < session.questions.length; i++) {
      final PracticeQuestion q = session.questions[i];
      if (i >= session.answers.length) continue;
      final PracticeAnswerRecord a = session.answers[i];
      if (a.isCorrect) continue;
      wrongItems.add(
        PracticeWrongItem(
          questionId: q.id,
          type: q.type,
          prompt: q.prompt,
          userAnswer: a.userAnswer,
          correctAnswer: q.correctAnswerText,
        ),
      );
    }
    final PracticeSessionResult result = PracticeSessionResult(
      sessionId: session.id,
      type: session.type,
      title: session.title,
      originRoute: session.originRoute,
      bookId: session.bookId,
      lessonId: session.lessonId,
      drillType: session.drillType,
      total: total,
      correct: correct,
      score: score,
      durationMs: now.difference(session.startedAt).inMilliseconds,
      completedAt: now,
      wrongItems: wrongItems,
    );
    await repository.writeValue(
      resultKey(session.id),
      jsonEncode(result.toJson()),
    );
    await repository.deleteValue(sessionKey(session.id));
    final String? active = await repository.readValue(activeSessionKey);
    if (active == '${session.id}') {
      await repository.deleteValue(activeSessionKey);
    }
    return result;
  }
}
