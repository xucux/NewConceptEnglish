import 'package:flutter/material.dart';

import '../../domain/lesson_detail.dart';
import '../../domain/playback_options.dart';

/// 单词 Tab：展示本课词表（词、音标、词性/CEFR/标签、语境释义、例句、喇叭、单词本收藏）。
///
/// 喇叭点击朗读单词 + 中文释义（离线 Kokoro 模型优先，系统 TTS 兜底）；
/// 点击单词标题或书签按钮可收录/移出单词本。
class LessonWordsTab extends StatelessWidget {
  const LessonWordsTab({
    super.key,
    required this.words,
    required this.pronunciation,
    required this.fontSize,
    required this.onSpeakWord,
    required this.onToggleWordbook,
    this.bookmarkedLemmas = const <String>{},
    this.speakingLemma,
  });

  final List<LessonWord> words;
  final Pronunciation pronunciation;
  final double fontSize;
  final ValueChanged<LessonWord> onSpeakWord;
  final ValueChanged<LessonWord> onToggleWordbook;

  /// 已收录到单词本的 lemma 集合。
  final Set<String> bookmarkedLemmas;

  /// 正在合成/播放语音的单词 lemma（显示进度圈）。
  final String? speakingLemma;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (words.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.menu_book_outlined,
                size: 56,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text('暂无单词数据', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                '当前资源包未包含本课词表，请重新导入最新资源包（含词表）',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      itemCount: words.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final LessonWord item = words[index];
        final String? phonetic = pronunciation == Pronunciation.uk
            ? (item.word.phoneticUk ?? item.word.phoneticUs)
            : (item.word.phoneticUs ?? item.word.phoneticUk);
        final String? pos = item.word.pos;
        final String? cefr = item.word.cefr;
        final bool bookmarked = bookmarkedLemmas.contains(item.word.lemma);
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onToggleWordbook(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      item.word.display,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: fontSize + 6,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (bookmarked)
                                    Icon(
                                      Icons.bookmark,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                ],
                              ),
                              if ((phonetic != null &&
                                      phonetic.isNotEmpty) ||
                                  (pos != null && pos.isNotEmpty)) ...<Widget>[
                                const SizedBox(height: 2),
                                Row(
                                  children: <Widget>[
                                    if (phonetic != null &&
                                        phonetic.isNotEmpty)
                                      Text(
                                        phonetic,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              fontSize: 13,
                                            ),
                                      ),
                                    if (pos != null && pos.isNotEmpty) ...<Widget>[
                                      if (phonetic != null &&
                                          phonetic.isNotEmpty)
                                        const SizedBox(width: 8),
                                      Text(
                                        pos,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: bookmarked ? '移出单词本' : '收录到单词本',
                      onPressed: () => onToggleWordbook(item),
                      icon: Icon(
                        bookmarked
                            ? Icons.bookmark
                            : Icons.bookmark_add_outlined,
                        size: 22,
                      ),
                      color: theme.colorScheme.primary,
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      tooltip: '朗读单词',
                      onPressed: () => onSpeakWord(item),
                      icon: speakingLemma == item.word.lemma
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          : const Icon(Icons.volume_up_outlined, size: 22),
                      color: theme.colorScheme.primary,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                if (cefr != null || item.word.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        if (cefr != null && cefr.isNotEmpty)
                          _WordTag(label: 'CEFR $cefr', highlighted: true),
                        for (final String tag in item.word.tags.take(4))
                          _WordTag(
                            label: tag == 'recurring' ? '跨课复现' : tag,
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 6),
                  child: Text(
                    item.meaningCn,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: fontSize,
                      height: 1.4,
                    ),
                  ),
                ),
                if (item.exampleEn != null && item.exampleEn!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      '例：${item.exampleEn}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                if (item.exampleCn != null && item.exampleCn!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      item.exampleCn!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WordTag extends StatelessWidget {
  const _WordTag({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primaryContainer.withValues(alpha: 0.7)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: highlighted
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
