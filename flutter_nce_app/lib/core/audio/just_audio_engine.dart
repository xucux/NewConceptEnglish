import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_engine.dart';

/// 基于 `just_audio` + `audio_session` 的音频引擎实现。
///
/// - 位置流用 `createPositionStream(minPeriod: 50ms, maxPeriod: 50ms)`，驱动播放内核做位置判定；
/// - 中断处理交给本类：`handleInterruptions: false`，监听 audio_session 的
///   interruption / becomingNoisy 事件，来电或耳机拔出时暂停并保留位置（不自动恢复）；
/// - 本类不做任何句边界判断（那是播放内核的职责）。
class JustAudioEngine implements AudioEngine {
  JustAudioEngine() {
    _player = AudioPlayer(handleInterruptions: false);
    _positionSub = _player
        .createPositionStream(
          minPeriod: const Duration(milliseconds: 50),
          maxPeriod: const Duration(milliseconds: 50),
        )
        .listen((Duration position) {
          if (!_positionCtrl.isClosed) _positionCtrl.add(position);
        });
    _stateSub = _player.playerStateStream.listen(_onPlayerState);
    unawaited(_initAudioSession());
  }

  late final AudioPlayer _player;
  final StreamController<Duration> _positionCtrl =
      StreamController<Duration>.broadcast();
  final StreamController<AudioEngineStatus> _statusCtrl =
      StreamController<AudioEngineStatus>.broadcast();
  final StreamController<String> _errorCtrl =
      StreamController<String>.broadcast();

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  bool _disposed = false;

  Future<void> _initAudioSession() async {
    try {
      final AudioSession session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      if (_disposed) return;
      _interruptionSub = session.interruptionEventStream.listen((
        AudioInterruptionEvent event,
      ) {
        // 来电 / 其他 App 抢占：暂停并保持当前位置；是否恢复由用户决定。
        // duck（如导航提示音）不暂停，交给系统降低音量即可。
        if (event.begin && event.type != AudioInterruptionType.duck) {
          unawaited(pause());
        }
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        // 拔出耳机 / 蓝牙断开：自动暂停，避免外放尴尬。
        unawaited(pause());
      });
    } catch (_) {
      // 无音频会话插件的环境（如桌面测试）忽略配置失败。
    }
  }

  void _onPlayerState(PlayerState state) {
    if (_disposed || _statusCtrl.isClosed) return;
    final AudioEngineStatus mapped;
    switch (state.processingState) {
      case ProcessingState.idle:
        mapped = AudioEngineStatus.idle;
      case ProcessingState.loading:
      case ProcessingState.buffering:
        mapped = state.playing
            ? AudioEngineStatus.playing
            : AudioEngineStatus.loading;
      case ProcessingState.ready:
        mapped = state.playing
            ? AudioEngineStatus.playing
            : AudioEngineStatus.paused;
      case ProcessingState.completed:
        mapped = AudioEngineStatus.completed;
    }
    _statusCtrl.add(mapped);
  }

  void _emitError(String message) {
    if (_disposed) return;
    if (!_errorCtrl.isClosed) _errorCtrl.add(message);
    if (!_statusCtrl.isClosed) _statusCtrl.add(AudioEngineStatus.error);
  }

  @override
  Stream<Duration> get positionStream => _positionCtrl.stream;

  @override
  Stream<AudioEngineStatus> get statusStream => _statusCtrl.stream;

  @override
  Stream<String> get errorStream => _errorCtrl.stream;

  @override
  Future<void> load(
    String filePath, {
    double speed = 1.0,
    Duration initialPosition = Duration.zero,
  }) async {
    if (_disposed) return;
    try {
      if (!_statusCtrl.isClosed) _statusCtrl.add(AudioEngineStatus.loading);
      await _player.setFilePath(filePath, initialPosition: initialPosition);
      await _player.setSpeed(speed);
    } catch (e) {
      _emitError('音频加载失败：$e');
      rethrow;
    }
  }

  @override
  Future<void> play() async {
    if (_disposed) return;
    try {
      // just_audio 的 play() 返回的 Future 要到暂停/播完才完成，不能 await。
      unawaited(
        _player.play().catchError((Object e) {
          _emitError('播放失败：$e');
        }),
      );
    } catch (e) {
      _emitError('播放失败：$e');
    }
  }

  @override
  Future<void> pause() async {
    if (_disposed) return;
    try {
      await _player.pause();
    } catch (e) {
      _emitError('暂停失败：$e');
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_disposed) return;
    try {
      await _player.seek(position);
    } catch (e) {
      _emitError('跳转失败：$e');
      rethrow;
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (_disposed) return;
    try {
      await _player.setSpeed(speed);
    } catch (e) {
      _emitError('设置倍速失败：$e');
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _positionSub?.cancel();
    await _stateSub?.cancel();
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    await _player.dispose();
    await _positionCtrl.close();
    await _statusCtrl.close();
    await _errorCtrl.close();
  }
}
