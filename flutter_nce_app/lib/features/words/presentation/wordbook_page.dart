import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/tts/word_tts.dart';
import '../../lesson/application/lesson_providers.dart';
import '../../lesson/domain/playback_options.dart';
import '../application/wordbook_providers.dart';
import '../domain/wordbook_entry.dart';

/// 单词本页 `/words`：查看/搜索/朗读/移出收藏的单词。
class WordbookPage extends ConsumerStatefulWidget {
  const WordbookPage({super.key});

  @override
  ConsumerState<WordbookPage> createState() => _WordbookPageState();
}

class _WordbookPageState extends ConsumerState<WordbookPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _speak(WordbookEntry entry, Pronunciation accent) async {
    final WordTts tts = ref.read(wordTtsProvider);
    final bool ok = await tts.speakWord(
      word: entry.display,
      meaningCn: entry.meaningCn,
      pronunciation: accent,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              '未找到可用的语音朗读引擎：请下载「单词朗读」离线模型（约 175MB），或启用系统 TTS',
            ),
            action: SnackBarAction(
              label: '去下载',
              onPressed: () {
                if (mounted) context.push('/models');
              },
            ),
          ),
        );
    }
  }

  Future<void> _remove(WordbookEntry entry) async {
    await ref.read(wordbookRepositoryProvider).remove(entry.lemma);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('已移出单词本：${entry.display}')));
    }
  }

  Future<void> _clearAll() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('清空单词本？'),
        content: const Text('将移除所有收藏单词，不影响学习进度与练习记录。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(wordbookRepositoryProvider).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AsyncValue<List<WordbookEntry>> async = ref.watch(
      wordbookListProvider,
    );
    final Pronunciation accent = ref.watch(
      playbackPrefsProvider.select((p) => p.pronunciation),
    );
    final List<WordbookEntry> all =
        async.value ?? const <WordbookEntry>[];
    final String q = _query.trim().toLowerCase();
    final List<WordbookEntry> filtered = q.isEmpty
        ? all
        : all
              .where(
                (WordbookEntry e) =>
                    e.display.toLowerCase().contains(q) ||
                    e.lemma.toLowerCase().contains(q) ||
                    e.meaningCn.toLowerCase().contains(q),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('单词本${all.isEmpty ? '' : '（${all.length}）'}'),
        actions: <Widget>[
          if (all.isNotEmpty)
            IconButton(
              tooltip: '清空单词本',
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (String v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: '搜索单词或释义',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清空搜索',
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object e, StackTrace st) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '单词本加载失败：$e',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (_) {
                if (all.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.bookmark_border,
                            size: 56,
                            color: scheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text('单词本还是空的', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            '在课文「单词」Tab 点击单词或书签按钮即可收录到这里，\n之后可随时搜索、朗读与复习。',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      '没有找到匹配「${_query.trim()}」的单词',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final WordbookEntry e = filtered[index];
                    final String? phonetic = e.phoneticFor(
                      uk: accent == Pronunciation.uk,
                    );
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        e.display,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if ((phonetic != null &&
                                              phonetic.isNotEmpty) ||
                                          (e.pos != null &&
                                              e.pos!.isNotEmpty)) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Row(
                                          children: <Widget>[
                                            if (phonetic != null &&
                                                phonetic.isNotEmpty)
                                              Text(
                                                phonetic,
                                                style: theme
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: scheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            if (e.pos != null &&
                                                e.pos!.isNotEmpty) ...<Widget>[
                                              if (phonetic != null &&
                                                  phonetic.isNotEmpty)
                                                const SizedBox(width: 8),
                                              Text(
                                                e.pos!,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: scheme.primary,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: '朗读单词',
                                  onPressed: () => _speak(e, accent),
                                  icon: const Icon(
                                    Icons.volume_up_outlined,
                                    size: 22,
                                  ),
                                  color: scheme.primary,
                                ),
                                IconButton(
                                  tooltip: '移出单词本',
                                  onPressed: () => _remove(e),
                                  icon: const Icon(
                                    Icons.bookmark_remove_outlined,
                                    size: 22,
                                  ),
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              e.meaningCn,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.4,
                              ),
                            ),
                            if (e.exampleEn != null &&
                                e.exampleEn!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                '例：${e.exampleEn}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                            if (e.exampleCn != null &&
                                e.exampleCn!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                e.exampleCn!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
