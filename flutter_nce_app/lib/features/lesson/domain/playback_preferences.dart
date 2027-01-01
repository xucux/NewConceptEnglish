import 'package:flutter/foundation.dart';

import 'playback_options.dart';

/// 播放与课文页偏好（全局共享，持久化到 SharedPreferences）。
///
/// 默认值对齐原版 uniapp：美式发音 / 连读 / 播完结束播放 / 自动跟随 / EN+CN / 字号 32rpx(≈16px) / 1.0x。
@immutable
class PlaybackPreferences {
  const PlaybackPreferences({
    this.pronunciation = Pronunciation.us,
    this.readingMode = ReadingMode.continuous,
    this.afterPlaybackMode = AfterPlaybackMode.endPlayback,
    this.autoFollowMode = AutoFollowMode.follow,
    this.textDisplayMode = TextDisplayMode.enAndCn,
    this.fontSize = defaultFontSize,
    this.speed = defaultSpeed,
    this.preRollMs = 0,
    this.smartCalibrate = true,
  });

  static const double minFontSize = 12;
  static const double maxFontSize = 24;
  static const double defaultFontSize = 16;
  static const double defaultSpeed = 1.0;

  static const List<double> speedOptions = <double>[
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    2.0,
  ];

  /// 句首预卷可选项（M2 默认关闭，可在设置面板打开 100ms）。
  static const List<int> preRollOptions = <int>[0, 100];

  final Pronunciation pronunciation;
  final ReadingMode readingMode;
  final AfterPlaybackMode afterPlaybackMode;
  final AutoFollowMode autoFollowMode;
  final TextDisplayMode textDisplayMode;

  /// 逻辑字号 px（12–24，对应原版 24–48rpx）。
  final double fontSize;
  final double speed;

  /// 每句 seek 起点相对句首回退的毫秒数（0 或 100）。
  final int preRollMs;

  /// M5：运行时轻量静音区间校准（默认开，纯计算无模型；异常偏移会提示）。
  final bool smartCalibrate;

  PlaybackPreferences copyWith({
    Pronunciation? pronunciation,
    ReadingMode? readingMode,
    AfterPlaybackMode? afterPlaybackMode,
    AutoFollowMode? autoFollowMode,
    TextDisplayMode? textDisplayMode,
    double? fontSize,
    double? speed,
    int? preRollMs,
    bool? smartCalibrate,
  }) {
    return PlaybackPreferences(
      pronunciation: pronunciation ?? this.pronunciation,
      readingMode: readingMode ?? this.readingMode,
      afterPlaybackMode: afterPlaybackMode ?? this.afterPlaybackMode,
      autoFollowMode: autoFollowMode ?? this.autoFollowMode,
      textDisplayMode: textDisplayMode ?? this.textDisplayMode,
      fontSize: fontSize ?? this.fontSize,
      speed: speed ?? this.speed,
      preRollMs: preRollMs ?? this.preRollMs,
      smartCalibrate: smartCalibrate ?? this.smartCalibrate,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PlaybackPreferences &&
            other.pronunciation == pronunciation &&
            other.readingMode == readingMode &&
            other.afterPlaybackMode == afterPlaybackMode &&
            other.autoFollowMode == autoFollowMode &&
            other.textDisplayMode == textDisplayMode &&
            other.fontSize == fontSize &&
            other.speed == speed &&
            other.preRollMs == preRollMs &&
            other.smartCalibrate == smartCalibrate;
  }

  @override
  int get hashCode => Object.hash(
    pronunciation,
    readingMode,
    afterPlaybackMode,
    autoFollowMode,
    textDisplayMode,
    fontSize,
    speed,
    preRollMs,
    smartCalibrate,
  );

  @override
  String toString() {
    return 'PlaybackPreferences(pronunciation: $pronunciation, readingMode: $readingMode, '
        'afterPlaybackMode: $afterPlaybackMode, autoFollowMode: $autoFollowMode, '
        'textDisplayMode: $textDisplayMode, fontSize: $fontSize, speed: $speed, '
        'preRollMs: $preRollMs, smartCalibrate: $smartCalibrate)';
  }
}

/// 速度展示文本：0.5x / 0.75x / 1.0x / 1.25x / 1.5x / 2.0x。
String formatSpeed(double speed) {
  final String text = speed == speed.roundToDouble()
      ? speed.toStringAsFixed(1)
      : speed.toString();
  return '${text}x';
}
