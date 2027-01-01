import 'package:english_learn/features/lesson/application/lesson_providers.dart';
import 'package:english_learn/features/lesson/data/playback_prefs_store.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/playback_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('默认偏好对齐原版（美音/连读/结束播放/跟随/EN+CN/16px/1.0x/无预卷）', () {
    const PlaybackPreferences p = PlaybackPreferences();
    expect(p.pronunciation, Pronunciation.us);
    expect(p.readingMode, ReadingMode.continuous);
    expect(p.afterPlaybackMode, AfterPlaybackMode.endPlayback);
    expect(p.autoFollowMode, AutoFollowMode.follow);
    expect(p.textDisplayMode, TextDisplayMode.enAndCn);
    expect(p.fontSize, 16);
    expect(p.speed, 1.0);
    expect(p.preRollMs, 0);
    expect(p == const PlaybackPreferences(), isTrue);
    expect(p.copyWith(speed: 1.25) == p, isFalse);
  });

  test('formatSpeed 输出 0.5x / 0.75x / 1.0x / 1.25x / 1.5x / 2.0x', () {
    expect(formatSpeed(0.5), '0.5x');
    expect(formatSpeed(0.75), '0.75x');
    expect(formatSpeed(1.0), '1.0x');
    expect(formatSpeed(1.25), '1.25x');
    expect(formatSpeed(1.5), '1.5x');
    expect(formatSpeed(2.0), '2.0x');
  });

  test('SharedPrefsPlaybackStore 保存/读取往返一致', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SharedPrefsPlaybackStore store = SharedPrefsPlaybackStore(prefs);
    expect(store.load(), const PlaybackPreferences());

    const PlaybackPreferences custom = PlaybackPreferences(
      pronunciation: Pronunciation.uk,
      readingMode: ReadingMode.listen,
      afterPlaybackMode: AfterPlaybackMode.autoContinue,
      autoFollowMode: AutoFollowMode.noFollow,
      textDisplayMode: TextDisplayMode.cn,
      fontSize: 21,
      speed: 1.25,
      preRollMs: 100,
    );
    await store.save(custom);
    expect(store.load(), custom);
    expect(SharedPrefsPlaybackStore(prefs).load(), custom);
  });

  test('SharedPrefsPlaybackStore 读取脏数据时回退默认/夹逼范围', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      SharedPrefsPlaybackStore.kPronunciation: 'not-an-enum',
      SharedPrefsPlaybackStore.kReadingMode: 'point',
      SharedPrefsPlaybackStore.kAfterPlaybackMode: 'what',
      SharedPrefsPlaybackStore.kAutoFollowMode: 'what',
      SharedPrefsPlaybackStore.kTextDisplayMode: 'what',
      SharedPrefsPlaybackStore.kFontSize: 99.0,
      SharedPrefsPlaybackStore.kSpeed: 9.0,
      SharedPrefsPlaybackStore.kPreRollMs: 50,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final PlaybackPreferences loaded = SharedPrefsPlaybackStore(prefs).load();
    expect(loaded.pronunciation, Pronunciation.us);
    expect(loaded.readingMode, ReadingMode.point);
    expect(loaded.afterPlaybackMode, AfterPlaybackMode.endPlayback);
    expect(loaded.autoFollowMode, AutoFollowMode.follow);
    expect(loaded.textDisplayMode, TextDisplayMode.enAndCn);
    expect(loaded.fontSize, PlaybackPreferences.maxFontSize);
    expect(loaded.speed, PlaybackPreferences.defaultSpeed);
    expect(loaded.preRollMs, 0);
  });

  test('PlaybackPrefsNotifier 更新并持久化；文本显示/阅读模式循环', () async {
    final MemoryPlaybackPrefsStore store = MemoryPlaybackPrefsStore();
    final ProviderContainer container = ProviderContainer(
      overrides: [playbackPrefsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final PlaybackPrefsNotifier notifier = container.read(
      playbackPrefsProvider.notifier,
    );
    expect(container.read(playbackPrefsProvider), const PlaybackPreferences());

    notifier.setPronunciation(Pronunciation.uk);
    notifier.setSpeed(1.5);
    notifier.setFontSize(30); // 夹逼到 24
    await Future<void>.delayed(Duration.zero);

    PlaybackPreferences prefs = container.read(playbackPrefsProvider);
    expect(prefs.pronunciation, Pronunciation.uk);
    expect(prefs.speed, 1.5);
    expect(prefs.fontSize, PlaybackPreferences.maxFontSize);
    expect(store.load(), prefs);

    notifier.toggleTextDisplay();
    expect(
      container.read(playbackPrefsProvider).textDisplayMode,
      TextDisplayMode.cn,
    );
    notifier.toggleTextDisplay();
    expect(
      container.read(playbackPrefsProvider).textDisplayMode,
      TextDisplayMode.en,
    );
    notifier.toggleTextDisplay();
    expect(
      container.read(playbackPrefsProvider).textDisplayMode,
      TextDisplayMode.enAndCn,
    );

    notifier.cycleReadingMode();
    expect(container.read(playbackPrefsProvider).readingMode, ReadingMode.point);
    notifier.cycleReadingMode();
    expect(container.read(playbackPrefsProvider).readingMode, ReadingMode.listen);
    notifier.cycleReadingMode();
    expect(
      container.read(playbackPrefsProvider).readingMode,
      ReadingMode.continuous,
    );

    // 非法倍速/预卷值被忽略
    notifier.setSpeed(3.0);
    notifier.setPreRollMs(50);
    expect(container.read(playbackPrefsProvider).speed, 1.5);
    expect(container.read(playbackPrefsProvider).preRollMs, 0);
  });
}
