import 'package:flutter/foundation.dart';

import '../../lesson/domain/lesson_detail.dart';

/// 单词本条目（保存单词快照，资源包删除/重导后仍可查看与朗读）。
@immutable
class WordbookEntry {
  const WordbookEntry({
    required this.lemma,
    required this.display,
    required this.meaningCn,
    required this.addedAt,
    this.phoneticUk,
    this.phoneticUs,
    this.pos,
    this.exampleEn,
    this.exampleCn,
    this.bookId,
    this.lessonId,
    this.wordId,
  });

  final String lemma;
  final String display;
  final String meaningCn;
  final DateTime addedAt;
  final String? phoneticUk;
  final String? phoneticUs;
  final String? pos;
  final String? exampleEn;
  final String? exampleCn;
  final int? bookId;
  final int? lessonId;
  final int? wordId;

  factory WordbookEntry.fromLessonWord(
    LessonWord item, {
    required int bookId,
    required int lessonId,
    DateTime? addedAt,
  }) {
    return WordbookEntry(
      lemma: item.word.lemma,
      display: item.word.display,
      meaningCn: item.meaningCn,
      addedAt: addedAt ?? DateTime.now(),
      phoneticUk: item.word.phoneticUk,
      phoneticUs: item.word.phoneticUs,
      pos: item.word.pos,
      exampleEn: item.exampleEn,
      exampleCn: item.exampleCn,
      bookId: bookId,
      lessonId: lessonId,
      wordId: item.word.id,
    );
  }

  String? phoneticFor({required bool uk}) => uk
      ? (phoneticUk ?? phoneticUs)
      : (phoneticUs ?? phoneticUk);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'lemma': lemma,
    'display': display,
    'meaningCn': meaningCn,
    'addedAt': addedAt.toIso8601String(),
    if (phoneticUk != null) 'phoneticUk': phoneticUk,
    if (phoneticUs != null) 'phoneticUs': phoneticUs,
    if (pos != null) 'pos': pos,
    if (exampleEn != null) 'exampleEn': exampleEn,
    if (exampleCn != null) 'exampleCn': exampleCn,
    if (bookId != null) 'bookId': bookId,
    if (lessonId != null) 'lessonId': lessonId,
    if (wordId != null) 'wordId': wordId,
  };

  factory WordbookEntry.fromJson(Map<String, dynamic> json) => WordbookEntry(
    lemma: json['lemma'] as String? ?? '',
    display: json['display'] as String? ?? json['lemma'] as String? ?? '',
    meaningCn: json['meaningCn'] as String? ?? '',
    addedAt:
        DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
    phoneticUk: json['phoneticUk'] as String?,
    phoneticUs: json['phoneticUs'] as String?,
    pos: json['pos'] as String?,
    exampleEn: json['exampleEn'] as String?,
    exampleCn: json['exampleCn'] as String?,
    bookId: (json['bookId'] as num?)?.toInt(),
    lessonId: (json['lessonId'] as num?)?.toInt(),
    wordId: (json['wordId'] as num?)?.toInt(),
  );
}
