import 'package:flutter/foundation.dart';

import 'playback_options.dart';
import 'sentence.dart';

/// 时间轴上的一句话（下标 index 从 0 开始；seq 为资源包内的原始序号，用于进度持久化）。
@immutable
class TimelineSentence {
  const TimelineSentence({
    required this.index,
    required this.seq,
    required this.kind,
    required this.en,
    required this.cn,
    required this.startMs,
    required this.endMs,
  });

  final int index;
  final int seq;
  final String kind;
  final String en;
  final String cn;
  final int startMs;
  final int endMs;

  int get durationMs => endMs - startMs;
}

/// 播放时间轴：由资源包句子的 [startMs, endMs] 构造，按发音口音区分。
///
/// - 美音：优先使用 M5 强制对齐后的 [startMs, endMs]（旧资源包即 LRC 时间轴）；
/// - 英音：优先使用独立强制对齐出的 [ukStartMs, ukEndMs]（M5 资源包 dataVersion≥5）；
///   旧资源包/缺失时回退到 `ukDurationMs / durationMs` 对美音时间轴的近似线性缩放（[scaled]=true）。
@immutable
class PlaybackTimeline {
  const PlaybackTimeline._({
    required this.sentences,
    required this.audioDurationMs,
    required this.voice,
    required this.scaled,
  });

  const PlaybackTimeline.empty()
    : sentences = const <TimelineSentence>[],
      audioDurationMs = 0,
      voice = Pronunciation.us,
      scaled = false;

  final List<TimelineSentence> sentences;
  final int audioDurationMs;
  final Pronunciation voice;

  /// 是否对美音时间轴做了英音近似缩放。
  final bool scaled;

  int get length => sentences.length;

  bool get isEmpty => sentences.isEmpty;

  TimelineSentence? sentenceAt(int index) {
    if (index < 0 || index >= sentences.length) return null;
    return sentences[index];
  }

  /// 二分定位：返回 positionMs 所在句的下标。
  ///
  /// - 早于首句起点 → 0；
  /// - 位于 [startMs, endMs) 内 → 该句下标；
  /// - 恰在句边界（pos == endMs）或落在句间空隙 → 下一句下标；
  /// - 晚于等于末句终点 → [length]（表示整课已播完）。
  int indexForPosition(int positionMs) {
    if (sentences.isEmpty) return 0;
    if (positionMs < sentences.first.startMs) return 0;
    int lo = 0;
    int hi = sentences.length;
    while (lo < hi) {
      final int mid = (lo + hi) >> 1;
      if (sentences[mid].endMs > positionMs) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return lo;
  }

  static PlaybackTimeline build({
    required List<Sentence> sentences,
    required Pronunciation voice,
    required int durationMs,
    int? ukDurationMs,
  }) {
    if (sentences.isEmpty) return const PlaybackTimeline.empty();

    final bool hasUkAlignment =
        voice == Pronunciation.uk &&
        sentences.every(
          (Sentence s) =>
              s.ukStartMs != null &&
              s.ukEndMs != null &&
              s.ukEndMs! > s.ukStartMs!,
        );

    double scale = 1.0;
    bool scaled = false;
    if (!hasUkAlignment &&
        voice == Pronunciation.uk &&
        durationMs > 0 &&
        ukDurationMs != null &&
        ukDurationMs > 0 &&
        ukDurationMs != durationMs) {
      scale = ukDurationMs / durationMs;
      scaled = true;
    }

    final List<TimelineSentence> list = <TimelineSentence>[];
    int prevEnd = 0;
    for (int i = 0; i < sentences.length; i++) {
      final Sentence s = sentences[i];
      int start;
      int end;
      if (hasUkAlignment) {
        start = s.ukStartMs!;
        end = s.ukEndMs!;
      } else {
        start = (s.startMs * scale).round();
        end = (s.endMs * scale).round();
      }
      if (start < 0) start = 0;
      // 保证单调不回退（对齐数据允许句间静音空隙，但不能重叠）
      if (start < prevEnd) start = prevEnd;
      if (end <= start) end = start + 1;
      prevEnd = end;
      list.add(
        TimelineSentence(
          index: i,
          seq: s.seq,
          kind: s.kind,
          en: s.en,
          cn: s.cn,
          startMs: start,
          endMs: end,
        ),
      );
    }

    final int audioDuration =
        voice == Pronunciation.uk && ukDurationMs != null && ukDurationMs > 0
        ? ukDurationMs
        : (durationMs > 0 ? durationMs : list.last.endMs);
    return PlaybackTimeline._(
      sentences: List<TimelineSentence>.unmodifiable(list),
      audioDurationMs: audioDuration,
      voice: voice,
      scaled: scaled,
    );
  }
}
