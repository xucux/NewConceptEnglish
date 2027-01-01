import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../lesson/domain/sentence.dart';
import 'practice_question.dart';
import 'practice_source.dart';

/// 题型生成器：全部离线、确定性（注入 Random 后同种子结果一致）。
///
/// 默认本课混合练习配比（计划 §6.3）：词义 4 + 填空 3 + 听音 2 + 排序 1 = 10 题；
/// 7 类题型也都可通过 [generateByType] 单独出专项练习。
class PracticeGenerator {
  PracticeGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  static final RegExp _wordTokenRe = RegExp(r"[A-Za-z]+(?:'[A-Za-z]+)?");

  // ---------------------------------------------------------------------------
  // 入口
  // ---------------------------------------------------------------------------

  List<PracticeQuestion> generateLessonMixed(
    PracticeLessonSource source, {
    int meaning = 4,
    int cloze = 3,
    int listening = 2,
    int order = 1,
  }) {
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    final List<PracticeQuestion> meanings = _meaningQuestions(
      source,
      meaning,
    );
    out.addAll(meanings);
    final Set<int> usedWordIds = <int>{
      for (final PracticeQuestion q in meanings)
        if (int.tryParse(q.refKey) case final int id) id,
    };
    out.addAll(_clozeQuestions(source, cloze, excludeIds: usedWordIds));
    out.addAll(_listeningQuestions(source, listening));
    out.addAll(_orderQuestions(source, order));
    return out;
  }

  List<PracticeQuestion> generateByType(
    QuestionType type,
    PracticeLessonSource source, {
    int count = 5,
  }) {
    switch (type) {
      case QuestionType.meaningChoice:
        return _meaningQuestions(source, count);
      case QuestionType.spelling:
        return _spellingQuestions(source, count);
      case QuestionType.cloze:
        return _clozeQuestions(source, count);
      case QuestionType.listeningChoice:
        return _listeningQuestions(source, count);
      case QuestionType.sentenceOrder:
        return _orderQuestions(source, count);
      case QuestionType.dictation:
        return _dictationQuestions(source, count);
      case QuestionType.translationMatch:
        return _translationQuestions(source);
    }
  }

  /// 今日复习：到期词交替出「词义选择 / 单词拼写」（每个到期词 1 题，最多 [count] 题）。
  List<PracticeQuestion> generateReview(
    List<PracticeWordData> dueWords,
    List<PracticeWordData> pool, {
    int count = 10,
  }) {
    final List<PracticeWordData> due = <PracticeWordData>[];
    final Set<int> seen = <int>{};
    for (final PracticeWordData w in dueWords) {
      if (w.meaningCn.trim().isEmpty) continue;
      if (seen.add(w.id)) due.add(w);
    }
    if (due.isEmpty || count <= 0) return <PracticeQuestion>[];

    final Map<int, PracticeWordData> poolMap = <int, PracticeWordData>{
      for (final PracticeWordData w in pool) w.id: w,
      for (final PracticeWordData w in due) w.id: w,
    };
    final PracticeLessonSource source = PracticeLessonSource(
      bookId: due.first.bookId,
      lessonId: due.first.lessonId,
      title: '',
      indexText: '',
      usAudio: '',
      sentences: const <Sentence>[],
      words: due,
      wordPool: poolMap.values.toList(),
    );
    final List<PracticeWordData> mergedPool = _mergedPool(source);
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (int i = 0; i < due.length && out.length < count; i++) {
      final PracticeWordData w = due[i];
      final PracticeQuestion? q = i.isEven
          ? _meaningQuestionFor(source, w, mergedPool)
          : _spellingQuestionFor(source, w);
      if (q != null) out.add(q);
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // 各题型生成
  // ---------------------------------------------------------------------------

  List<PracticeWordData> _usableWords(PracticeLessonSource source) {
    final List<PracticeWordData> out = <PracticeWordData>[];
    final Set<int> seen = <int>{};
    for (final PracticeWordData w in source.words) {
      if (w.meaningCn.trim().isEmpty) continue;
      if (w.lemma.trim().isEmpty && w.word.trim().isEmpty) continue;
      if (seen.add(w.id)) out.add(w);
    }
    return out;
  }

  List<PracticeWordData> _orderedWords(
    PracticeLessonSource source,
    Set<int> excludeIds,
  ) {
    final List<PracticeWordData> all = _usableWords(source);
    final List<PracticeWordData> filtered = excludeIds.isEmpty
        ? all
        : all.where((PracticeWordData w) => !excludeIds.contains(w.id)).toList();
    final List<PracticeWordData> chosen = filtered.isNotEmpty ? filtered : all;
    return List<PracticeWordData>.from(chosen)..shuffle(_random);
  }

  List<String> _pickDistractorMeanings(
    PracticeWordData target,
    List<PracticeWordData> pool,
    int maxCount,
  ) {
    final Set<String> seen = <String>{target.meaningCn.trim()};
    final List<String> candidates = <String>[];
    for (final PracticeWordData w in pool) {
      if (w.id == target.id) continue;
      final String m = w.meaningCn.trim();
      if (m.isEmpty || !seen.add(m)) continue;
      candidates.add(m);
    }
    candidates.shuffle(_random);
    return candidates.take(maxCount).toList();
  }

  List<PracticeWordData> _mergedPool(PracticeLessonSource source) {
    final Map<int, PracticeWordData> map = <int, PracticeWordData>{
      for (final PracticeWordData w in source.wordPool) w.id: w,
      for (final PracticeWordData w in source.words) w.id: w,
    };
    return map.values.toList();
  }

  String? _subPromptFor(PracticeWordData w) {
    final List<String> parts = <String>[
      if ((w.phonetic ?? '').isNotEmpty) w.phonetic!,
      if ((w.pos ?? '').isNotEmpty) w.pos!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  String? _exampleFor(PracticeWordData w) {
    final String en = (w.exampleEn ?? '').trim();
    if (en.isEmpty) return null;
    final String cn = (w.exampleCn ?? '').trim();
    return cn.isEmpty ? en : '$en（$cn）';
  }

  PracticeQuestion? _meaningQuestionFor(
    PracticeLessonSource source,
    PracticeWordData w,
    List<PracticeWordData> pool,
  ) {
    final List<String> distractors = _pickDistractorMeanings(w, pool, 3);
    if (distractors.isEmpty) return null;
    final List<String> options = <String>[w.meaningCn.trim(), ...distractors]
      ..shuffle(_random);
    final int correctIndex = options.indexOf(w.meaningCn.trim());
    return PracticeQuestion(
      id: 'meaning:${w.id}',
      type: QuestionType.meaningChoice,
      bookId: w.bookId > 0 ? w.bookId : source.bookId,
      lessonId: w.lessonId > 0 ? w.lessonId : source.lessonId,
      refType: 'word',
      refKey: '${w.id}',
      prompt: w.word,
      subPrompt: _subPromptFor(w),
      options: options,
      correctIndex: correctIndex,
      answer: w.meaningCn.trim(),
      explanation: _exampleFor(w),
    );
  }

  List<PracticeQuestion> _meaningQuestions(
    PracticeLessonSource source,
    int count,
  ) {
    if (count <= 0) return <PracticeQuestion>[];
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    final List<PracticeWordData> pool = _mergedPool(source);
    for (final PracticeWordData w in _orderedWords(source, const <int>{})) {
      if (out.length >= count) break;
      final PracticeQuestion? q = _meaningQuestionFor(source, w, pool);
      if (q != null) out.add(q);
    }
    return out;
  }

  PracticeQuestion? _spellingQuestionFor(
    PracticeLessonSource source,
    PracticeWordData w,
  ) {
    final String answer = w.lemma.trim().isNotEmpty
        ? w.lemma.trim()
        : w.word.trim();
    if (answer.isEmpty) return null;
    final List<String> accepted = <String>{
      answer.toLowerCase(),
      w.word.trim().toLowerCase(),
    }.toList();
    return PracticeQuestion(
      id: 'spelling:${w.id}',
      type: QuestionType.spelling,
      bookId: w.bookId > 0 ? w.bookId : source.bookId,
      lessonId: w.lessonId > 0 ? w.lessonId : source.lessonId,
      refType: 'word',
      refKey: '${w.id}',
      prompt: w.meaningCn.trim(),
      subPrompt: _subPromptFor(w),
      answer: answer,
      acceptedAnswers: accepted,
      explanation: _exampleFor(w),
    );
  }

  List<PracticeQuestion> _spellingQuestions(
    PracticeLessonSource source,
    int count,
  ) {
    if (count <= 0) return <PracticeQuestion>[];
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (final PracticeWordData w in _orderedWords(source, const <int>{})) {
      if (out.length >= count) break;
      final PracticeQuestion? q = _spellingQuestionFor(source, w);
      if (q != null) out.add(q);
    }
    return out;
  }

  List<PracticeQuestion> _clozeQuestions(
    PracticeLessonSource source,
    int count, {
    Set<int> excludeIds = const <int>{},
  }) {
    if (count <= 0) return <PracticeQuestion>[];
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (final PracticeWordData w in _orderedWords(source, excludeIds)) {
      if (out.length >= count) break;
      final String en = (w.exampleEn ?? '').trim();
      if (en.isEmpty) continue;
      final Set<String> keys = w.matchKeys;
      RegExpMatch? target;
      for (final RegExpMatch m in _wordTokenRe.allMatches(en)) {
        final String token = m.group(0)!;
        if (keys.contains(token.toLowerCase())) {
          target = m;
          break;
        }
      }
      if (target == null) continue;
      final String surface = target.group(0)!;
      final String blanked = en.replaceRange(
        target.start,
        target.end,
        '_____',
      );
      out.add(
        PracticeQuestion(
          id: 'cloze:${w.id}',
          type: QuestionType.cloze,
          bookId: w.bookId > 0 ? w.bookId : source.bookId,
          lessonId: w.lessonId > 0 ? w.lessonId : source.lessonId,
          refType: 'word',
          refKey: '${w.id}',
          prompt: blanked,
          subPrompt: w.meaningCn.trim(),
          answer: surface,
          acceptedAnswers: <String>[surface.toLowerCase()],
          explanation: '${w.exampleEn}${(w.exampleCn ?? '').isEmpty ? '' : '（${w.exampleCn}）'}',
        ),
      );
    }
    return out;
  }

  List<Sentence> _contentSentences(PracticeLessonSource source) {
    final List<Sentence> content = source.sentences
        .where(
          (Sentence s) => s.kind != 'title' && s.en.trim().isNotEmpty,
        )
        .toList();
    if (content.isNotEmpty) return content;
    return source.sentences
        .where((Sentence s) => s.en.trim().isNotEmpty)
        .toList();
  }

  List<PracticeQuestion> _listeningQuestions(
    PracticeLessonSource source,
    int count,
  ) {
    if (count <= 0 || source.usAudio.trim().isEmpty) {
      return <PracticeQuestion>[];
    }
    final List<Sentence> sentences = _contentSentences(source);
    if (sentences.isEmpty) return <PracticeQuestion>[];
    final List<Sentence> shuffled = List<Sentence>.from(sentences)
      ..shuffle(_random);
    final Set<String> usedEn = <String>{};
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (final Sentence s in shuffled) {
      if (out.length >= count) break;
      if (!usedEn.add(s.en)) continue;
      final List<String> options = <String>[s.en];
      final List<Sentence> others = List<Sentence>.from(sentences)
        ..shuffle(_random);
      for (final Sentence o in others) {
        if (options.length >= 4) break;
        if (o.en != s.en && !options.contains(o.en)) {
          options.add(o.en);
        }
      }
      if (options.length < 2) continue;
      options.shuffle(_random);
      out.add(
        PracticeQuestion(
          id: 'listening:${s.seq}',
          type: QuestionType.listeningChoice,
          bookId: source.bookId,
          lessonId: source.lessonId,
          refType: 'sentence',
          refKey: '${s.seq}',
          prompt: '听音频，选出你听到的句子',
          options: options,
          correctIndex: options.indexOf(s.en),
          answer: s.en,
          audio: PracticeAudio(
            bookId: source.bookId,
            lessonId: source.lessonId,
            usAudio: source.usAudio,
            startMs: s.startMs,
            endMs: s.endMs,
          ),
          explanation: s.cn.trim().isEmpty ? null : s.cn.trim(),
        ),
      );
    }
    return out;
  }

  List<PracticeQuestion> _orderQuestions(
    PracticeLessonSource source,
    int count,
  ) {
    if (count <= 0) return <PracticeQuestion>[];
    final List<Sentence> content = _contentSentences(source);
    List<Sentence> pool = content
        .where((Sentence s) => s.en.trim().split(RegExp(r'\s+')).length >= 4)
        .toList();
    if (pool.isEmpty) {
      pool = content
          .where((Sentence s) => s.en.trim().split(RegExp(r'\s+')).length >= 2)
          .toList();
    }
    if (pool.isEmpty) return <PracticeQuestion>[];
    pool.shuffle(_random);
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (final Sentence s in pool) {
      if (out.length >= count) break;
      final List<String> tokens = s.en.trim().split(RegExp(r'\s+'));
      final List<String> shuffled = List<String>.from(tokens)
        ..shuffle(_random);
      if (listEquals(shuffled, tokens)) {
        final String first = shuffled.removeAt(0);
        shuffled.add(first);
      }
      out.add(
        PracticeQuestion(
          id: 'order:${s.seq}',
          type: QuestionType.sentenceOrder,
          bookId: source.bookId,
          lessonId: source.lessonId,
          refType: 'sentence',
          refKey: '${s.seq}',
          prompt: '把下列单词排成正确的句子',
          subPrompt: s.cn.trim().isEmpty ? null : s.cn.trim(),
          answer: s.en,
          answerTokens: tokens,
          tokenPool: shuffled,
          explanation: s.en,
        ),
      );
    }
    return out;
  }

  List<PracticeQuestion> _dictationQuestions(
    PracticeLessonSource source,
    int count,
  ) {
    if (count <= 0 || source.usAudio.trim().isEmpty) {
      return <PracticeQuestion>[];
    }
    final List<Sentence> shuffled = List<Sentence>.from(
      _contentSentences(source),
    )..shuffle(_random);
    final List<PracticeQuestion> out = <PracticeQuestion>[];
    for (final Sentence s in shuffled) {
      if (out.length >= count) break;
      final String en = s.en.trim();
      if (en.isEmpty) continue;
      out.add(
        PracticeQuestion(
          id: 'dictation:${s.seq}',
          type: QuestionType.dictation,
          bookId: source.bookId,
          lessonId: source.lessonId,
          refType: 'sentence',
          refKey: '${s.seq}',
          prompt: '听音频，写出你听到的句子',
          answer: en,
          audio: PracticeAudio(
            bookId: source.bookId,
            lessonId: source.lessonId,
            usAudio: source.usAudio,
            startMs: s.startMs,
            endMs: s.endMs,
          ),
          explanation: s.cn.trim().isEmpty
              ? '参考原文：$en'
              : '参考原文：$en（${s.cn.trim()}）',
        ),
      );
    }
    return out;
  }

  List<PracticeQuestion> _translationQuestions(PracticeLessonSource source) {
    final List<Sentence> pool = _contentSentences(source)
        .where((Sentence s) => s.cn.trim().isNotEmpty)
        .toList();
    if (pool.length < 2) return <PracticeQuestion>[];
    pool.shuffle(_random);
    final int n = pool.length < 4 ? pool.length : 4;
    final List<TranslationPair> pairs = <TranslationPair>[
      for (final Sentence s in pool.take(n))
        TranslationPair(en: s.en, cn: s.cn.trim()),
    ];
    return <PracticeQuestion>[
      PracticeQuestion(
        id: 'match:${source.lessonId}',
        type: QuestionType.translationMatch,
        bookId: source.bookId,
        lessonId: source.lessonId,
        refType: 'sentence',
        refKey: 'lesson-${source.lessonId}',
        prompt: '把英文句子与中文译文配对',
        pairs: pairs,
      ),
    ];
  }
}
