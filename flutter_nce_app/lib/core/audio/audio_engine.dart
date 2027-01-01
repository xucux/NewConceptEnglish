/// 音频引擎抽象：把 `just_audio` 隔离在 [JustAudioEngine] 实现里，
/// 播放内核（LessonPlayerController）只依赖本接口，便于用假引擎做状态机单测。
library;

enum AudioEngineStatus { idle, loading, playing, paused, completed, error }

abstract interface class AudioEngine {
  /// 播放位置流（50ms 粒度；暂停/未加载时不发）。
  Stream<Duration> get positionStream;

  /// 引擎状态流（含外部原因触发的暂停，如来电/耳机拔出/音频焦点被抢占）。
  Stream<AudioEngineStatus> get statusStream;

  /// 引擎错误消息流（加载失败、播放失败等）。
  Stream<String> get errorStream;

  /// 加载音频文件（切课/切换英美容时调用；同课内切句只 [seek] 不重新加载）。
  Future<void> load(
    String filePath, {
    double speed = 1.0,
    Duration initialPosition = Duration.zero,
  });

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  Future<void> setSpeed(double speed);

  Future<void> dispose();
}
