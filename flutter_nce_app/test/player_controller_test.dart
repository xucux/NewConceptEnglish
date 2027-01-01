import 'package:english_learn/core/audio/audio_engine.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/playback_preferences.dart';
import 'package:english_learn/features/lesson/domain/player_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_fakes.dart';

void main() {
  String norm(String path) => path.replaceAll('\\', '/');

  group('初始化与加载', () {
    test('加载美音音频、定位到首句起点，状态 ready', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      expect(h.state.status, PlayerStatus.ready);
      expect(h.state.currentIndex, 0);
      expect(h.state.positionMs, 600); // 首句 startMs
      expect(h.state.durationMs, 10000);
      expect(h.state.totalSentences, 3);
      expect(h.state.effectivePronunciation, Pronunciation.us);
      expect(h.state.restored, isFalse);
      expect(h.engine.loadedPaths, hasLength(1));
      expect(norm(h.engine.loadedPaths.single), endsWith('audio/us/l001.mp3'));
      expect(h.engine.lastInitialPosition, const Duration(milliseconds: 600));
      expect(h.engine.lastSpeed, 1.0);
      expect(h.controller.timeline.scaled, isFalse);

      final String expectedPrefix =
          '${h.storage.packsDir.path}/NCE1/audio/us/l001.mp3';
      expect(h.engine.loadedPaths.single.replaceAll('\\', '/'),
          expectedPrefix.replaceAll('\\', '/'));
    });

    test('音频文件缺失 → error 状态与可读提示，不调用引擎 load', () async {
      final PlayerHarness h = await createPlayerHarness(createUsFiles: false);
      addTearDown(h.dispose);

      expect(h.state.status, PlayerStatus.error);
      expect(h.state.errorMessage, contains('音频文件缺失'));
      expect(h.engine.loadedPaths, isEmpty);
    });

    test('仓库抛 LessonLoadException → error 状态', () async {
      final PlayerHarness h = await createPlayerHarness(
        detail: buildDetail(id: 1),
        key: (bookId: 1, lessonId: 5),
      );
      addTearDown(h.dispose);
      // map 中只有 id=1 的 detail，请求 lessonId=5 时仓库抛「未找到第 5 课」
      expect(h.state.status, PlayerStatus.error);
      expect(h.state.errorMessage, contains('未找到第 5 课'));
    });

    test('引擎 load 抛错 → error 状态', () async {
      final PlayerHarness h = await createPlayerHarness(waitInit: false);
      addTearDown(h.dispose);
      h.engine.loadError = Exception('decode failed');
      await h.controller.initialized;
      await settle();
      expect(h.state.status, PlayerStatus.error);
      expect(h.state.errorMessage, contains('播放器初始化失败'));
    });
  });

  group('连读模式（默认）与整课结束', () {
    test('位置跨过句边界自动推进高亮，不额外 seek；末句播完 completed 并暂停', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);
      final controller = h.controller;

      await controller.play();
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.playCalls, 1);

      h.engine.emitPosition(1000);
      await settle();
      expect(h.state.positionMs, 1000);
      expect(h.state.currentIndex, 0);

      // 恰好到达首句 endMs → 推进到第 2 句，时间轴连续不 seek
      h.engine.emitPosition(2600);
      await settle();
      expect(h.state.currentIndex, 1);
      expect(h.engine.seeks, isEmpty);
      expect(h.state.status, PlayerStatus.playing);
      expect(h.progressStore.records['1:1']!.lastSentenceSeq, 2);
      expect(h.progressStore.records['1:1']!.lastPositionMs, 2600);

      // 推进到第 3 句
      h.engine.emitPosition(5600);
      await settle();
      expect(h.state.currentIndex, 2);
      expect(h.engine.seeks, isEmpty);

      // 末句结束（默认「结束播放」）→ completed + 暂停
      h.engine.emitPosition(8600);
      await settle();
      expect(h.state.status, PlayerStatus.completed);
      expect(h.state.currentIndex, 2);
      expect(h.state.positionMs, 8600);
      expect(h.engine.pauseCalls, 1);
      expect(h.progressStore.records['1:1']!.completed, isTrue);
      expect(h.progressStore.records['1:1']!.lastSentenceSeq, 3);
    });

    test('一次位置事件跨过多句时逐句收敛', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();

      h.engine.emitPosition(9000);
      await settle();
      expect(h.state.status, PlayerStatus.completed);
      expect(h.state.currentIndex, 2);
      expect(h.state.positionMs, 8600);
    });

    test('听读模式与连读一样自动连播', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(readingMode: ReadingMode.listen),
      );
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();

      h.engine.emitPosition(2600);
      await settle();
      expect(h.state.currentIndex, 1);
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.pauseCalls, 0);
    });
  });

  group('播完后行为', () {
    test('单句循环：每句播完回到本句起点重播（含最后一句）', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(
          afterPlaybackMode: AfterPlaybackMode.sentenceLoop,
        ),
      );
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();

      h.engine.emitPosition(2600);
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.state.currentIndex, 0);
      expect(h.state.positionMs, 600);
      expect(h.engine.seeks.last, const Duration(milliseconds: 600));
      expect(h.engine.playCalls, 1); // 不重新 play，只 seek
      expect(h.engine.pauseCalls, 0);
    });

    test('单句循环 + 预卷 100ms：seek 到句首前 100ms', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(
          afterPlaybackMode: AfterPlaybackMode.sentenceLoop,
          preRollMs: 100,
        ),
      );
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();

      // playSentence(1) 目标句 start=2600 → 2500
      await h.controller.playSentence(1);
      await settle();
      expect(h.engine.seeks.last, const Duration(milliseconds: 2500));
      expect(h.state.positionMs, 2500);

      // 句尾（2600..5600 的 end=5600）→ 重播本句 seek 到 2500
      h.engine.emitPosition(5600);
      await settle();
      expect(h.engine.seeks.last, const Duration(milliseconds: 2500));
      expect(h.state.currentIndex, 1);
      expect(h.state.positionMs, 2500);
    });

    test('点读模式：每句播完即停（paused），再次播放从本句开头重来', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(readingMode: ReadingMode.point),
      );
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();

      h.engine.emitPosition(2600);
      await settle();
      expect(h.state.status, PlayerStatus.paused);
      expect(h.state.currentIndex, 0);
      expect(h.state.positionMs, 2600);
      expect(h.engine.pauseCalls, 1);
      expect(h.engine.playCalls, 1);

      // 再次播放：位置停在句尾 → 从本句开头（600）重播
      await h.controller.play();
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.seeks.last, const Duration(milliseconds: 600));
      expect(h.engine.playCalls, 2);
    });

    test('点读模式最后一句播完只停住，不触发整篇循环', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(
          readingMode: ReadingMode.point,
          afterPlaybackMode: AfterPlaybackMode.articleLoop,
        ),
      );
      addTearDown(h.dispose);
      await h.controller.playSentence(2);
      await settle();

      h.engine.emitPosition(8600);
      await settle();
      expect(h.state.status, PlayerStatus.paused);
      expect(h.state.currentIndex, 2);
      // 仅 playSentence(2) 时 seek 过一次（5600），没有回到第一句
      expect(h.engine.seeks, <Duration>[const Duration(milliseconds: 5600)]);
    });

    test('整篇循环：末句播完回到第一句继续播放', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(
          afterPlaybackMode: AfterPlaybackMode.articleLoop,
        ),
      );
      addTearDown(h.dispose);
      await h.controller.playSentence(2);
      await settle();

      h.engine.emitPosition(8600);
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.state.currentIndex, 0);
      expect(h.state.positionMs, 600);
      expect(h.engine.seeks.last, const Duration(milliseconds: 600));
      expect(h.engine.pauseCalls, 0);
    });

    test('自动续集：末句播完 completed + autoContinueTick+1，页面据此切下一课', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(
          afterPlaybackMode: AfterPlaybackMode.autoContinue,
        ),
      );
      addTearDown(h.dispose);
      await h.controller.playSentence(2);
      await settle();

      h.engine.emitPosition(8600);
      await settle();
      expect(h.state.status, PlayerStatus.completed);
      expect(h.state.autoContinueTick, 1);
      expect(h.engine.pauseCalls, 1);
      expect(h.progressStore.records['1:1']!.completed, isTrue);
    });
  });

  group('切句、上一句/下一句与边界提示', () {
    test('playSentence 只 seek 不重新 load，并写入进度（按 seq）', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      await h.controller.playSentence(1);
      await settle();
      expect(h.state.currentIndex, 1);
      expect(h.state.positionMs, 2600);
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.seeks.last, const Duration(milliseconds: 2600));
      expect(h.engine.loadedPaths, hasLength(1)); // 未重新加载音源
      expect(h.engine.playCalls, 1);
      expect(h.progressStore.records['1:1']!.lastSentenceSeq, 2);
      expect(h.progressStore.records['1:1']!.lastPositionMs, 2600);
    });

    test('上一句/下一句在首尾给出提示消息', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      await h.controller.playPrevious();
      await settle();
      expect(h.state.message, '已经是第一句');
      expect(h.state.messageTick, 1);

      await h.controller.playSentence(2);
      await settle();
      await h.controller.playNext();
      await settle();
      expect(h.state.message, '已经是最后一句');
      expect(h.state.messageTick, 2);

      await h.controller.playPrevious();
      await settle();
      expect(h.state.currentIndex, 1);
      expect(h.state.status, PlayerStatus.playing);
    });

    test('暂停后从当前位置续播（句内不 seek）', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      await h.controller.play();
      await settle();
      h.engine.emitPosition(1200);
      await settle();

      await h.controller.pause();
      await settle();
      expect(h.state.status, PlayerStatus.paused);
      expect(h.state.positionMs, 1200);
      expect(h.engine.pauseCalls, 1);

      await h.controller.play();
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.seeks, isEmpty);
      expect(h.engine.playCalls, 2);
    });

    test('togglePlay 在播放/暂停间切换；loading 中 play 为排队自动播放', () async {
      final PlayerHarness h = await createPlayerHarness(waitInit: false);
      addTearDown(h.dispose);
      h.controller.requestAutoPlay();
      await h.controller.initialized;
      await settle();
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.playCalls, 1);

      await h.controller.togglePlay();
      await settle();
      expect(h.state.status, PlayerStatus.paused);
      await h.controller.togglePlay();
      await settle();
      expect(h.state.status, PlayerStatus.playing);
    });
  });

  group('倍速、英美音切换与回退', () {
    test('修改倍速立即作用于引擎', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      h.prefs.setSpeed(1.5);
      await settle();
      expect(h.engine.speedCalls, <double>[1.5]);
      expect(h.engine.lastSpeed, 1.5);

      // 非法倍速被忽略
      h.prefs.setSpeed(3.0);
      await settle();
      expect(h.engine.speedCalls, <double>[1.5]);
    });

    test('切换英音：重新加载 uk 音频，时间轴按 ukDurationMs/durationMs 近似缩放，播放中继续播放', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      await h.controller.play();
      await settle();
      h.engine.emitPosition(1000);
      await settle();

      h.prefs.setPronunciation(Pronunciation.uk);
      await settle(24);

      expect(h.state.effectivePronunciation, Pronunciation.uk);
      expect(h.controller.timeline.scaled, isTrue);
      // 0.8 缩放：首句 600*0.8=480，第 2 句 2600*0.8=2080，第 3 句 5600*0.8=4480
      expect(h.controller.timeline.sentences[1].startMs, 2080);
      expect(h.controller.timeline.sentences[2].endMs, 6880);
      expect(h.controller.timeline.audioDurationMs, 8000);
      expect(h.engine.loadedPaths, hasLength(2));
      expect(norm(h.engine.loadedPaths.last), endsWith('audio/uk/l001.mp3'));
      expect(h.engine.lastInitialPosition, const Duration(milliseconds: 480));
      expect(h.state.currentIndex, 0);
      expect(h.state.positionMs, 480);
      expect(h.state.status, PlayerStatus.playing);
      expect(h.engine.playCalls, 2);
      expect(h.state.message, '已切换英式发音');
    });

    test('暂停状态切换英音：加载后保持 paused，不自动播放', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);

      await h.controller.playSentence(1);
      await settle();
      await h.controller.pause();
      await settle();

      h.prefs.setPronunciation(Pronunciation.uk);
      await settle(24);
      expect(h.state.status, PlayerStatus.paused);
      expect(h.state.currentIndex, 1);
      expect(h.state.positionMs, 2080);
      expect(h.engine.playCalls, 1);
    });

    test('仅美音资源包：切英音平滑回退美音并提示，不重新加载', () async {
      final PlayerHarness h = await createPlayerHarness(
        detail: buildDetail(bookVoices: const <String>['us'], ukAudio: null),
      );
      addTearDown(h.dispose);

      h.prefs.setPronunciation(Pronunciation.uk);
      await settle(24);
      expect(h.state.effectivePronunciation, Pronunciation.us);
      expect(h.engine.loadedPaths, hasLength(1));
      expect(h.state.message, '该资源包不含英音，已使用美音');
      expect(h.controller.timeline.scaled, isFalse);
    });

    test('书册标记有英音但 uk 文件缺失：同样回退美音', () async {
      final PlayerHarness h = await createPlayerHarness(createUkFiles: false);
      addTearDown(h.dispose);

      h.prefs.setPronunciation(Pronunciation.uk);
      await settle(24);
      expect(h.state.effectivePronunciation, Pronunciation.us);
      expect(h.engine.loadedPaths, hasLength(1));
      expect(h.state.message, '该资源包不含英音，已使用美音');
    });

    test('偏好初始为英音且资源可用：初始化直接用英音时间轴', () async {
      final PlayerHarness h = await createPlayerHarness(
        prefs: const PlaybackPreferences(pronunciation: Pronunciation.uk),
      );
      addTearDown(h.dispose);

      expect(h.state.effectivePronunciation, Pronunciation.uk);
      expect(h.controller.timeline.scaled, isTrue);
      expect(norm(h.engine.loadedPaths.single), endsWith('audio/uk/l001.mp3'));
      expect(h.engine.lastInitialPosition, const Duration(milliseconds: 480));
    });
  });

  group('中断、错误与进度恢复', () {
    test('引擎因外部中断暂停：状态转 paused 保留位置并提示', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();
      h.engine.emitPosition(1500);
      await settle();

      // 模拟来电/音频焦点被抢占/耳机拔出 → 引擎发出 paused
      h.engine.emitStatus(AudioEngineStatus.paused);
      await settle();
      expect(h.state.status, PlayerStatus.paused);
      expect(h.state.positionMs, 1500);
      expect(h.state.message, '播放已暂停');
      expect(h.progressStore.records['1:1']!.lastPositionMs, 1500);
    });

    test('引擎错误流 → error 状态', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();
      h.engine.emitError('音频解码失败');
      await settle();
      expect(h.state.status, PlayerStatus.error);
      expect(h.state.errorMessage, '音频解码失败');
    });

    test('音频自然播完（引擎 completed）：按整课结束处理', () async {
      final PlayerHarness h = await createPlayerHarness();
      addTearDown(h.dispose);
      await h.controller.playSentence(2);
      await settle();

      h.engine.emitStatus(AudioEngineStatus.completed);
      await settle();
      expect(h.state.status, PlayerStatus.completed);
      expect(h.engine.pauseCalls, 1);
    });

    test('重进恢复进度：句内位置保留，引擎按该位置加载，并提示已恢复', () async {
      final PlayerHarness h = await createPlayerHarness(
        progress: const StudyProgressRecord(
          lastSentenceSeq: 2,
          lastPositionMs: 3000,
        ),
      );
      addTearDown(h.dispose);

      expect(h.state.status, PlayerStatus.ready);
      expect(h.state.currentIndex, 1);
      expect(h.state.positionMs, 3000);
      expect(h.state.restored, isTrue);
      expect(h.engine.lastInitialPosition, const Duration(milliseconds: 3000));
      expect(h.state.message, contains('已恢复上次进度'));
    });

    test('重进时上次位置在句尾/越界：从该句开头开始', () async {
      final PlayerHarness h = await createPlayerHarness(
        progress: const StudyProgressRecord(
          lastSentenceSeq: 2,
          lastPositionMs: 5600,
        ),
      );
      addTearDown(h.dispose);

      expect(h.state.currentIndex, 1);
      expect(h.state.positionMs, 2600);
      expect(h.state.restored, isTrue);
      expect(h.engine.lastInitialPosition, const Duration(milliseconds: 2600));
    });

    test('页面销毁：保存最后进度并释放引擎', () async {
      final PlayerHarness h = await createPlayerHarness();
      final MemoryStudyProgressStore store = h.progressStore;
      final FakeAudioEngine engine = h.engine;

      await h.controller.playSentence(1);
      await settle();
      engine.emitPosition(3200);
      await settle();

      await h.dispose();
      await settle();
      final StudyProgressRecord? saved = await store.load(1, 1);
      expect(saved, isNotNull);
      expect(saved!.lastSentenceSeq, 2);
      expect(saved.lastPositionMs, 3200);
      expect(engine.disposed, isTrue);
    });
  });
}
