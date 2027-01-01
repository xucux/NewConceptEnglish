import 'package:flutter/foundation.dart';

/// 简化版 SM-2 间隔复习调度（对应 word_review 表）。
///
/// quality（0–5）：答错=1，答对但用了提示/部分正确=3，一次答对=4；
/// quality < 3 视为遗忘：reps 归零、interval=1 天、lapses+1；
/// 否则 interval 依次为 1 天、6 天、round(上次 interval × ease)。
/// ease 按标准公式更新并夹逼在 [1.3, 2.8]。
@immutable
class Sm2State {
  const Sm2State({
    this.ease = 2.5,
    this.intervalDays = 0,
    this.reps = 0,
    this.lapses = 0,
    this.dueAt,
    this.lastGrade,
  });

  final double ease;
  final double intervalDays;
  final int reps;
  final int lapses;
  final DateTime? dueAt;
  final int? lastGrade;
}

abstract final class Sm2 {
  static const double minEase = 1.3;
  static const double maxEase = 2.8;

  static Sm2State review({
    required double ease,
    required double intervalDays,
    required int reps,
    required int lapses,
    required int quality,
    required DateTime now,
  }) {
    final int q = quality.clamp(0, 5);
    int nextReps = reps;
    int nextLapses = lapses;
    double nextInterval;
    if (q < 3) {
      nextLapses += 1;
      nextReps = 0;
      nextInterval = 1;
    } else {
      if (nextReps == 0) {
        nextInterval = 1;
      } else if (nextReps == 1) {
        nextInterval = 6;
      } else {
        nextInterval = (intervalDays * ease).round().toDouble();
      }
      if (nextInterval < 1) nextInterval = 1;
      if (nextInterval > 365) nextInterval = 365;
      nextReps += 1;
    }
    final double delta =
        0.1 - (5 - q) * (0.08 + (5 - q) * 0.02);
    final double nextEase = (ease + delta).clamp(minEase, maxEase).toDouble();
    return Sm2State(
      ease: nextEase,
      intervalDays: nextInterval,
      reps: nextReps,
      lapses: nextLapses,
      dueAt: now.add(Duration(days: nextInterval.round())),
      lastGrade: q,
    );
  }

  /// 答题结果 → SM-2 质量分。
  static int qualityFromResult({
    required bool isCorrect,
    required double score,
    required bool usedHint,
  }) {
    if (!isCorrect) return 1;
    if (usedHint || score < 1.0) return 3;
    return 4;
  }
}
