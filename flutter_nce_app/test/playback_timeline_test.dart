import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/playback_timeline.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:flutter_test/flutter_test.dart';

List<Sentence> _sentences() => const <Sentence>[
  Sentence(seq: 1, en: 'a', startMs: 600, endMs: 2600),
  Sentence(seq: 2, en: 'b', startMs: 2600, endMs: 5600),
  Sentence(seq: 3, en: 'c', startMs: 5600, endMs: 8600),
];

void main() {
  test('空句子 → 空时间轴', () {
    final PlaybackTimeline timeline = PlaybackTimeline.build(
      sentences: const <Sentence>[],
      voice: Pronunciation.us,
      durationMs: 1000,
    );
    expect(timeline.isEmpty, isTrue);
    expect(timeline.length, 0);
    expect(timeline.sentenceAt(0), isNull);
    expect(timeline.indexForPosition(0), 0);
  });

  test('美音时间轴直接采用句子起止，audioDurationMs 用 durationMs', () {
    final PlaybackTimeline timeline = PlaybackTimeline.build(
      sentences: _sentences(),
      voice: Pronunciation.us,
      durationMs: 10000,
      ukDurationMs: 8000,
    );
    expect(timeline.scaled, isFalse);
    expect(timeline.voice, Pronunciation.us);
    expect(timeline.audioDurationMs, 10000);
    expect(timeline.length, 3);
    expect(timeline.sentences[1].startMs, 2600);
    expect(timeline.sentences[1].endMs, 5600);
    expect(timeline.sentences[1].seq, 2);
    expect(timeline.sentences[1].index, 1);
  });

  test('indexForPosition 二分：句首/句内/边界/句尾/越界', () {
    final PlaybackTimeline timeline = PlaybackTimeline.build(
      sentences: _sentences(),
      voice: Pronunciation.us,
      durationMs: 10000,
    );
    expect(timeline.indexForPosition(-100), 0);
    expect(timeline.indexForPosition(0), 0);
    expect(timeline.indexForPosition(599), 0);
    expect(timeline.indexForPosition(600), 0);
    expect(timeline.indexForPosition(2599), 0);
    expect(timeline.indexForPosition(2600), 1);
    expect(timeline.indexForPosition(5599), 1);
    expect(timeline.indexForPosition(5600), 2);
    expect(timeline.indexForPosition(8599), 2);
    expect(timeline.indexForPosition(8600), 3);
    expect(timeline.indexForPosition(99999), 3);
  });

  test('英音按 ukDurationMs/durationMs 近似缩放时间轴', () {
    final PlaybackTimeline timeline = PlaybackTimeline.build(
      sentences: _sentences(),
      voice: Pronunciation.uk,
      durationMs: 10000,
      ukDurationMs: 8000,
    );
    expect(timeline.scaled, isTrue);
    expect(timeline.voice, Pronunciation.uk);
    expect(timeline.audioDurationMs, 8000);
    expect(timeline.sentences[0].startMs, 480);
    expect(timeline.sentences[0].endMs, 2080);
    expect(timeline.sentences[1].startMs, 2080);
    expect(timeline.sentences[2].endMs, 6880);
    expect(timeline.indexForPosition(2080), 1);
    expect(timeline.indexForPosition(6880), 3);
  });

  test('英音缺少 ukDurationMs 或时长为 0 → 不缩放', () {
    final PlaybackTimeline missingUk = PlaybackTimeline.build(
      sentences: _sentences(),
      voice: Pronunciation.uk,
      durationMs: 10000,
      ukDurationMs: null,
    );
    expect(missingUk.scaled, isFalse);
    expect(missingUk.sentences[1].startMs, 2600);
    expect(missingUk.audioDurationMs, 10000);

    final PlaybackTimeline noDuration = PlaybackTimeline.build(
      sentences: _sentences(),
      voice: Pronunciation.us,
      durationMs: 0,
    );
    expect(noDuration.audioDurationMs, 8600); // 回退到末句 endMs
  });

  test('异常数据：end <= start 被兜底为至少 1ms，起点保持单调', () {
    final PlaybackTimeline timeline = PlaybackTimeline.build(
      sentences: const <Sentence>[
        Sentence(seq: 1, en: 'a', startMs: 500, endMs: 500),
        Sentence(seq: 2, en: 'b', startMs: 100, endMs: 400),
      ],
      voice: Pronunciation.us,
      durationMs: 1000,
    );
    expect(timeline.sentences[0].endMs, 501);
    expect(timeline.sentences[1].startMs, 501);
    expect(timeline.sentences[1].endMs, 502);
  });
}
