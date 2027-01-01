import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_engine.dart';
import '../../../core/storage/resource_storage.dart';
import '../../../core/storage/storage_providers.dart';
import '../domain/practice_question.dart';
import '../../lesson/application/lesson_providers.dart' show audioEngineFactoryProvider;

/// 听力题音频片段播放抽象（测试可替换为假实现）。
abstract interface class PracticeAudioPlayer {
  /// 播放 [audio] 指向的整课 mp3 片段（startMs → endMs）。
  Future<void> playSegment(PracticeAudio audio);

  Future<void> stop();

  Future<void> dispose();
}

/// 基于 [AudioEngine] 的片段播放器：load 整课音频并 seek 到句首，
/// 位置流到达句尾 endMs 时自动暂停。
class EnginePracticeAudioPlayer implements PracticeAudioPlayer {
  EnginePracticeAudioPlayer({
    required this.engine,
    required this.storage,
  }) {
    _posSub = engine.positionStream.listen(_onPosition);
  }

  final AudioEngine engine;
  final Future<ResourceStorage> storage;
  StreamSubscription<Duration>? _posSub;
  int? _endMs;
  bool _playing = false;
  bool _disposed = false;
  int _token = 0;

  void _onPosition(Duration position) {
    if (!_playing || _endMs == null || _disposed) return;
    if (position.inMilliseconds >= _endMs!) {
      _playing = false;
      _endMs = null;
      unawaited(engine.pause());
    }
  }

  @override
  Future<void> playSegment(PracticeAudio audio) async {
    if (_disposed) return;
    final int myToken = ++_token;
    _playing = false;
    _endMs = null;
    try {
      await engine.pause();
    } catch (_) {
      // ignore
    }
    final ResourceStorage resolved;
    try {
      resolved = await storage;
    } catch (_) {
      return;
    }
    if (_disposed || myToken != _token) return;
    final String path = resolved.resolvePackFile(
      'NCE${audio.bookId}',
      audio.usAudio,
    );
    if (!File(path).existsSync()) return;
    try {
      await engine.load(
        path,
        speed: 1.0,
        initialPosition: Duration(milliseconds: audio.startMs),
      );
      if (_disposed || myToken != _token) return;
      _endMs = audio.endMs;
      _playing = true;
      await engine.play();
    } catch (_) {
      _playing = false;
      _endMs = null;
    }
  }

  @override
  Future<void> stop() async {
    _token++;
    _playing = false;
    _endMs = null;
    try {
      await engine.pause();
    } catch (_) {
      // ignore
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _token++;
    _playing = false;
    _endMs = null;
    await _posSub?.cancel();
    try {
      await engine.dispose();
    } catch (_) {
      // ignore
    }
  }
}

final practiceAudioPlayerProvider = Provider<PracticeAudioPlayer>((Ref ref) {
  final EnginePracticeAudioPlayer player = EnginePracticeAudioPlayer(
    engine: ref.read(audioEngineFactoryProvider)(),
    storage: ref.read(resourceStorageProvider.future),
  );
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
});
