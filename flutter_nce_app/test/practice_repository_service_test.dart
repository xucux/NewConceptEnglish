import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:english_learn/core/db/database.dart' as db;
import 'package:english_learn/features/practice/application/practice_service.dart';
import 'package:english_learn/features/practice/data/practice_repository.dart';
import 'package:english_learn/features/practice/domain/practice_generator.dart';
import 'package:english_learn/features/practice/domain/practice_question.dart';
import 'package:english_learn/features/practice/domain/practice_session.dart';
import 'package:english_learn/features/practice/domain/practice_stats.dart';
import 'package:english_learn/features/practice/domain/sm2.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/practice_fixtures.dart';

class _Env {
  _Env(this.f, this.repo, this.service);

  final PracticeFixture f;
  final DriftPracticeRepository repo;
  final PracticeService service;
}

Future<_Env> _setup() async {
  final PracticeFixture f = await createPracticeFixture();
  final DriftPracticeRepository repo = DriftPracticeRepository(f.db);
  final PracticeService service = PracticeService(
    repository: repo,
    generator: PracticeGenerator(random: Random(42)),
  );
  addTearDown(() async {
    await f.db.close();
  });
  return _Env(f, repo, service);
}

PracticeAnswerRecord _answer(PracticeQuestion q, {required bool correct}) {
  switch (q.type) {
    case QuestionType.meaningChoice:
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: q.options[idx],
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 200,
      );
    case QuestionType.spelling:
    case QuestionType.cloze:
    case QuestionType.dictation:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: correct ? q.answer : 'wrong',
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 300,
      );
    case QuestionType.listeningChoice:
      final int idx = correct
          ? q.correctIndex!
          : (q.correctIndex! + 1) % q.options.length;
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: q.options[idx],
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 250,
      );
    case QuestionType.sentenceOrder:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: correct
            ? q.answerTokens.join(' ')
            : q.answerTokens.reversed.join(' '),
        isCorrect: correct,
        score: correct ? 1 : 0,
        durationMs: 400,
      );
    case QuestionType.translationMatch:
      return PracticeAnswerRecord(
        questionId: q.id,
        userAnswer: '配对完成（错误 ${correct ? 0 : 1} 次）',
        isCorrect: correct,
        score: correct ? 1 : 0.75,
        durationMs: 500,
      );
  }
}

Future<PracticeSessionState> _submit(
  PracticeService service,
  PracticeSessionState session, {
  required bool correct,
}) async {
  final PracticeQuestion q = session.currentQuestion!;
  final PracticeAnswerRecord a = _answer(q, correct: correct);
  return service.submitAnswer(
    session: session,
    userAnswer: a.userAnswer,
    isCorrect: a.isCorrect,
    score: a.score,
    durationMs: a.durationMs,
  );
}

void main() {
  group('DriftPracticeRepository 读取', () {
    test('loadLessonSource：课文/句子/词表（含 forms、例句引用）与全册词池', () async {
      final _Env env = await _setup();
      final source = await env.repo.loadLessonSource(1, 1);
      expect(source, isNotNull);
      expect(source!.title, 'Excuse Me!');
      expect(source.indexText, '1&2');
      expect(source.usAudio, 'audio/us/l001.mp3');
      expect(source.sentences, hasLength(6));
      expect(source.words, hasLength(10));
      expect(source.wordPool, hasLength(10));
      final handbag = source.words.firstWhere((w) => w.lemma == 'handbag');
      expect(handbag.id, env.f.word('handbag'));
      expect(handbag.meaningCn, '手提包');
      expect(handbag.forms, <String>['handbags']);
      expect(handbag.exampleEn, 'Is this your handbag?');
      expect(handbag.exampleRefSeq, 3);
      expect(handbag.phoneticUs, '/ˈhændbæg/');
      expect(await env.repo.loadLessonSource(1, 99), isNull);

      final source2 = await env.repo.loadLessonSource(2, 1);
      expect(source2!.words, hasLength(4));
      expect(source2.wordPool, hasLength(4));
    });

    test('loadBooks 与 loadAllWords', () async {
      final _Env env = await _setup();
      final books = await env.repo.loadBooks();
      expect(books.map((b) => b.bookId).toList(), <int>[1, 2]);
      expect(books.first.name, '新概念英语第1册');
      expect(books.first.voices, <String>['us', 'uk']);
      final all = await env.repo.loadAllWords();
      expect(all, hasLength(14));
    });
  });

  group('会话生命周期', () {
    test('创建混合练习会话：落库 practice_sessions + 活跃会话可恢复', () async {
      final _Env env = await _setup();
      final int id = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        originRoute: '/practice',
      );
      expect(id, 1);
      final sessions = await env.f.db.select(env.f.db.practiceSessions).get();
      expect(sessions, hasLength(1));
      expect(sessions.single.type, 'lesson');
      expect(sessions.single.total, 10);
      expect(sessions.single.finishedAt, isNull);

      final PracticeSessionState? active = await env.service.loadActiveSession();
      expect(active, isNotNull);
      expect(active!.id, id);
      expect(active.type, PracticeSessionType.lesson);
      expect(active.title, contains('第1&2课'));
      expect(active.questions, hasLength(10));
      expect(active.originRoute, '/practice');
      expect(active.isCompleted, isFalse);
    });

    test('答错：写 attempt、SM-2 质量 1、错题本（同题再错累计次数），会话状态持久化', () async {
      final _Env env = await _setup();
      final int id = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
      );
      PracticeSessionState session = (await env.service.loadSession(id))!;
      final PracticeQuestion q = session.currentQuestion!;
      expect(q.type, QuestionType.meaningChoice);
      session = await _submit(env.service, session, correct: false);
      expect(session.answers, hasLength(1));
      expect(session.answers.single.isCorrect, isFalse);
      expect(session.currentQuestion!.id, isNot(q.id));

      final attempts = await env.f.db.select(env.f.db.practiceAttempts).get();
      expect(attempts, hasLength(1));
      expect(attempts.single.kind, 'meaningChoice');
      expect(attempts.single.refType, 'word');
      expect(attempts.single.refKey, q.refKey);
      expect(attempts.single.isCorrect, isFalse);
      expect(attempts.single.score, 0);
      expect(attempts.single.durationMs, 200);

      final review = await env.repo.loadWordReview(int.parse(q.refKey));
      expect(review, isNotNull);
      expect(review!.reps, 0);
      expect(review.lapses, 1);
      expect(review.intervalDays, 1);
      expect(review.lastGrade, 1);
      expect(review.ease, closeTo(1.96, 1e-9));
      expect(review.dueAt!.isAfter(DateTime.now()), isTrue);

      final wrongs = await env.repo.loadWrongQuestions();
      expect(wrongs, hasLength(1));
      expect(wrongs.single.kind, 'meaningChoice');
      expect(wrongs.single.refType, 'word');
      expect(wrongs.single.refKey, q.refKey);
      expect(wrongs.single.wrongCount, 1);
      expect(wrongs.single.question!.prompt, q.prompt);
      expect(wrongs.single.bookId, 1);

      // 同一题再错一次 → wrongCount 累加，不新增行
      await env.repo.addWrongQuestion(
        kind: 'meaningChoice',
        refType: 'word',
        refKey: q.refKey,
        payloadJson: jsonEncode(q.toJson()),
        now: DateTime.now(),
      );
      final again = await env.repo.loadWrongQuestions();
      expect(again, hasLength(1));
      expect(again.single.wrongCount, 2);

      // 会话状态已落盘，可恢复
      final reloaded = await env.service.loadSession(id);
      expect(reloaded!.answers, hasLength(1));
      expect(reloaded.answers.single.isCorrect, isFalse);
      expect(reloaded.currentQuestion!.id, session.currentQuestion!.id);
    });

    test('答对：写 attempt、SM-2 质量 4（reps=1, interval=1），不进错题本', () async {
      final _Env env = await _setup();
      final int id = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
      );
      PracticeSessionState session = (await env.service.loadSession(id))!;
      final PracticeQuestion q = session.currentQuestion!;
      session = await _submit(env.service, session, correct: true);
      expect(session.answers.single.isCorrect, isTrue);
      final review = await env.repo.loadWordReview(int.parse(q.refKey));
      expect(review!.reps, 1);
      expect(review.intervalDays, 1);
      expect(review.lapses, 0);
      expect(review.lastGrade, 4);
      expect(review.ease, closeTo(2.5, 1e-9));
      expect(await env.repo.loadWrongQuestions(), isEmpty);
    });

    test('完成会话：结算 practice_sessions、写结果单（含错题明细）、清理活跃/会话状态', () async {
      final _Env env = await _setup();
      final int id = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        onlyType: QuestionType.meaningChoice,
        count: 2,
      );
      PracticeSessionState session = (await env.service.loadSession(id))!;
      expect(session.total, 2);
      expect(session.type, PracticeSessionType.drill);
      expect(session.drillType, QuestionType.meaningChoice);
      session = await _submit(env.service, session, correct: true);
      session = await _submit(env.service, session, correct: false);
      expect(session.isCompleted, isTrue);

      final PracticeSessionResult result = await env.service.finishSession(
        session,
      );
      expect(result.sessionId, id);
      expect(result.total, 2);
      expect(result.correct, 1);
      expect(result.score, 0.5);
      expect(result.accuracyPercent, 50);
      expect(result.wrongItems, hasLength(1));
      expect(result.wrongItems.single.userAnswer, isNot(result.wrongItems.single.correctAnswer));
      expect(result.drillType, QuestionType.meaningChoice);
      expect(result.originRoute, '/practice');

      final row = (await env.f.db.select(env.f.db.practiceSessions).get()).single;
      expect(row.finishedAt, isNotNull);
      expect(row.total, 2);
      expect(row.correct, 1);
      expect(row.score, 0.5);

      expect(await env.service.loadResult(id), isNotNull);
      expect(await env.service.loadSession(id), isNull);
      expect(await env.service.loadActiveSession(), isNull);
      expect(await env.repo.readValue(PracticeService.activeSessionKey), isNull);
    });

    test('中途退出可恢复；abandonSession 清理活跃标记', () async {
      final _Env env = await _setup();
      final int id = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
      );
      PracticeSessionState session = (await env.service.loadSession(id))!;
      session = await _submit(env.service, session, correct: true);
      final PracticeSessionState? resumed = await env.service.loadActiveSession();
      expect(resumed!.answers, hasLength(1));
      expect(resumed.answeredCount, 1);
      expect(resumed.total, 10);

      await env.service.abandonSession(id);
      expect(await env.service.loadActiveSession(), isNull);
      expect(await env.service.loadSession(id), isNull);
      expect(await env.repo.readValue(PracticeService.activeSessionKey), isNull);
    });
  });

  group('今日复习与 SM-2 队列', () {
    test('到期词列表过滤未到期/缺失词条，按到期时间排序并带词条信息', () async {
      final _Env env = await _setup();
      final DateTime now = DateTime.now();
      await env.repo.saveWordReview(
        env.f.word('handbag'),
        Sm2State(ease: 2.5, intervalDays: 1, reps: 1, lapses: 0, dueAt: now.subtract(const Duration(hours: 2)), lastGrade: 4),
        4,
      );
      await env.repo.saveWordReview(
        env.f.word('excuse'),
        Sm2State(ease: 2.5, intervalDays: 1, reps: 1, lapses: 0, dueAt: now.subtract(const Duration(days: 1)), lastGrade: 4),
        4,
      );
      await env.repo.saveWordReview(
        env.f.word('coat'),
        Sm2State(ease: 2.5, intervalDays: 1, reps: 1, lapses: 0, dueAt: now.add(const Duration(days: 1)), lastGrade: 4),
        4,
      );
      final due = await env.repo.loadDueWords(now);
      expect(due.map((d) => d.word.lemma).toList(), <String>['excuse', 'handbag']);
      expect(due.first.word.meaningCn, '原谅；劳驾');
      expect(due.first.word.bookId, 1);
      expect(due.first.word.lessonId, 1);
      expect(due.first.word.exampleEn, 'Excuse me!');

      final limited = await env.repo.loadDueWords(now, limit: 1);
      expect(limited, hasLength(1));
      expect(limited.single.word.lemma, 'excuse');
    });

    test('开始复习 → 交替词义/拼写 → 答对推进 SM-2 → 完成 → 到期词清空', () async {
      final _Env env = await _setup();
      final DateTime now = DateTime.now();
      for (final String lemma in <String>['handbag', 'excuse']) {
        await env.repo.saveWordReview(
          env.f.word(lemma),
          Sm2State(ease: 2.5, intervalDays: 1, reps: 1, lapses: 0, dueAt: now.subtract(const Duration(hours: 1)), lastGrade: 4),
          4,
        );
      }
      expect((await env.repo.loadDueWords(now)), hasLength(2));
      final int? id = await env.service.startReviewSession();
      expect(id, isNotNull);
      PracticeSessionState session = (await env.service.loadSession(id!))!;
      expect(session.type, PracticeSessionType.review);
      expect(session.title, '今日复习');
      expect(session.questions, hasLength(2));
      expect(
        session.questions.map((q) => q.type).toList(),
        <QuestionType>[QuestionType.meaningChoice, QuestionType.spelling],
      );
      while (!session.isCompleted) {
        session = await _submit(env.service, session, correct: true);
      }
      final result = await env.service.finishSession(session);
      expect(result.total, 2);
      expect(result.correct, 2);
      expect(result.wrongItems, isEmpty);

      final attempts = await env.f.db.select(env.f.db.practiceAttempts).get();
      expect(attempts, hasLength(2));
      expect(attempts.every((a) => a.refType == 'review'), isTrue);
      final reviews = await env.f.db.select(env.f.db.wordReview).get();
      expect(reviews, hasLength(2));
      for (final r in reviews) {
        expect(r.reps, 2);
        expect(r.intervalDays, 6);
        expect(r.dueAt!.isAfter(DateTime.now()), isTrue);
      }
      expect(await env.repo.loadDueWords(DateTime.now()), isEmpty);
      final progress = await env.repo.loadDailyProgress(DateTime.now());
      expect(progress.reviewWords, 2);
      expect(progress.newWords, 0);
    });

    test('无到期词时 startReviewSession 返回 null', () async {
      final _Env env = await _setup();
      expect(await env.service.startReviewSession(), isNull);
    });
  });

  group('错题本与错题重练', () {
    test('错题重练答对后按 kind+refType+refKey 自动消除；attempts.refType=wrong', () async {
      final _Env env = await _setup();
      final int drillId = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        onlyType: QuestionType.meaningChoice,
        count: 1,
      );
      PracticeSessionState drill = (await env.service.loadSession(drillId))!;
      drill = await _submit(env.service, drill, correct: false);
      await env.service.finishSession(drill);
      expect(await env.repo.loadWrongQuestions(), hasLength(1));

      final int? wrongSessionId = await env.service.startWrongSession(bookId: 1);
      expect(wrongSessionId, isNotNull);
      PracticeSessionState wrongSession = (await env.service.loadSession(
        wrongSessionId!,
      ))!;
      expect(wrongSession.type, PracticeSessionType.wrong);
      expect(wrongSession.questions, hasLength(1));
      expect(wrongSession.questions.single.type, QuestionType.meaningChoice);

      wrongSession = await _submit(env.service, wrongSession, correct: true);
      expect(await env.repo.loadWrongQuestions(), isEmpty);
      final result = await env.service.finishSession(wrongSession);
      expect(result.correct, 1);
      expect(result.wrongItems, isEmpty);
      final attempts = await env.f.db.select(env.f.db.practiceAttempts).get();
      expect(attempts.map((a) => a.refType).toList(), <String>['word', 'wrong']);
      expect(await env.service.startWrongSession(), isNull);
    });

    test('按册筛选错题；损坏 payload 不参与重练但可标记已掌握', () async {
      final _Env env = await _setup();
      // 册1 错 1 题
      final int d1 = await env.service.startLessonSession(
        bookId: 1,
        lessonId: 1,
        onlyType: QuestionType.meaningChoice,
        count: 1,
      );
      await _submit(env.service, (await env.service.loadSession(d1))!, correct: false);

      // 册2 错 1 题
      final int d2 = await env.service.startLessonSession(
        bookId: 2,
        lessonId: 1,
        onlyType: QuestionType.meaningChoice,
        count: 1,
      );
      await _submit(env.service, (await env.service.loadSession(d2))!, correct: false);

      // 损坏的错题记录
      await env.repo.addWrongQuestion(
        kind: 'cloze',
        refType: 'word',
        refKey: '999',
        payloadJson: '{broken',
        now: DateTime.now(),
      );

      final all = await env.repo.loadWrongQuestions();
      expect(all, hasLength(3));
      expect(all.where((w) => w.question == null), hasLength(1));
      final book2 = await env.repo.loadWrongQuestions(bookId: 2);
      expect(book2, hasLength(1));
      expect(book2.single.question!.bookId, 2);

      final int? wrongId = await env.service.startWrongSession(bookId: 2);
      final PracticeSessionState ws = (await env.service.loadSession(wrongId!))!;
      expect(ws.questions, hasLength(1));
      expect(ws.questions.single.bookId, 2);
      await env.service.abandonSession(wrongId);

      final broken = all.firstWhere((w) => w.question == null);
      await env.repo.resolveWrongById(broken.id, DateTime.now());
      expect(await env.repo.loadWrongQuestions(), hasLength(2));
    });
  });

  group('每日进度、目标与统计', () {
    test('每日目标默认值与保存/读取', () async {
      final _Env env = await _setup();
      expect(await env.service.loadGoals(), const DailyGoals());
      const DailyGoals custom = DailyGoals(newWords: 15, reviewWords: 30, lessons: 3);
      await env.service.saveGoals(custom);
      expect(await env.service.loadGoals(), custom);
      final raw = await env.repo.readValue(PracticeService.goalsKey);
      expect(raw, contains('"newWords":15'));
    });

    test('loadDailyProgress：今日新学词/复习词去重计数 + 今日完成课数', () async {
      final _Env env = await _setup();
      final DateTime now = DateTime.now();
      final DateTime yesterday = now.subtract(const Duration(days: 1));
      final DateTime todayStart = DateTime(now.year, now.month, now.day);

      Future<void> attempt(String refType, String refKey, DateTime at) {
        return env.repo.recordAttempt(
          PracticeAttemptRecord(
            kind: 'meaningChoice',
            refType: refType,
            refKey: refKey,
            isCorrect: true,
            score: 1,
            userAnswer: 'x',
            createdAt: at,
            durationMs: 100,
          ),
        );
      }

      await attempt('word', '1', now);
      await attempt('word', '1', now); // 同一词重复作答只算 1 个新学词
      await attempt('word', '2', now);
      await attempt('review', '1', now);
      await attempt('wrong', '1', now); // 错题重练不计入新学/复习词
      await attempt('word', '9', yesterday); // 昨天的不算

      Future<void> progress(int bookId, int lessonId, bool completed, DateTime? at) {
        return env.f.db
            .into(env.f.db.studyProgress)
            .insertOnConflictUpdate(
              _progressCompanion(bookId, lessonId, completed, at),
            );
      }

      await progress(1, 1, true, now);
      await progress(1, 2, false, now);
      await progress(2, 1, true, yesterday);

      final p = await env.repo.loadDailyProgress(now);
      expect(p.day, todayStart);
      expect(p.newWords, 2);
      expect(p.reviewWords, 1);
      expect(p.lessonsCompleted, 1);
    });

    test('loadStats：答题/正确率/已学词/复习/错题/7 天趋势/分册进度/最近练习', () async {
      final _Env env = await _setup();
      final DateTime now = DateTime.now();
      final DateTime yesterday = now.subtract(const Duration(days: 1));

      Future<void> attempt({
        required String refType,
        required String refKey,
        required bool correct,
        required DateTime at,
        String kind = 'meaningChoice',
      }) {
        return env.repo.recordAttempt(
          PracticeAttemptRecord(
            kind: kind,
            refType: refType,
            refKey: refKey,
            isCorrect: correct,
            score: correct ? 1 : 0,
            userAnswer: 'x',
            createdAt: at,
            durationMs: 100,
          ),
        );
      }

      await attempt(refType: 'word', refKey: '1', correct: true, at: now);
      await attempt(refType: 'word', refKey: '1', correct: false, at: now);
      await attempt(
        refType: 'sentence',
        refKey: '2',
        correct: true,
        at: now,
        kind: 'listeningChoice',
      );
      await attempt(refType: 'word', refKey: '2', correct: true, at: yesterday);

      await env.repo.saveWordReview(
        env.f.word('handbag'),
        Sm2State(ease: 2.5, intervalDays: 1, reps: 1, dueAt: now.subtract(const Duration(hours: 1)), lastGrade: 4),
        4,
      );
      await env.repo.saveWordReview(
        env.f.word('excuse'),
        Sm2State(ease: 2.5, intervalDays: 1, reps: 1, dueAt: now.add(const Duration(days: 2)), lastGrade: 4),
        4,
      );
      await env.repo.addWrongQuestion(
        kind: 'cloze',
        refType: 'word',
        refKey: '1',
        payloadJson: 'not-json',
        now: now,
      );
      await env.repo.addWrongQuestion(
        kind: 'cloze',
        refType: 'word',
        refKey: '2',
        payloadJson: 'not-json',
        now: now,
      );
      final firstWrong = (await env.repo.loadWrongQuestions()).first;
      await env.repo.resolveWrongById(firstWrong.id, now);

      await env.f.db
          .into(env.f.db.studyProgress)
          .insertOnConflictUpdate(
            _progressCompanion(1, 1, true, now),
          );

      // 一个已完成的会话 + 一个未完成的会话
      final int sid = await env.repo.createSession(
        type: 'lesson',
        startedAt: now,
        total: 2,
      );
      await env.repo.finishSession(
        sid,
        finishedAt: now,
        total: 2,
        correct: 1,
        score: 0.5,
      );
      await env.repo.createSession(type: 'review', startedAt: now, total: 3);

      final stats = await env.repo.loadStats(now);
      expect(stats.totalAttempts, 4);
      expect(stats.correctAttempts, 3);
      expect(stats.accuracy, closeTo(0.75, 1e-9));
      expect(stats.wordsLearned, 2); // 正确作答过的 distinct word refKey（含昨天）
      expect(stats.wordsTracked, 2);
      expect(stats.wordsDue, 1);
      expect(stats.wrongUnresolved, 1);
      expect(stats.sessionsTotal, 2);
      expect(stats.sessionsFinished, 1);
      expect(stats.last7Days, hasLength(7));
      expect(stats.last7Days.last.attempts, 3);
      expect(stats.last7Days.last.correct, 2);
      expect(stats.last7Days[5].attempts, 1);
      expect(stats.books.map((b) => b.bookId).toList(), <int>[1, 2]);
      expect(stats.books.first.name, '新概念英语第1册');
      expect(stats.books.first.totalLessons, 2);
      expect(stats.books.first.completedLessons, 1);
      expect(stats.recentSessions, hasLength(2));
      expect(stats.recentSessions.first.id, sid + 1);
      expect(stats.recentSessions.last.finishedAt, isNotNull);
    });
  });
}

db.StudyProgressCompanion _progressCompanion(
  int bookId,
  int lessonId,
  bool completed,
  DateTime? at,
) {
  return db.StudyProgressCompanion.insert(
    bookId: bookId,
    lessonId: lessonId,
    completed: Value<bool>(completed),
    lastStudiedAt: Value<DateTime?>(at),
  );
}
