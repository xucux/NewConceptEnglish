import 'package:flutter/foundation.dart';

import '../../books/domain/lesson.dart';
import 'sentence.dart';
import 'word.dart';

/// 静音区间（M5 对齐产物 alignment_silences，运行时轻量校准用）。
@immutable
class SilenceRange {
  const SilenceRange({required this.startMs, required this.endMs});

  final int startMs;
  final int endMs;

  int get durationMs => endMs - startMs;

  bool contains(int ms) => ms >= startMs && ms < endMs;
}

/// 词级时间戳（M5 对齐产物 alignment_words，跟读逐词高亮用）。
@immutable
class AlignmentWord {
  const AlignmentWord({
    required this.sentenceSeq,
    required this.seq,
    required this.word,
    required this.startMs,
    required this.endMs,
  });

  final int sentenceSeq;
  final int seq;
  final String word;
  final int startMs;
  final int endMs;
}

/// 课文页所需的完整数据：课次 + 句子列表 + 本课单词 + 该册可用发音。
@immutable
class LessonDetail {
  const LessonDetail({
    required this.lesson,
    required this.sentences,
    required this.words,
    required this.bookVoices,
    this.silencesUs = const <SilenceRange>[],
    this.silencesUk = const <SilenceRange>[],
    this.wordsUs = const <AlignmentWord>[],
    this.wordsUk = const <AlignmentWord>[],
  });

  final Lesson lesson;
  final List<Sentence> sentences;
  final List<LessonWord> words;

  /// 该册资源包包含的发音（如 ["us","uk"] 或 ["us"]）。
  final List<String> bookVoices;

  /// 美音/英音句间静音区间（旧资源包/未对齐时为空）。
  final List<SilenceRange> silencesUs;
  final List<SilenceRange> silencesUk;

  /// 美音/英音词级时间戳（旧资源包/未对齐时为空）。
  final List<AlignmentWord> wordsUs;
  final List<AlignmentWord> wordsUk;

  bool get hasAlignment =>
      wordsUs.isNotEmpty ||
      wordsUk.isNotEmpty ||
      silencesUs.isNotEmpty ||
      silencesUk.isNotEmpty;

  List<SilenceRange> silencesFor(String voice) =>
      voice == 'uk' ? silencesUk : silencesUs;

  List<AlignmentWord> wordsFor(String voice) =>
      voice == 'uk' ? wordsUk : wordsUs;

  /// 资源包是否自带了英音音频记录（实际文件存在性由播放内核再确认）。
  bool get hasUkRecording =>
      bookVoices.contains('uk') && (lesson.ukAudio?.isNotEmpty ?? false);
}

/// 本课单词（lesson_words ⋈ words；M3 词表清洗后由资源包导入）。
@immutable
class LessonWord {
  const LessonWord({
    required this.word,
    required this.meaningCn,
    this.exampleEn,
    this.exampleCn,
    this.exampleRefSentenceSeq,
  });

  final Word word;

  /// 本课语境释义（优先 lesson_words.meaning_in_lesson，否则词库释义）。
  final String meaningCn;
  final String? exampleEn;
  final String? exampleCn;

  /// 例句指向的课文句子 seq（TTS 不可用时回退播放该句 mp3）。
  final int? exampleRefSentenceSeq;
}

/// 课文数据加载异常（未找到课次/句子为空等），message 直接展示给用户。
class LessonLoadException implements Exception {
  const LessonLoadException(this.message);

  final String message;

  @override
  String toString() => message;
}
