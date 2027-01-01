import 'dart:io';

import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/features/practice/application/practice_audio_player.dart';
import 'package:english_learn/features/practice/domain/practice_question.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_fakes.dart';

String _norm(String path) => path.replaceAll('\\', '/');

void main() {
  test('播放片段：load 到句首、到 endMs 自动暂停、stop/dispose 清理', () async {
    final Directory dir = Directory.systemTemp.createTempSync('nce_audio_test_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final ResourceStorage storage = ResourceStorage(rootDir: dir);
    final File audio = File(storage.resolvePackFile('NCE1', 'audio/us/l001.mp3'));
    audio.parent.createSync(recursive: true);
    audio.writeAsBytesSync(<int>[0, 1, 2, 3]);

    final FakeAudioEngine engine = FakeAudioEngine();
    final EnginePracticeAudioPlayer player = EnginePracticeAudioPlayer(
      engine: engine,
      storage: Future<ResourceStorage>.value(storage),
    );

    const PracticeAudio segment = PracticeAudio(
      bookId: 1,
      lessonId: 1,
      usAudio: 'audio/us/l001.mp3',
      startMs: 600,
      endMs: 1600,
    );
    await player.playSegment(segment);
    await settle();

    expect(engine.loadedPaths, hasLength(1));
    expect(_norm(engine.loadedPaths.single), endsWith('packs/NCE1/audio/us/l001.mp3'));
    expect(engine.lastInitialPosition, const Duration(milliseconds: 600));
    expect(engine.playCalls, 1);
    final int pausesAfterStart = engine.pauseCalls;

    // 片段内位置不触发暂停
    engine.emitPosition(1200);
    await settle();
    expect(engine.pauseCalls, pausesAfterStart);

    // 到达句尾 endMs → 自动暂停且只暂停一次
    engine.emitPosition(1600);
    await settle();
    expect(engine.pauseCalls, pausesAfterStart + 1);
    engine.emitPosition(1700);
    await settle();
    expect(engine.pauseCalls, pausesAfterStart + 1);

    await player.stop();
    expect(engine.pauseCalls, pausesAfterStart + 2);

    await player.dispose();
    expect(engine.disposed, isTrue);
    await player.dispose(); // 幂等
    expect(engine.disposed, isTrue);
  });

  test('音频文件不存在：不调用引擎 load/play，不抛异常', () async {
    final Directory dir = Directory.systemTemp.createTempSync('nce_audio_test_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final ResourceStorage storage = ResourceStorage(rootDir: dir);
    final FakeAudioEngine engine = FakeAudioEngine();
    final EnginePracticeAudioPlayer player = EnginePracticeAudioPlayer(
      engine: engine,
      storage: Future<ResourceStorage>.value(storage),
    );
    await player.playSegment(
      const PracticeAudio(
        bookId: 1,
        lessonId: 1,
        usAudio: 'audio/us/missing.mp3',
        startMs: 0,
        endMs: 1000,
      ),
    );
    await settle();
    expect(engine.loadedPaths, isEmpty);
    expect(engine.playCalls, 0);
    await player.dispose();
  });
}
