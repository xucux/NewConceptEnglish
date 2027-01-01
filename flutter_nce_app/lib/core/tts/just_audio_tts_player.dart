import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'word_tts_engine.dart';

/// 用 just_audio 播放离线合成的 WAV 片段（单词 + 释义）。
class JustAudioTtsPlayer implements TtsAudioPlayer {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _sub;
  Completer<void>? _done;
  bool _disposed = false;

  AudioPlayer _ensure() {
    return _player ??= AudioPlayer(
      handleInterruptions: false,
      androidApplyAudioAttributes: false,
    );
  }

  @override
  Future<void> playFile(String path) async {
    if (_disposed) return;
    final AudioPlayer player = _ensure();
    await _finishWait();
    await player.stop();
    await player.setFilePath(path);
    final Completer<void> done = Completer<void>();
    _done = done;
    await _sub?.cancel();
    _sub = player.playerStateStream.listen((PlayerState state) {
      if (state.processingState == ProcessingState.completed && !done.isCompleted) {
        done.complete();
      }
    });
    unawaited(player.play());
    await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  Future<void> _finishWait() async {
    final Completer<void>? pending = _done;
    if (pending != null && !pending.isCompleted) pending.complete();
    await _sub?.cancel();
    _sub = null;
    _done = null;
  }

  @override
  Future<void> stop() async {
    await _finishWait();
    try {
      await _player?.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _finishWait();
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
