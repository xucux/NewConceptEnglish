import 'dart:math' as math;

/// 跟读录音的声学统计（由 16k PCM16 wav 计算，供流利度评分）。
class AudioStats {
  const AudioStats({
    required this.durationMs,
    required this.activeMs,
    required this.pauseCount,
    required this.rms,
  });

  final int durationMs;

  /// 有效发声时长（能量高于底噪阈值的帧累计）。
  final int activeMs;

  /// 停顿次数（句内 ≥250ms 的静音段）。
  final int pauseCount;

  /// 全程 RMS 电平（0–1）。
  final double rms;

  double get silenceRatio =>
      durationMs <= 0 ? 0 : (1 - activeMs / durationMs).clamp(0.0, 1.0);
}

/// 目标词的跟读识别结果。
enum ShadowWordStatus { correct, wrong, missing }

class ShadowWordResult {
  const ShadowWordResult({
    required this.word,
    required this.status,
    this.recognized = '',
    this.alignedStartMs,
    this.alignedEndMs,
  });

  final String word;
  final ShadowWordStatus status;
  final String recognized;
  final int? alignedStartMs;
  final int? alignedEndMs;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'word': word,
    'status': status.name,
    if (recognized.isNotEmpty) 'recognized': recognized,
    if (alignedStartMs != null) 'startMs': alignedStartMs,
    if (alignedEndMs != null) 'endMs': alignedEndMs,
  };
}

/// 跟读评分结果（0–100）：文本准确度 0–60 + 完整度 0–20 + 流利度 0–20。
///
/// 诚实标注：这是「文本/流利度层面」参考分，不做音素级发音评测。
class ShadowingScore {
  const ShadowingScore({
    required this.textScore,
    required this.completenessScore,
    required this.fluencyScore,
    required this.total,
    required this.wer,
    required this.words,
    required this.recognizedText,
    required this.feedback,
  });

  final int textScore;
  final int completenessScore;
  final int fluencyScore;
  final int total;

  /// 词错误率（0–∞，替换+删除+插入 / 目标词数）。
  final double wer;
  final List<ShadowWordResult> words;
  final String recognizedText;
  final List<String> feedback;

  int get matchedWords => words
      .where((ShadowWordResult w) => w.status == ShadowWordStatus.correct)
      .length;

  bool get passed => total >= 60;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'textScore': textScore,
    'completenessScore': completenessScore,
    'fluencyScore': fluencyScore,
    'total': total,
    'wer': wer,
    'recognizedText': recognizedText,
    'feedback': feedback,
    'words': words.map((ShadowWordResult w) => w.toJson()).toList(),
  };

  factory ShadowingScore.fromJson(Map<String, dynamic> json) => ShadowingScore(
    textScore: (json['textScore'] as num?)?.toInt() ?? 0,
    completenessScore: (json['completenessScore'] as num?)?.toInt() ?? 0,
    fluencyScore: (json['fluencyScore'] as num?)?.toInt() ?? 0,
    total: (json['total'] as num?)?.toInt() ?? 0,
    wer: (json['wer'] as num?)?.toDouble() ?? 0,
    recognizedText: json['recognizedText'] as String? ?? '',
    feedback: (json['feedback'] as List<dynamic>? ?? const <dynamic>[])
        .map((dynamic e) => '$e')
        .toList(),
    words: (json['words'] as List<dynamic>? ?? const <dynamic>[]).map((
      dynamic e,
    ) {
      final Map<String, dynamic> m = Map<String, dynamic>.from(e as Map);
      return ShadowWordResult(
        word: m['word'] as String? ?? '',
        status: ShadowWordStatus.values.firstWhere(
          (ShadowWordStatus s) => s.name == m['status'],
          orElse: () => ShadowWordStatus.missing,
        ),
        recognized: m['recognized'] as String? ?? '',
        alignedStartMs: (m['startMs'] as num?)?.toInt(),
        alignedEndMs: (m['endMs'] as num?)?.toInt(),
      );
    }).toList(),
  );
}

/// 跟读评分器（纯函数，可单测）。
class ShadowingScorer {
  static const int maxTextScore = 60;
  static const int maxCompletenessScore = 20;
  static const int maxFluencyScore = 20;

  /// 朗读时长相对目标句时长的合理区间（倍）。
  static const double minDurationRatio = 0.65;
  static const double maxDurationRatio = 1.6;

  static List<String> tokenize(String text) {
    final String norm = text
        .toLowerCase()
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ')
        .replaceAll("'", '');
    return norm
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
  }

  /// 词级对齐：返回目标词结果 + 替换/删除/插入计数。
  static ({List<ShadowWordResult> words, int subs, int dels, int ins})
  alignWords(List<String> target, List<String> recognized) {
    final int m = target.length;
    final int n = recognized.length;
    // DP 代价 + 方向：0=对角(匹配或替换) 1=上(目标词漏读) 2=左(多读)
    final List<List<int>> dp = List<List<int>>.generate(
      m + 1,
      (_) => List<int>.filled(n + 1, 0),
    );
    final List<List<int>> back = List<List<int>>.generate(
      m + 1,
      (_) => List<int>.filled(n + 1, 0),
    );
    for (int i = 1; i <= m; i++) {
      dp[i][0] = i;
      back[i][0] = 1;
    }
    for (int j = 1; j <= n; j++) {
      dp[0][j] = j;
      back[0][j] = 2;
    }
    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        final int match = target[i - 1] == recognized[j - 1] ? 0 : 1;
        final int diag = dp[i - 1][j - 1] + match;
        final int up = dp[i - 1][j] + 1;
        final int left = dp[i][j - 1] + 1;
        int best = diag;
        int dir = 0;
        if (up < best) {
          best = up;
          dir = 1;
        }
        if (left < best) {
          best = left;
          dir = 2;
        }
        dp[i][j] = best;
        back[i][j] = dir;
      }
    }
    int i = m;
    int j = n;
    int subs = 0;
    int dels = 0;
    int ins = 0;
    final List<ShadowWordResult> reversed = <ShadowWordResult>[];
    while (i > 0 || j > 0) {
      final int dir = back[i][j];
      if (i > 0 && j > 0 && dir == 0) {
        final bool same = target[i - 1] == recognized[j - 1];
        if (!same) subs++;
        reversed.add(
          ShadowWordResult(
            word: target[i - 1],
            status: same ? ShadowWordStatus.correct : ShadowWordStatus.wrong,
            recognized: recognized[j - 1],
          ),
        );
        i--;
        j--;
      } else if (i > 0 && (j == 0 || dir == 1)) {
        dels++;
        reversed.add(
          ShadowWordResult(
            word: target[i - 1],
            status: ShadowWordStatus.missing,
          ),
        );
        i--;
      } else {
        ins++;
        j--;
      }
    }
    return (
      words: reversed.reversed.toList(),
      subs: subs,
      dels: dels,
      ins: ins,
    );
  }

  static ShadowingScore score({
    required String targetText,
    required String recognizedText,
    required int recordedDurationMs,
    required int targetDurationMs,
    AudioStats? audioStats,
  }) {
    final List<String> target = tokenize(targetText);
    final List<String> recognized = tokenize(recognizedText);
    final aligned = alignWords(target, recognized);
    final int m = math.max(1, target.length);
    final double wer = (aligned.subs + aligned.dels + aligned.ins) / m;

    // 1) 文本准确度 0–60：按 WER 线性折算（完全匹配 60，WER=1 得 0）
    final int textScore = (maxTextScore * (1 - wer).clamp(0.0, 1.0)).round();

    // 2) 完整度 0–20：朗读时长 / 目标句时长比例
    int completeness;
    if (targetDurationMs <= 0 || recordedDurationMs <= 0) {
      completeness = 0;
    } else {
      final double ratio = recordedDurationMs / targetDurationMs;
      if (ratio >= minDurationRatio && ratio <= maxDurationRatio) {
        completeness = maxCompletenessScore;
      } else if (ratio < minDurationRatio) {
        completeness = (maxCompletenessScore * (ratio / minDurationRatio))
            .round();
      } else {
        final double over = (ratio - maxDurationRatio) / 1.2;
        completeness = (maxCompletenessScore * (1 - over).clamp(0.0, 1.0))
            .round();
      }
    }

    // 3) 流利度 0–20：静音占比 50% + 停顿次数 30% + 录音电平 20%
    int fluency;
    if (audioStats == null || audioStats.durationMs <= 0) {
      fluency = 12;
    } else {
      final double silenceRatio = audioStats.silenceRatio;
      final double noSilence = (1 - silenceRatio / 0.45).clamp(0.0, 1.0);
      final double pauses = (1 - math.max(0, audioStats.pauseCount - 1) / 5)
          .clamp(0.0, 1.0);
      final double rms = audioStats.rms;
      final double level = rms < 0.01
          ? 0.0
          : rms >= 0.06
          ? 1.0
          : (rms / 0.06).clamp(0.0, 1.0);
      fluency =
          (maxFluencyScore * (0.5 * noSilence + 0.3 * pauses + 0.2 * level))
              .round();
    }
    fluency = fluency.clamp(0, maxFluencyScore);
    completeness = completeness.clamp(0, maxCompletenessScore);

    final int total = textScore + completeness + fluency;
    final List<String> feedback = <String>[];
    if (target.isEmpty) {
      feedback.add('目标句为空');
    } else {
      if (aligned.dels > 0) feedback.add('漏读 ${aligned.dels} 个词');
      if (aligned.subs > 0) feedback.add('读错 ${aligned.subs} 个词');
      if (aligned.ins > 0) feedback.add('多读 ${aligned.ins} 个词');
      if (audioStats != null && audioStats.pauseCount > 3) {
        feedback.add('停顿偏多（${audioStats.pauseCount} 次），试着连贯读出');
      }
      if (audioStats != null && audioStats.silenceRatio > 0.4) {
        feedback.add('静音占比偏高，可先跟读原音再录音');
      }
      if (recordedDurationMs > 0 &&
          targetDurationMs > 0 &&
          recordedDurationMs / targetDurationMs > maxDurationRatio) {
        feedback.add('语速偏慢，可尝试跟上原音节奏');
      }
      if (feedback.isEmpty) feedback.add('朗读完整流利，继续保持');
    }
    return ShadowingScore(
      textScore: textScore,
      completenessScore: completeness,
      fluencyScore: fluency,
      total: total,
      wer: double.parse(wer.toStringAsFixed(3)),
      words: aligned.words,
      recognizedText: recognizedText,
      feedback: feedback,
    );
  }
}
