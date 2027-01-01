import 'shadowing_scorer.dart';

/// 实时纠偏信号：流式 ASR 的 partial 文本与候选句词表匹配后给出。
class RealtimeAlignSignal {
  const RealtimeAlignSignal({
    required this.sentenceIndex,
    required this.hitRate,
    required this.matchedWords,
    required this.corrected,
    this.lastMatchedWordIndex = -1,
  });

  final int sentenceIndex;

  /// 最近窗口内 partial token 命中率（0–1）。
  final double hitRate;

  /// 已连续确认匹配的 token 数。
  final int matchedWords;

  /// 是否与当前高亮句不一致（需要推进/校正高亮）。
  final bool corrected;

  /// 当前句内已读到的最后一个词下标（用于逐词高亮），-1 表示无法定位。
  final int lastMatchedWordIndex;
}

/// 实时 ASR 纠偏判定（纯逻辑，无模型依赖，可单测）。
///
/// 规则（计划 §5.4）：取 partial 文本最后至多 [windowTokens] 个词，
/// 与当前句 / 下一句 / 上一句的归一化词表计算命中率；命中率 ≥ [threshold]
/// 且连续 [consecutiveNeeded] 次命中同一候选句 → 输出信号：与高亮句不同则
/// [RealtimeAlignSignal.corrected]=true（推进或回退高亮），相同则给出逐词进度。
class RealtimeAlignTracker {
  RealtimeAlignTracker({
    required this.sentenceWords,
    this.threshold = 0.6,
    this.consecutiveNeeded = 2,
    this.windowTokens = 6,
  });

  final List<List<String>> sentenceWords;
  final double threshold;
  final int consecutiveNeeded;
  final int windowTokens;

  final Map<int, int> _streak = <int, int>{};

  void reset() => _streak.clear();

  /// 观测一次 partial 文本。返回 null 表示尚未形成稳定判定。
  RealtimeAlignSignal? observe(
    String partialText, {
    required int highlightedIndex,
  }) {
    final List<String> tokens = ShadowingScorer.tokenize(partialText);
    if (tokens.isEmpty || sentenceWords.isEmpty) return null;
    final List<String> recent = tokens.length > windowTokens
        ? tokens.sublist(tokens.length - windowTokens)
        : tokens;
    final List<int> candidates = <int>[
      highlightedIndex,
      if (highlightedIndex + 1 < sentenceWords.length) highlightedIndex + 1,
      if (highlightedIndex - 1 >= 0) highlightedIndex - 1,
    ];
    final Map<int, double> rates = <int, double>{};
    final Map<int, int> lastWordIdx = <int, int>{};
    for (final int c in candidates) {
      final List<String> words = sentenceWords[c];
      if (words.isEmpty) continue;
      int hits = 0;
      int lastHit = -1;
      for (final String tok in recent) {
        final int idx = words.lastIndexOf(tok);
        if (idx >= 0) {
          hits++;
          if (idx > lastHit) lastHit = idx;
        }
      }
      final double rate = hits / recent.length;
      rates[c] = rate;
      lastWordIdx[c] = lastHit;
      if (rate >= threshold) {
        _streak[c] = (_streak[c] ?? 0) + 1;
      } else {
        _streak[c] = 0;
      }
      for (final int other in candidates) {
        if (other != c) {
          // 其他候选不重置（每个候选独立计数）
        }
      }
    }
    int? winner;
    int bestStreak = 0;
    for (final int c in candidates) {
      final int s = _streak[c] ?? 0;
      if (s >= consecutiveNeeded && s > bestStreak) {
        bestStreak = s;
        winner = c;
      }
    }
    if (winner == null) return null;
    final RealtimeAlignSignal signal = RealtimeAlignSignal(
      sentenceIndex: winner,
      hitRate: rates[winner] ?? 0,
      matchedWords: recent.length,
      corrected: winner != highlightedIndex,
      lastMatchedWordIndex: lastWordIdx[winner] ?? -1,
    );
    // 命中后重置计数，避免重复触发；持续 partial 会重新累计
    _streak[winner] = 0;
    return signal;
  }
}
