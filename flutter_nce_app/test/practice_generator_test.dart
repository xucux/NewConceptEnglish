import 'dart:math';

import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:english_learn/features/practice/domain/practice_generator.dart';
import 'package:english_learn/features/practice/domain/practice_question.dart';
import 'package:english_learn/features/practice/domain/practice_source.dart';
import 'package:flutter_test/flutter_test.dart';

List<Sentence> _sentences() => const <Sentence>[
  Sentence(seq: 1, kind: 'title', en: 'Lesson 1', cn: '第1课', startMs: 0, endMs: 500),
  Sentence(seq: 2, en: 'Excuse me!', cn: '打扰一下！', startMs: 600, endMs: 1600),
  Sentence(seq: 3, en: 'Is this your handbag?', cn: '这是你的手提包吗？', startMs: 1600, endMs: 2600),
  Sentence(seq: 4, en: 'My coat and my umbrella, please.', cn: '请拿我的外套和雨伞。', startMs: 2600, endMs: 3800),
  Sentence(seq: 5, en: 'Thank you very much.', cn: '非常感谢。', startMs: 3800, endMs: 4800),
  Sentence(seq: 6, en: 'I went to the theatre last week.', cn: '上周我去剧院看戏了。', startMs: 4800, endMs: 6000),
];

PracticeWordData _w(
  int id,
  String word,
  String meaning, {
  String? pos,
  String? exampleEn,
  String? exampleCn,
  int? exampleSeq,
  List<String> forms = const <String>[],
  String? phonetic = '/test/',
}) {
  return PracticeWordData(
    id: id,
    bookId: 1,
    lessonId: 1,
    word: word,
    lemma: word,
    meaningCn: meaning,
    phoneticUs: phonetic,
    phoneticUk: phonetic,
    pos: pos ?? 'n.',
    exampleEn: exampleEn,
    exampleCn: exampleCn,
    exampleRefSeq: exampleSeq,
    forms: forms,
  );
}

PracticeLessonSource _source({List<PracticeWordData>? words, String usAudio = 'audio/us/l001.mp3', List<Sentence>? sentences}) {
  final List<PracticeWordData> lessonWords = words ?? _words();
  return PracticeLessonSource(
    bookId: 1,
    lessonId: 1,
    title: 'Excuse Me!',
    indexText: '1&2',
    usAudio: usAudio,
    sentences: sentences ?? _sentences(),
    words: lessonWords,
    wordPool: <PracticeWordData>[
      ...lessonWords,
      _w(101, 'book', '书'),
      _w(102, 'ticket', '票；券'),
      _w(103, 'student', '学生'),
      _w(104, 'teacher', '教师'),
      _w(105, 'sorry', '难过的；抱歉的'),
      _w(106, 'nice', '美好的'),
      _w(107, 'pen', '钢笔'),
    ],
  );
}

List<PracticeWordData> _words() => <PracticeWordData>[
  _w(1, 'handbag', '手提包', exampleEn: 'Is this your handbag?', exampleCn: '这是你的手提包吗？', exampleSeq: 3, forms: <String>['handbags'], phonetic: '/ˈhændbæg/'),
  _w(2, 'excuse', '原谅；劳驾', pos: 'v.', exampleEn: 'Excuse me!', exampleCn: '打扰一下！', exampleSeq: 2, forms: <String>['excused'], phonetic: '/ikˈskjuːz/'),
  _w(3, 'coat', '外套', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4, forms: <String>['coats']),
  _w(4, 'umbrella', '雨伞', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4, forms: <String>['umbrellas']),
  _w(5, 'thank', '感谢', pos: 'v.', exampleEn: 'Thank you very much.', exampleCn: '非常感谢。', exampleSeq: 5, forms: <String>['thanks', 'thanked']),
  _w(6, 'go', '去', pos: 'v.', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6, forms: <String>['went', 'goes', 'gone']),
  _w(7, 'theatre', '剧院', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6, forms: <String>['theatres']),
  _w(8, 'week', '周；星期', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6, forms: <String>['weeks']),
  _w(9, 'very', '非常', pos: 'adv.', exampleEn: 'Thank you very much.', exampleCn: '非常感谢。', exampleSeq: 5),
  _w(10, 'please', '请', pos: 'adv.', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4),
];

void main() {
  group('默认混合练习', () {
    test('配比 4 词义 + 3 填空 + 2 听音 + 1 排序 = 10 题', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(42));
      final List<PracticeQuestion> qs = gen.generateLessonMixed(_source());
      expect(qs, hasLength(10));
      int count(QuestionType t) => qs.where((PracticeQuestion q) => q.type == t).length;
      expect(count(QuestionType.meaningChoice), 4);
      expect(count(QuestionType.cloze), 3);
      expect(count(QuestionType.listeningChoice), 2);
      expect(count(QuestionType.sentenceOrder), 1);
      expect(qs.map((PracticeQuestion q) => q.id).toSet(), hasLength(10));
    });

    test('词义选择：4 选 1，选项不重复且正确项匹配；含音标/词性子提示', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(7));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.meaningChoice,
        _source(),
        count: 5,
      );
      expect(qs, hasLength(5));
      for (final PracticeQuestion q in qs) {
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4));
        expect(q.options[q.correctIndex!], q.answer);
        expect(q.options.where((String o) => o == q.answer), hasLength(1));
        expect(q.prompt, isNotEmpty);
        expect(q.subPrompt, isNotNull);
        expect(q.subPrompt!, contains('/'));
        expect(q.refType, 'word');
      }
    });

    test('单词拼写：首字母提示数据与可接受答案', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(1));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.spelling,
        _source(),
        count: 5,
      );
      expect(qs, hasLength(5));
      for (final PracticeQuestion q in qs) {
        expect(q.answer, isNotEmpty);
        expect(q.acceptedAnswers, contains(q.answer.toLowerCase()));
        expect(q.prompt, isNotEmpty);
        expect(q.explanation, isNotNull);
      }
    });

    test('句子填空：挖空原文句、保留词形（go → went）、提示中文释义', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(1));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.cloze,
        _source(),
        count: 8,
      );
      expect(qs.length, greaterThanOrEqualTo(5));
      for (final PracticeQuestion q in qs) {
        expect(q.prompt, contains('_____'));
        expect(q.subPrompt, isNotEmpty);
        expect(q.answer, isNotEmpty);
        expect(q.acceptedAnswers, contains(q.answer.toLowerCase()));
        expect(q.refType, 'word');
      }
      final PracticeQuestion goQ = qs.firstWhere((PracticeQuestion q) => q.refKey == '6');
      expect(goQ.prompt, 'I _____ to the theatre last week.');
      expect(goQ.answer, 'went');
      expect(goQ.subPrompt, '去');
      // week 后的句号保留
      final PracticeQuestion weekQ = qs.firstWhere((PracticeQuestion q) => q.refKey == '8');
      expect(weekQ.prompt, 'I went to the theatre last _____.');
      expect(weekQ.answer, 'week');
    });

    test('听音选句：音频片段与本课句子对应、选项含正确句', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(2));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.listeningChoice,
        _source(),
        count: 2,
      );
      expect(qs, hasLength(2));
      for (final PracticeQuestion q in qs) {
        expect(q.options.length, greaterThanOrEqualTo(2));
        expect(q.options[q.correctIndex!], q.answer);
        expect(q.audio, isNotNull);
        expect(q.audio!.usAudio, 'audio/us/l001.mp3');
        expect(q.audio!.bookId, 1);
        expect(q.audio!.lessonId, 1);
        expect(q.audio!.endMs, greaterThan(q.audio!.startMs));
        expect(q.options, isNot(contains('Lesson 1')));
      }
    });

    test('句子排序：打乱顺序不等于原序，词块多重集与原句一致', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(3));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.sentenceOrder,
        _source(),
        count: 3,
      );
      expect(qs, hasLength(3));
      for (final PracticeQuestion q in qs) {
        expect(q.tokenPool, isNot(equals(q.answerTokens)));
        expect(q.tokenPool.toSet(), q.answerTokens.toSet());
        expect(q.tokenPool.length, q.answerTokens.length);
        expect(q.answer, q.answerTokens.join(' '));
        expect(q.subPrompt, isNotNull);
      }
    });

    test('句子听写：音频 + 原文 + 解析参考译文', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(4));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.dictation,
        _source(),
        count: 2,
      );
      expect(qs, hasLength(2));
      for (final PracticeQuestion q in qs) {
        expect(q.answer, isNotEmpty);
        expect(q.audio, isNotNull);
        expect(q.explanation, contains('参考原文：'));
        expect(q.refType, 'sentence');
      }
    });

    test('中英互译配对：4 对句子、中英一一对应', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(5));
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.translationMatch,
        _source(),
        count: 5,
      );
      expect(qs, hasLength(1));
      final PracticeQuestion q = qs.single;
      expect(q.pairs, hasLength(4));
      expect(q.pairs.map((TranslationPair p) => p.en).toSet(), hasLength(4));
      expect(q.pairs.map((TranslationPair p) => p.cn).toSet(), hasLength(4));
      expect(q.pairs.every((TranslationPair p) => p.en.isNotEmpty && p.cn.isNotEmpty), isTrue);
      expect(q.correctAnswerText, contains('↔'));
    });

    test('同种子结果确定一致', () {
      final PracticeGenerator a = PracticeGenerator(random: Random(99));
      final PracticeGenerator b = PracticeGenerator(random: Random(99));
      final List<PracticeQuestion> qa = a.generateLessonMixed(_source());
      final List<PracticeQuestion> qb = b.generateLessonMixed(_source());
      expect(
        qa.map((PracticeQuestion q) => '${q.id}|${q.prompt}|${q.options.join(",")}').toList(),
        qb.map((PracticeQuestion q) => '${q.id}|${q.prompt}|${q.options.join(",")}').toList(),
      );
    });
  });

  group('边界与复习', () {
    test('无词表课文：混合练习退化为听音 + 排序', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(8));
      final PracticeLessonSource src = _source(words: const <PracticeWordData>[]);
      final List<PracticeQuestion> qs = gen.generateLessonMixed(src);
      expect(qs.map((PracticeQuestion q) => q.type).toSet(), <QuestionType>{
        QuestionType.listeningChoice,
        QuestionType.sentenceOrder,
      });
      expect(qs.where((PracticeQuestion q) => q.type == QuestionType.listeningChoice), hasLength(2));
      expect(qs.where((PracticeQuestion q) => q.type == QuestionType.sentenceOrder), hasLength(1));
      expect(
        gen.generateByType(QuestionType.meaningChoice, src),
        isEmpty,
      );
    });

    test('无音频时不出听音/听写题', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(9));
      final PracticeLessonSource src = _source(usAudio: '');
      expect(gen.generateByType(QuestionType.listeningChoice, src), isEmpty);
      expect(gen.generateByType(QuestionType.dictation, src), isEmpty);
      final List<PracticeQuestion> mixed = gen.generateLessonMixed(src);
      expect(
        mixed.where((PracticeQuestion q) => q.type == QuestionType.listeningChoice),
        isEmpty,
      );
    });

    test('例句不含目标词的词不会进入填空题', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(10));
      final List<PracticeWordData> small = <PracticeWordData>[
        _w(1, 'apple', '苹果', exampleEn: 'No match in this sentence.', exampleSeq: 1),
        _w(2, 'banana', '香蕉', exampleEn: 'I like banana.', exampleSeq: 2, forms: <String>['bananas']),
      ];
      final PracticeLessonSource src = PracticeLessonSource(
        bookId: 1,
        lessonId: 1,
        title: 'T',
        indexText: '1',
        usAudio: 'audio/us/l001.mp3',
        sentences: _sentences(),
        words: small,
        wordPool: small,
      );
      final List<PracticeQuestion> qs = gen.generateByType(
        QuestionType.cloze,
        src,
        count: 5,
      );
      expect(qs.map((PracticeQuestion q) => q.refKey).toList(), <String>['2']);
      // 词池过小（仅 2 个释义）不足以出 4 选 1 词义题的干扰项时，仍可出 2 选 1
      final List<PracticeQuestion> meaning = gen.generateByType(
        QuestionType.meaningChoice,
        src,
        count: 5,
      );
      expect(meaning.length, lessThanOrEqualTo(2));
      if (meaning.isNotEmpty) {
        expect(meaning.first.options.length, 2);
      }
    });

    test('今日复习：到期词交替出词义/拼写，干扰项来自全库词池', () {
      final PracticeGenerator gen = PracticeGenerator(random: Random(11));
      final List<PracticeWordData> all = <PracticeWordData>[
        ..._words(),
        _w(101, 'book', '书'),
        _w(102, 'ticket', '票；券'),
        _w(103, 'student', '学生'),
        _w(104, 'teacher', '教师'),
      ];
      final List<PracticeQuestion> qs = gen.generateReview(
        <PracticeWordData>[_words()[0], _words()[1], _words()[2]],
        all,
        count: 6,
      );
      // 每个到期词 1 题（3 个词 → 3 题），词义/拼写交替
      expect(qs, hasLength(3));
      expect(
        qs.map((PracticeQuestion q) => q.type).toList(),
        <QuestionType>[
          QuestionType.meaningChoice,
          QuestionType.spelling,
          QuestionType.meaningChoice,
        ],
      );
      expect(
        qs.map((PracticeQuestion q) => q.refKey).toSet(),
        <String>{'1', '2', '3'},
      );
      for (final PracticeQuestion q in qs.where((PracticeQuestion q) => q.type == QuestionType.meaningChoice)) {
        expect(q.options, hasLength(4));
      }
      // 无到期词 → 空列表
      expect(gen.generateReview(const <PracticeWordData>[], all), isEmpty);
    });
  });
}
