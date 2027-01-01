import 'dart:math' as math;

import 'lesson_detail.dart';

/// 运行时轻量静音区间校准状态（纯计算，无模型）。
///
/// 原理（计划 §5.4）：
/// - 音频开始/恢复播放时记录锚点（真实播放位置 + 墙钟）；
/// - 播放位置进入**预计算静音区间**（alignment_silences）时，把引擎上报位置与
///   「锚点 + 墙钟 × 倍速」推算的期望位置比较，得到残余偏差 `residualMs`；
/// - 连续 2 次同向且 `|residual| < 600ms` → 累加进 `offsetMs`（夹逼 ±800ms），
///   随后句边界判定使用 `rawPosition - offsetMs`（3 句内收敛）；
/// - 单次偏差 `|residual| > 600ms` → 判定本课对齐异常（`anomaly=true`），不应用偏移，
///   由播放器提示“本课音频对齐异常”。
class SilenceCalibrator {
  SilenceCalibrator({
    required List<SilenceRange> silences,
    int initialOffsetMs = 0,
  }) : silences = List<SilenceRange>.unmodifiable(
         silences.where((SilenceRange s) => s.endMs > s.startMs).toList()..sort(
           (SilenceRange a, SilenceRange b) => a.startMs.compareTo(b.startMs),
         ),
       ),
       _offsetMs = initialOffsetMs.clamp(minOffsetMs, maxOffsetMs);

  static const int minOffsetMs = -800;
  static const int maxOffsetMs = 800;

  /// 偏差超过该值判定为异常偏移（提示用户，不自动校准）。
  static const int anomalyThresholdMs = 600;

  /// 静音区间两侧各放宽多少毫秒采样（位置流 50ms 粒度 + 句首尾吸附误差）。
  static const int sampleMarginMs = 150;

  final List<SilenceRange> silences;

  int _offsetMs;
  int _lastSign = 0;
  int _sameSignCount = 0;
  final Set<int> _observedSilences = <int>{};
  bool _anomaly = false;

  /// 当前生效的累计偏移（ms）：`effective = raw - offsetMs`。
  int get offsetMs => _offsetMs;

  bool get hasSilences => silences.isNotEmpty;

  /// 是否检测到异常偏移（>600ms）；一旦置位本课不再自动校准。
  bool get anomaly => _anomaly;

  int get sameSignCount => _sameSignCount;

  /// 该位置是否落在某个静音区间（含采样放宽边距）内；返回区间下标或 -1。
  int silenceIndexAt(int positionMs) {
    for (int i = 0; i < silences.length; i++) {
      final SilenceRange s = silences[i];
      if (positionMs >= s.startMs - sampleMarginMs &&
          positionMs <= s.endMs + sampleMarginMs) {
        return i;
      }
    }
    return -1;
  }

  /// 观测一次位置事件。
  ///
  /// [rawPositionMs] 引擎上报位置；[expectedPositionMs] 由播放锚点 + 墙钟 × 倍速推算的
  /// 「无偏移期望位置」。仅当位置处于静音区间且该区间尚未采样过时产生样本；
  /// 其余返回 null。
  CalibrationUpdate? observe({
    required int rawPositionMs,
    required int expectedPositionMs,
  }) {
    if (_anomaly || silences.isEmpty) return null;
    // 以「无偏移期望位置」判断是否处于静音区间：即使引擎上报有明显偏移，
    // 仍能在真实经过句间静音时采集到样本（否则大偏移永远采不到样）。
    final int idx = silenceIndexAt(expectedPositionMs);
    if (idx < 0 || _observedSilences.contains(idx)) return null;
    _observedSilences.add(idx);

    final int residual = rawPositionMs - expectedPositionMs - _offsetMs;
    if (residual.abs() > anomalyThresholdMs) {
      _anomaly = true;
      return CalibrationUpdate(
        residualMs: residual,
        offsetMs: _offsetMs,
        anomaly: true,
        applied: false,
        converged: false,
      );
    }

    final int sign = residual > 0 ? 1 : (residual < 0 ? -1 : 0);
    if (sign == 0) {
      _lastSign = 0;
      _sameSignCount = 0;
      return CalibrationUpdate(
        residualMs: residual,
        offsetMs: _offsetMs,
        anomaly: false,
        applied: false,
        converged: true,
      );
    }
    if (sign == _lastSign) {
      _sameSignCount++;
    } else {
      _lastSign = sign;
      _sameSignCount = 1;
    }
    bool applied = false;
    bool converged = false;
    if (_sameSignCount >= 2) {
      final int next = (_offsetMs + residual).clamp(minOffsetMs, maxOffsetMs);
      applied = next != _offsetMs;
      _offsetMs = next;
      _sameSignCount = 0;
      _lastSign = 0;
      converged = true;
    }
    return CalibrationUpdate(
      residualMs: residual,
      offsetMs: _offsetMs,
      anomaly: false,
      applied: applied,
      converged: converged,
    );
  }

  /// 重置采样状态（如切课/切口音/重新 seek 后重新收敛，但保留累计 offset）。
  void resetSampling({bool clearOffset = false}) {
    _observedSilences.clear();
    _sameSignCount = 0;
    _lastSign = 0;
    _anomaly = false;
    if (clearOffset) _offsetMs = 0;
  }

  /// 应用偏移后的时间轴位置（不小于 0）。
  int effectivePosition(int rawPositionMs) =>
      math.max(0, rawPositionMs - _offsetMs);
}

/// 校准观测结果。
class CalibrationUpdate {
  const CalibrationUpdate({
    required this.residualMs,
    required this.offsetMs,
    required this.anomaly,
    required this.applied,
    required this.converged,
  });

  final int residualMs;
  final int offsetMs;
  final bool anomaly;

  /// 本次观测是否更新了累计偏移。
  final bool applied;

  /// 是否完成一次收敛（连续同向 2 次 → 更新，或残差为 0）。
  final bool converged;
}
