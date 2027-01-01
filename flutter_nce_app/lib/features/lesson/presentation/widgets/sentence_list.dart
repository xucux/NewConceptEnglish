import 'package:flutter/material.dart';

import '../../domain/playback_options.dart';
import '../../domain/playback_preferences.dart';
import '../../domain/sentence.dart';

/// 句子列表：当前句高亮、点击播放、听读模式英文遮盖 + 单句「显示」。
class SentenceList extends StatelessWidget {
  const SentenceList({
    super.key,
    required this.sentences,
    required this.itemKeys,
    required this.controller,
    required this.prefs,
    required this.activeIndex,
    required this.visibleInListen,
    required this.onTapSentence,
    required this.onToggleVisible,
  });

  final List<Sentence> sentences;
  final List<GlobalKey> itemKeys;
  final ScrollController controller;
  final PlaybackPreferences prefs;
  final int activeIndex;
  final Set<int> visibleInListen;
  final ValueChanged<int> onTapSentence;
  final ValueChanged<int> onToggleVisible;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < sentences.length; i++)
            SentenceTile(
              key: i < itemKeys.length ? itemKeys[i] : null,
              sentence: sentences[i],
              isActive: i == activeIndex,
              prefs: prefs,
              isVisibleInListen: visibleInListen.contains(i),
              onTap: () => onTapSentence(i),
              onShow: () => onToggleVisible(i),
            ),
        ],
      ),
    );
  }
}

class SentenceTile extends StatelessWidget {
  const SentenceTile({
    super.key,
    required this.sentence,
    required this.isActive,
    required this.prefs,
    required this.isVisibleInListen,
    required this.onTap,
    required this.onShow,
  });

  final Sentence sentence;
  final bool isActive;
  final PlaybackPreferences prefs;
  final bool isVisibleInListen;
  final VoidCallback onTap;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool listenMode = prefs.readingMode == ReadingMode.listen;
    final bool masked = listenMode && !isVisibleInListen;
    final bool showEn =
        prefs.textDisplayMode != TextDisplayMode.cn ||
        (listenMode && isVisibleInListen);
    final bool showCn =
        prefs.textDisplayMode != TextDisplayMode.en && !listenMode;
    final double enSize = prefs.fontSize;
    final double cnSize = prefs.fontSize * 0.85;

    return Material(
      color: isActive
          ? scheme.primaryContainer.withValues(alpha: 0.45)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isActive ? scheme.primary : Colors.transparent,
                width: 3,
              ),
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
                width: 0.6,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(6, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              IconButton(
                tooltip: '播放本句',
                onPressed: onTap,
                icon: Icon(Icons.volume_up_outlined, size: 20),
                color: scheme.primary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: masked
                    ? _ListenMask(onShow: onShow)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (showEn)
                            Text(
                              sentence.en,
                              style: TextStyle(
                                fontSize: enSize,
                                height: 1.45,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: scheme.onSurface,
                              ),
                            ),
                          if (showEn && showCn && sentence.cn.isNotEmpty)
                            const SizedBox(height: 6),
                          if (showCn && sentence.cn.isNotEmpty)
                            Text(
                              sentence.cn,
                              style: TextStyle(
                                fontSize: cnSize,
                                height: 1.45,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListenMask extends StatelessWidget {
  const _ListenMask({required this.onShow});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      height: 42,
      padding: const EdgeInsets.only(left: 12, right: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 10),
          TextButton.icon(
            onPressed: onShow,
            icon: const Icon(Icons.visibility_outlined, size: 16),
            label: const Text('显示'),
            style: TextButton.styleFrom(
              foregroundColor: scheme.primary,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}
