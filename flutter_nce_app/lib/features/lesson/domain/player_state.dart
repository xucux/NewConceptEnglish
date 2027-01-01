import 'package:flutter/foundation.dart';

import 'playback_options.dart';

/// 播放状态机的显式状态：idle → loading → ready → playing ⇄ paused → completed，
/// 以及 error（文件缺失/解码失败/引擎错误）。
enum PlayerStatus { idle, loading, ready, playing, paused, completed, error }

const Object _unset = Object();

/// 课文页播放状态（不可变）。位置由引擎 50ms 位置流驱动更新。
@immutable
class LessonPlayerState {
  const LessonPlayerState({
    this.status = PlayerStatus.idle,
    this.currentIndex = 0,
    this.positionMs = 0,
    this.durationMs = 0,
    this.totalSentences = 0,
    this.effectivePronunciation = Pronunciation.us,
    this.errorMessage,
    this.message,
    this.messageTick = 0,
    this.autoContinueTick = 0,
    this.restored = false,
  });

  final PlayerStatus status;

  /// 当前句在时间轴中的下标（0-based）。
  final int currentIndex;

  /// 当前播放位置（ms）。
  final int positionMs;

  /// 当前音源总时长（ms）。
  final int durationMs;
  final int totalSentences;

  /// 实际生效的发音：所选为英音但资源包无英音时回退为美音。
  final Pronunciation effectivePronunciation;

  /// error 状态下的用户可读错误信息。
  final String? errorMessage;

  /// 一次性提示消息（配合 [messageTick] 触发 UI toast）。
  final String? message;
  final int messageTick;

  /// 「播完后 = 自动续集」到达整课结尾时自增，页面监听后切换下一课并自动播放。
  final int autoContinueTick;

  /// 本次进入课文是否从上次进度恢复。
  final bool restored;

  bool get isPlaying => status == PlayerStatus.playing;

  bool get isLoading =>
      status == PlayerStatus.idle || status == PlayerStatus.loading;

  bool get hasError => status == PlayerStatus.error;

  double get progress =>
      durationMs <= 0 ? 0 : (positionMs / durationMs).clamp(0.0, 1.0);

  LessonPlayerState copyWith({
    PlayerStatus? status,
    int? currentIndex,
    int? positionMs,
    int? durationMs,
    int? totalSentences,
    Pronunciation? effectivePronunciation,
    Object? errorMessage = _unset,
    Object? message = _unset,
    int? messageTick,
    int? autoContinueTick,
    bool? restored,
  }) {
    return LessonPlayerState(
      status: status ?? this.status,
      currentIndex: currentIndex ?? this.currentIndex,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      totalSentences: totalSentences ?? this.totalSentences,
      effectivePronunciation:
          effectivePronunciation ?? this.effectivePronunciation,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      message: identical(message, _unset) ? this.message : message as String?,
      messageTick: messageTick ?? this.messageTick,
      autoContinueTick: autoContinueTick ?? this.autoContinueTick,
      restored: restored ?? this.restored,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LessonPlayerState &&
            other.status == status &&
            other.currentIndex == currentIndex &&
            other.positionMs == positionMs &&
            other.durationMs == durationMs &&
            other.totalSentences == totalSentences &&
            other.effectivePronunciation == effectivePronunciation &&
            other.errorMessage == errorMessage &&
            other.message == message &&
            other.messageTick == messageTick &&
            other.autoContinueTick == autoContinueTick &&
            other.restored == restored;
  }

  @override
  int get hashCode => Object.hash(
    status,
    currentIndex,
    positionMs,
    durationMs,
    totalSentences,
    effectivePronunciation,
    errorMessage,
    message,
    messageTick,
    autoContinueTick,
    restored,
  );

  @override
  String toString() {
    return 'LessonPlayerState(status: $status, index: $currentIndex, '
        'pos: $positionMs/$durationMs, voice: $effectivePronunciation, '
        'error: $errorMessage)';
  }
}
