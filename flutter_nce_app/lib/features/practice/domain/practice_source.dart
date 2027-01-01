import 'package:flutter/foundation.dart';

import '../../lesson/domain/sentence.dart';

/// 出题/复习所需的单词实体（来自 words ⋈ lesson_words）。
@immutable
class PracticeWordData {
  const PracticeWordData({
    required this.id,
    required this.bookId,
    required this.lessonId,
    required this.word,
    required this.lemma,
    required this.meaningCn,
    this.phoneticUs,
    this.phoneticUk,
    this.pos,
    this.exampleEn,
    this.exampleCn,
    this.exampleRefSeq,
    this.forms = const <String>[],
    this.tags = const <String>[],
    this.cefr,
  });

  final int id;
  final int bookId;
  final int lessonId;
  final String word;
  final String lemma;
  final String meaningCn;
  final String? phoneticUs;
  final String? phoneticUk;
  final String? pos;
  final String? exampleEn;
  final String? exampleCn;
  final int? exampleRefSeq;
  final List<String> forms;
  final List<String> tags;
  final String? cefr;

  String? get phonetic => phoneticUs ?? phoneticUk;

  /// 该词在课文中可能出现的所有形式（小写）。
  Set<String> get matchKeys => <String>{
    word.toLowerCase(),
    lemma.toLowerCase(),
    for (final String f in forms) f.toLowerCase(),
  };
}

/// 一课可用于出题的数据（含全册词池，用于生成干扰项）。
@immutable
class PracticeLessonSource {
  const PracticeLessonSource({
    required this.bookId,
    required this.lessonId,
    required this.title,
    required this.indexText,
    required this.usAudio,
    required this.sentences,
    required this.words,
    required this.wordPool,
  });

  final int bookId;
  final int lessonId;
  final String title;
  final String indexText;
  final String usAudio;
  final List<Sentence> sentences;
  final List<PracticeWordData> words;
  final List<PracticeWordData> wordPool;
}
