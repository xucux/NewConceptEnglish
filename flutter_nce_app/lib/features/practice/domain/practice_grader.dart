import 'dart:math' as math;

import 'practice_question.dart';

/// 判分工具（纯函数，便于单测）。
abstract final class PracticeGrader {
  static final RegExp _tokenRe = RegExp(r"[a-z0-9]+(?:'[a-z0-9]+)*");
  static final RegExp _edgePunct = RegExp(r"^[^a-z0-9']+|[^a-z0-9']+$");

  /// 单词/填空输入归一：小写、去首尾空白、合并空白。
  static String normalizeInput(String input) {
    return input
        .replaceAll('’', "'")
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static String normalizeToken(String token) {
    return token
        .replaceAll('’', "'")
        .toLowerCase()
        .replaceAll(_edgePunct, '');
  }

  /// 句子拆词（忽略标点与大小写，保留词内撇号）。
  static List<String> words(String text) {
    return _tokenRe
        .allMatches(text.replaceAll('’', "'").toLowerCase())
        .map((RegExpMatch m) => m.group(0)!)
        .toList(growable: false);
  }

  /// 拼写/填空等文本输入题：与可接受答案集合比较（忽略大小写）。
  static bool checkTextAnswer(PracticeQuestion question, String input) {
    final String normalized = normalizeInput(input);
    if (normalized.isEmpty) return false;
    final Iterable<String> accepted = question.acceptedAnswers.isNotEmpty
        ? question.acceptedAnswers.map(normalizeInput)
        : <String>[normalizeInput(question.answer)];
    return accepted.contains(normalized);
  }

  /// 听写按词判分：返回 0..1（LCS / 目标与输入中较长者的词数，漏词/多词都会扣分）。
  static double dictationScore(String input, String target) {
    final List<String> targetWords = words(target);
    if (targetWords.isEmpty) return 0;
    final List<String> inputWords = words(input);
    if (inputWords.isEmpty) return 0;
    final int lcs = _lcsLength(inputWords, targetWords);
    final int denominator = targetWords.length > inputWords.length
        ? targetWords.length
        : inputWords.length;
    return (lcs / denominator).clamp(0.0, 1.0).toDouble();
  }

  static bool isDictationCorrect(double score) => score >= 0.85;

  /// 句子排序：词块序列（归一化后）完全一致才算对。
  static bool orderMatches(List<String> input, List<String> target) {
    if (input.length != target.length) return false;
    for (int i = 0; i < input.length; i++) {
      if (normalizeToken(input[i]) != normalizeToken(target[i])) return false;
    }
    return true;
  }

  /// 中英互译配对：全部配对应答，score 按错误配对次数扣分。
  static double translationScore(int totalPairs, int mistakes) {
    if (totalPairs <= 0) return 0;
    return ((totalPairs - mistakes) / totalPairs).clamp(0.0, 1.0).toDouble();
  }

  static bool translationCorrect(int mistakes) => mistakes == 0;

  static int _lcsLength(List<String> a, List<String> b) {
    final int n = a.length;
    final int m = b.length;
    if (n == 0 || m == 0) return 0;
    List<int> prev = List<int>.filled(m + 1, 0);
    List<int> cur = List<int>.filled(m + 1, 0);
    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        if (a[i - 1] == b[j - 1]) {
          cur[j] = prev[j - 1] + 1;
        } else {
          cur[j] = math.max(prev[j], cur[j - 1]);
        }
      }
      final List<int> tmp = prev;
      prev = cur;
      cur = tmp;
      for (int j = 0; j <= m; j++) {
        cur[j] = 0;
      }
    }
    return prev[m];
  }
}
