// 课文页/播放相关的偏好枚举（M0 先定义，M2 接入设置面板与持久化）。

/// 发音口音。
enum Pronunciation {
  us('美式发音'),
  uk('英式发音');

  const Pronunciation(this.label);

  final String label;
}

/// 阅读模式：连读 / 点读 / 听读。
enum ReadingMode {
  continuous('连读'),
  point('点读'),
  listen('听读');

  const ReadingMode(this.label);

  final String label;
}

/// 播完之后的行为。
enum AfterPlaybackMode {
  sentenceLoop('单句循环'),
  articleLoop('整篇循环'),
  autoContinue('自动续集'),
  endPlayback('结束播放');

  const AfterPlaybackMode(this.label);

  final String label;
}

/// 自动跟随。
enum AutoFollowMode {
  follow('跟随'),
  noFollow('不跟随');

  const AutoFollowMode(this.label);

  final String label;
}

/// 文本显示模式：EN → EN+CN → CN → EN 循环（与原版一致）。
enum TextDisplayMode {
  en('EN'),
  cn('CN'),
  enAndCn('EN+CN');

  const TextDisplayMode(this.label);

  final String label;

  TextDisplayMode get next => switch (this) {
    TextDisplayMode.en => TextDisplayMode.enAndCn,
    TextDisplayMode.enAndCn => TextDisplayMode.cn,
    TextDisplayMode.cn => TextDisplayMode.en,
  };
}
