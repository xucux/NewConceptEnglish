import 'package:english_learn/features/practice/domain/practice_grader.dart';
import 'package:english_learn/features/practice/domain/practice_question.dart';
import 'package:english_learn/features/practice/domain/practice_session.dart';
import 'package:english_learn/features/practice/domain/practice_stats.dart';
import 'package:english_learn/features/practice/domain/sm2.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SM-2', () {
    final DateTime now = DateTime(2026, 12, 29, 10);

    test('连续答对：interval 1 → 6 → round(6*ease)，reps 递增', () {
      final Sm2State s1 = Sm2.review(
        ease: 2.5,
        intervalDays: 0,
        reps: 0,
        lapses: 0,
        quality: 4,
        now: now,
      );
      expect(s1.reps, 1);
      expect(s1.intervalDays, 1);
      expect(s1.ease, closeTo(2.5, 1e-9));
      expect(s1.dueAt, now.add(const Duration(days: 1)));

      final Sm2State s2 = Sm2.review(
        ease: s1.ease,
        intervalDays: s1.intervalDays,
        reps: s1.reps,
        lapses: s1.lapses,
        quality: 4,
        now: now,
      );
      expect(s2.reps, 2);
      expect(s2.intervalDays, 6);

      final Sm2State s3 = Sm2.review(
        ease: s2.ease,
        intervalDays: s2.intervalDays,
        reps: s2.reps,
        lapses: s2.lapses,
        quality: 4,
        now: now,
      );
      expect(s3.reps, 3);
      expect(s3.intervalDays, 15); // round(6 * 2.5)
    });

    test('答错（quality<3）：lapses+1、reps 归零、interval=1、ease 下降', () {
      final Sm2State s = Sm2.review(
        ease: 2.5,
        intervalDays: 15,
        reps: 4,
        lapses: 1,
        quality: 1,
        now: now,
      );
      expect(s.reps, 0);
      expect(s.lapses, 2);
      expect(s.intervalDays, 1);
      expect(s.ease, closeTo(2.5 - 0.54, 1e-9));
      expect(s.lastGrade, 1);
      expect(s.dueAt, now.add(const Duration(days: 1)));
    });

    test('ease 夹逼在 [1.3, 2.8]', () {
      Sm2State low = const Sm2State(ease: 1.4);
      for (int i = 0; i < 5; i++) {
        low = Sm2.review(
          ease: low.ease,
          intervalDays: low.intervalDays,
          reps: low.reps,
          lapses: low.lapses,
          quality: 0,
          now: now,
        );
      }
      expect(low.ease, 1.3);

      Sm2State high = const Sm2State(ease: 2.7);
      for (int i = 0; i < 5; i++) {
        high = Sm2.review(
          ease: high.ease,
          intervalDays: high.intervalDays,
          reps: high.reps,
          lapses: high.lapses,
          quality: 5,
          now: now,
        );
      }
      expect(high.ease, 2.8);
    });

    test('qualityFromResult：错=1，有提示/部分正确=3，一次答对=4', () {
      expect(
        Sm2.qualityFromResult(isCorrect: false, score: 0, usedHint: false),
        1,
      );
      expect(
        Sm2.qualityFromResult(isCorrect: true, score: 0.8, usedHint: false),
        3,
      );
      expect(
        Sm2.qualityFromResult(isCorrect: true, score: 1, usedHint: true),
        3,
      );
      expect(
        Sm2.qualityFromResult(isCorrect: true, score: 1, usedHint: false),
        4,
      );
    });
  });

  group('判分工具', () {
    const PracticeQuestion spellingQ = PracticeQuestion(
      id: 'spelling:1',
      type: QuestionType.spelling,
      bookId: 1,
      lessonId: 1,
      refType: 'word',
      refKey: '1',
      prompt: '手提包',
      answer: 'handbag',
      acceptedAnswers: <String>['handbag'],
    );

    test('文本答案归一：大小写/首尾空白/多余空格', () {
      expect(PracticeGrader.checkTextAnswer(spellingQ, ' Handbag '), isTrue);
      expect(PracticeGrader.checkTextAnswer(spellingQ, 'HANDbag'), isTrue);
      expect(PracticeGrader.checkTextAnswer(spellingQ, 'hand bag'), isFalse);
      expect(PracticeGrader.checkTextAnswer(spellingQ, ''), isFalse);
      expect(PracticeGrader.normalizeInput('  Hello   World  '), 'hello world');
    });

    test('听写按词判分：LCS / 目标词数（忽略大小写与标点）', () {
      const String target = 'Thank you very much.';
      expect(PracticeGrader.dictationScore('thank you very much', target), 1);
      expect(
        PracticeGrader.dictationScore('Thank you', target),
        closeTo(0.5, 1e-9),
      );
      expect(PracticeGrader.dictationScore('', target), 0);
      expect(
        PracticeGrader.dictationScore('Thank you very much.', target),
        1,
      );
      // 4/5 = 0.8 < 0.85；5/6 ≈ 0.833
      expect(
        PracticeGrader.isDictationCorrect(
          PracticeGrader.dictationScore('Thank you very much today', target),
        ),
        isFalse,
      );
      expect(
        PracticeGrader.isDictationCorrect(
          PracticeGrader.dictationScore(
            'Thank you very much.',
            'Thank you very much today.',
          ),
        ),
        isFalse,
      );
      expect(
        PracticeGrader.isDictationCorrect(
          PracticeGrader.dictationScore(
            'Thank you very much today now',
            'Thank you very much today now go home',
          ),
        ),
        isFalse, // 6/8 = 0.75
      );
      expect(
        PracticeGrader.isDictationCorrect(
          PracticeGrader.dictationScore(
            'Thank you very much today now go',
            'Thank you very much today now go home',
          ),
        ),
        isTrue, // 7/8 = 0.875
      );
    });

    test('句子排序：忽略大小写与首尾标点，顺序必须一致', () {
      expect(
        PracticeGrader.orderMatches(
          <String>['Thank', 'you', 'very', 'much.'],
          <String>['thank', 'you', 'very', 'much'],
        ),
        isTrue,
      );
      expect(
        PracticeGrader.orderMatches(
          <String>['you', 'Thank', 'very', 'much'],
          <String>['Thank', 'you', 'very', 'much'],
        ),
        isFalse,
      );
      expect(
        PracticeGrader.orderMatches(
          <String>['Thank', 'you'],
          <String>['Thank', 'you', 'very', 'much'],
        ),
        isFalse,
      );
    });

    test('中英互译配对计分：错误配对扣分，全对才正确', () {
      expect(PracticeGrader.translationScore(4, 0), 1);
      expect(PracticeGrader.translationScore(4, 1), 0.75);
      expect(PracticeGrader.translationScore(4, 5), 0);
      expect(PracticeGrader.translationScore(0, 0), 0);
      expect(PracticeGrader.translationCorrect(0), isTrue);
      expect(PracticeGrader.translationCorrect(1), isFalse);
    });
  });

  group('JSON 序列化往返', () {
    test('PracticeQuestion 各题型字段往返', () {
      final PracticeQuestion listening = const PracticeQuestion(
        id: 'listening:2',
        type: QuestionType.listeningChoice,
        bookId: 1,
        lessonId: 3,
        refType: 'sentence',
        refKey: '2',
        prompt: '听音频，选出你听到的句子',
        options: <String>['A sentence.', 'B sentence.', 'C sentence.'],
        correctIndex: 1,
        answer: 'B sentence.',
        audio: PracticeAudio(
          bookId: 1,
          lessonId: 3,
          usAudio: 'audio/us/l003.mp3',
          startMs: 2600,
          endMs: 5600,
        ),
        explanation: '中文译文',
      );
      final PracticeQuestion back = PracticeQuestion.fromJson(listening.toJson());
      expect(back.id, listening.id);
      expect(back.type, QuestionType.listeningChoice);
      expect(back.options, listening.options);
      expect(back.correctIndex, 1);
      expect(back.audio!.usAudio, 'audio/us/l003.mp3');
      expect(back.audio!.startMs, 2600);
      expect(back.correctAnswerText, 'B sentence.');

      final PracticeQuestion match = const PracticeQuestion(
        id: 'match:3',
        type: QuestionType.translationMatch,
        bookId: 1,
        lessonId: 3,
        refType: 'sentence',
        refKey: 'lesson-3',
        prompt: '把英文句子与中文译文配对',
        pairs: <TranslationPair>[
          TranslationPair(en: 'Hello.', cn: '你好。'),
          TranslationPair(en: 'Bye.', cn: '再见。'),
        ],
      );
      final PracticeQuestion matchBack = PracticeQuestion.fromJson(match.toJson());
      expect(matchBack.pairs, hasLength(2));
      expect(matchBack.pairs.last.cn, '再见。');
      expect(matchBack.correctAnswerText, contains('Hello.'));

      final PracticeQuestion order = const PracticeQuestion(
        id: 'order:4',
        type: QuestionType.sentenceOrder,
        bookId: 1,
        lessonId: 1,
        refType: 'sentence',
        refKey: '4',
        prompt: '把下列单词排成正确的句子',
        answerTokens: <String>['Thank', 'you', 'very', 'much.'],
        tokenPool: <String>['very', 'Thank', 'much.', 'you'],
      );
      final PracticeQuestion orderBack = PracticeQuestion.fromJson(order.toJson());
      expect(orderBack.answerTokens, order.answerTokens);
      expect(orderBack.tokenPool, order.tokenPool);
      expect(orderBack.correctAnswerText, 'Thank you very much.');
    });

    test('PracticeQuestion.tryFromJson 拒绝非法/缺字段数据', () {
      expect(PracticeQuestion.tryFromJson(null), isNull);
      expect(PracticeQuestion.tryFromJson(<String, dynamic>{}), isNull);
      expect(
        PracticeQuestion.tryFromJson(<String, dynamic>{
          'id': 'x',
          'type': 'unknown',
          'bookId': 1,
          'lessonId': 1,
          'refType': 'word',
          'refKey': '1',
          'prompt': 'p',
        }),
        isNull,
      );
      expect(
        PracticeQuestion.tryFromJson(<String, dynamic>{
          'id': 'x',
          'type': 'listeningChoice',
          'bookId': 1,
          'lessonId': 1,
          'refType': 'sentence',
          'refKey': '1',
          'prompt': 'p',
        }),
        isNull, // 选择题缺 correctIndex
      );
      expect(
        PracticeQuestion.tryFromJson(<String, dynamic>{
          'id': 'x',
          'type': 'translationMatch',
          'bookId': 1,
          'lessonId': 1,
          'refType': 'sentence',
          'refKey': 'l1',
          'prompt': 'p',
          'pairs': <Map<String, String>>[
            <String, String>{'en': 'a', 'cn': '呀'},
          ],
        }),
        isNull, // 配对少于 2 对
      );
    });

    test('PracticeSessionState 往返、作答推进与 JSON 恢复', () {
      const PracticeQuestion q1 = PracticeQuestion(
        id: 'meaning:1',
        type: QuestionType.meaningChoice,
        bookId: 1,
        lessonId: 1,
        refType: 'word',
        refKey: '1',
        prompt: 'handbag',
        options: <String>['手提包', '雨伞'],
        correctIndex: 0,
        answer: '手提包',
      );
      const PracticeQuestion q2 = PracticeQuestion(
        id: 'spelling:1',
        type: QuestionType.spelling,
        bookId: 1,
        lessonId: 1,
        refType: 'word',
        refKey: '1',
        prompt: '手提包',
        answer: 'handbag',
        acceptedAnswers: <String>['handbag'],
      );
      final PracticeSessionState state = PracticeSessionState(
        id: 7,
        type: PracticeSessionType.lesson,
        title: '第1&2课 Excuse Me!',
        originRoute: '/practice',
        bookId: 1,
        lessonId: 1,
        questions: const <PracticeQuestion>[q1, q2],
        startedAt: DateTime(2026, 12, 29, 10),
      );
      expect(state.currentQuestion!.id, 'meaning:1');
      expect(state.isCompleted, isFalse);

      final PracticeSessionState after1 = state.withAnswer(
        const PracticeAnswerRecord(
          questionId: 'meaning:1',
          userAnswer: '手提包',
          isCorrect: true,
          score: 1,
          durationMs: 1200,
        ),
      );
      expect(after1.currentQuestion!.id, 'spelling:1');
      expect(after1.correctCount, 1);
      expect(after1.accuracy, 1);

      final PracticeSessionState restored = PracticeSessionState.tryFromJson(
        after1.toJson(),
      )!;
      expect(restored.id, 7);
      expect(restored.type, PracticeSessionType.lesson);
      expect(restored.questions, hasLength(2));
      expect(restored.answers, hasLength(1));
      expect(restored.answers.single.isCorrect, isTrue);
      expect(restored.currentQuestion!.id, 'spelling:1');
      expect(
        restored.withAnswer(
          const PracticeAnswerRecord(
            questionId: 'spelling:1',
            userAnswer: 'handbag',
            isCorrect: false,
            score: 0,
            durationMs: 800,
          ),
        ).isCompleted,
        isTrue,
      );
    });

    test('PracticeSessionResult 往返', () {
      final PracticeSessionResult result = PracticeSessionResult(
        sessionId: 7,
        type: PracticeSessionType.drill,
        title: '词义选择 · 第1&2课',
        originRoute: '/lesson/1/1',
        bookId: 1,
        lessonId: 1,
        drillType: QuestionType.meaningChoice,
        total: 5,
        correct: 4,
        score: 0.8,
        durationMs: 65000,
        completedAt: DateTime(2026, 12, 29, 10, 5),
        wrongItems: const <PracticeWrongItem>[
          PracticeWrongItem(
            questionId: 'meaning:1',
            type: QuestionType.meaningChoice,
            prompt: 'handbag',
            userAnswer: '雨伞',
            correctAnswer: '手提包',
          ),
        ],
      );
      final PracticeSessionResult back =
          PracticeSessionResult.tryFromJson(result.toJson())!;
      expect(back.sessionId, 7);
      expect(back.accuracyPercent, 80);
      expect(back.drillType, QuestionType.meaningChoice);
      expect(back.wrongItems.single.correctAnswer, '手提包');
      expect(back.originRoute, '/lesson/1/1');
    });

    test('DailyGoals 默认值与脏数据回退', () {
      const DailyGoals defaults = DailyGoals();
      expect(defaults.newWords, 10);
      expect(defaults.reviewWords, 20);
      expect(defaults.lessons, 2);
      expect(DailyGoals.fromJson(null), defaults);
      expect(DailyGoals.fromJson(<String, dynamic>{'newWords': 15}), const DailyGoals(newWords: 15));
      expect(
        DailyGoals.fromJson(<String, dynamic>{
          'newWords': 0,
          'reviewWords': 'bad',
          'lessons': -3,
        }),
        defaults,
      );
    });
  });
}
