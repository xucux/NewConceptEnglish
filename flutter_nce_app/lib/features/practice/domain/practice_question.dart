import 'package:flutter/foundation.dart';

/// M4 七类题型（顺序与计划 §6.1 一致）。
enum QuestionType {
  meaningChoice('词义选择'),
  spelling('单词拼写'),
  cloze('句子填空'),
  listeningChoice('听音选句'),
  sentenceOrder('句子排序'),
  dictation('句子听写'),
  translationMatch('中英互译匹配');

  const QuestionType(this.label);

  final String label;

  static QuestionType? fromName(String? name) {
    for (final QuestionType t in values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// 听力题的音频片段（指向资源包内的美音整课 mp3 的 [startMs, endMs]）。
@immutable
class PracticeAudio {
  const PracticeAudio({
    required this.bookId,
    required this.lessonId,
    required this.usAudio,
    required this.startMs,
    required this.endMs,
  });

  final int bookId;
  final int lessonId;
  final String usAudio;
  final int startMs;
  final int endMs;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'bookId': bookId,
    'lessonId': lessonId,
    'usAudio': usAudio,
    'startMs': startMs,
    'endMs': endMs,
  };

  static PracticeAudio? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final int? bookId = _asInt(raw['bookId']);
    final int? lessonId = _asInt(raw['lessonId']);
    final int? startMs = _asInt(raw['startMs']);
    final int? endMs = _asInt(raw['endMs']);
    final String? usAudio = raw['usAudio'] is String
        ? raw['usAudio'] as String
        : null;
    if (bookId == null ||
        lessonId == null ||
        startMs == null ||
        endMs == null ||
        usAudio == null) {
      return null;
    }
    return PracticeAudio(
      bookId: bookId,
      lessonId: lessonId,
      usAudio: usAudio,
      startMs: startMs,
      endMs: endMs,
    );
  }
}

/// 中英互译配对题的一对句子。
@immutable
class TranslationPair {
  const TranslationPair({required this.en, required this.cn});

  final String en;
  final String cn;

  Map<String, dynamic> toJson() => <String, dynamic>{'en': en, 'cn': cn};

  static TranslationPair? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final dynamic en = raw['en'];
    final dynamic cn = raw['cn'];
    if (en is! String || cn is! String) return null;
    return TranslationPair(en: en, cn: cn);
  }
}

/// 一道练习题（可完整 JSON 序列化：用于活跃会话恢复与错题本重练）。
///
/// 各题型字段用法：
/// - meaningChoice：prompt=单词，subPrompt=音标·词性，options=释义选项，correctIndex=正确项；
/// - spelling：prompt=释义，subPrompt=音标·词性，answer=单词（acceptedAnswers 为可接受拼写）；
/// - cloze：prompt=挖空后的课文句（`_____`），subPrompt=中文提示，answer=原文中的词形；
/// - listeningChoice：prompt=指令，options=句子选项，audio=音频片段；
/// - sentenceOrder：prompt=指令，subPrompt=中文译文，tokenPool=打乱词块，answerTokens=正确顺序；
/// - dictation：prompt=指令，audio=音频片段，answer=目标句原文；
/// - translationMatch：prompt=指令，pairs=英文/中文配对列表（全部配对应答）。
@immutable
class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.type,
    required this.bookId,
    required this.lessonId,
    required this.refType,
    required this.refKey,
    required this.prompt,
    this.subPrompt,
    this.options = const <String>[],
    this.correctIndex,
    this.answer = '',
    this.acceptedAnswers = const <String>[],
    this.answerTokens = const <String>[],
    this.tokenPool = const <String>[],
    this.pairs = const <TranslationPair>[],
    this.audio,
    this.explanation,
  });

  final String id;
  final QuestionType type;
  final int bookId;
  final int lessonId;

  /// `word`（词级：SM-2 复习调度/错题本）或 `sentence`（句级）。
  final String refType;
  final String refKey;
  final String prompt;
  final String? subPrompt;
  final List<String> options;
  final int? correctIndex;
  final String answer;
  final List<String> acceptedAnswers;
  final List<String> answerTokens;
  final List<String> tokenPool;
  final List<TranslationPair> pairs;
  final PracticeAudio? audio;
  final String? explanation;

  /// 正确答案的展示文本（反馈/结果页/错题本用）。
  String get correctAnswerText {
    switch (type) {
      case QuestionType.meaningChoice:
      case QuestionType.listeningChoice:
        if (correctIndex != null &&
            correctIndex! >= 0 &&
            correctIndex! < options.length) {
          return options[correctIndex!];
        }
        return answer;
      case QuestionType.sentenceOrder:
        return answerTokens.join(' ');
      case QuestionType.translationMatch:
        return pairs.map((TranslationPair p) => '${p.en} ↔ ${p.cn}').join('\n');
      case QuestionType.spelling:
      case QuestionType.cloze:
      case QuestionType.dictation:
        return answer;
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type.name,
    'bookId': bookId,
    'lessonId': lessonId,
    'refType': refType,
    'refKey': refKey,
    'prompt': prompt,
    'subPrompt': subPrompt,
    'options': options,
    'correctIndex': correctIndex,
    'answer': answer,
    'acceptedAnswers': acceptedAnswers,
    'answerTokens': answerTokens,
    'tokenPool': tokenPool,
    'pairs': pairs.map((TranslationPair p) => p.toJson()).toList(),
    'audio': audio?.toJson(),
    'explanation': explanation,
  };

  static PracticeQuestion? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    final QuestionType? type = QuestionType.fromName(raw['type']?.toString());
    if (type == null) return null;
    final String? id = raw['id'] is String ? raw['id'] as String : null;
    final int? bookId = _asInt(raw['bookId']);
    final int? lessonId = _asInt(raw['lessonId']);
    final String? refType = raw['refType'] is String
        ? raw['refType'] as String
        : null;
    final String? refKey = raw['refKey'] is String
        ? raw['refKey'] as String
        : null;
    final String? prompt = raw['prompt'] is String
        ? raw['prompt'] as String
        : null;
    if (id == null ||
        bookId == null ||
        lessonId == null ||
        refType == null ||
        refKey == null ||
        prompt == null) {
      return null;
    }
    final List<TranslationPair> pairs = <TranslationPair>[
      for (final dynamic p in raw['pairs'] is List ? raw['pairs'] as List : const <dynamic>[])
        if (TranslationPair.fromJson(p) case final TranslationPair pair) pair,
    ];
    final int? correctIndex = _asInt(raw['correctIndex']);
    if ((type == QuestionType.meaningChoice ||
            type == QuestionType.listeningChoice) &&
        (correctIndex == null || correctIndex < 0)) {
      return null;
    }
    if (type == QuestionType.translationMatch && pairs.length < 2) {
      return null;
    }
    return PracticeQuestion(
      id: id,
      type: type,
      bookId: bookId,
      lessonId: lessonId,
      refType: refType,
      refKey: refKey,
      prompt: prompt,
      subPrompt: raw['subPrompt'] is String ? raw['subPrompt'] as String : null,
      options: _asStringList(raw['options']),
      correctIndex: correctIndex,
      answer: raw['answer'] is String ? raw['answer'] as String : '',
      acceptedAnswers: _asStringList(raw['acceptedAnswers']),
      answerTokens: _asStringList(raw['answerTokens']),
      tokenPool: _asStringList(raw['tokenPool']),
      pairs: pairs,
      audio: PracticeAudio.fromJson(raw['audio']),
      explanation: raw['explanation'] is String
          ? raw['explanation'] as String
          : null,
    );
  }

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) {
    final PracticeQuestion? q = tryFromJson(json);
    if (q == null) {
      throw const FormatException('无法解析题目 JSON');
    }
    return q;
  }
}

int? _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

List<String> _asStringList(dynamic v) {
  if (v is! List) return const <String>[];
  return v.map((dynamic e) => '$e').toList(growable: false);
}
