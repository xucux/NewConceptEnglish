import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/practice_providers.dart';
import '../application/practice_service.dart';
import '../domain/practice_stats.dart';

/// 今日复习队列：/practice/review（到期词列表 + 开始复习）
class PracticeReviewPage extends ConsumerStatefulWidget {
  const PracticeReviewPage({super.key});

  @override
  ConsumerState<PracticeReviewPage> createState() => _PracticeReviewPageState();
}

class _PracticeReviewPageState extends ConsumerState<PracticeReviewPage> {
  bool _starting = false;

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startReview() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      final int? id = await ref
          .read(practiceServiceProvider)
          .startReviewSession(originRoute: '/practice/review');
      if (!mounted) return;
      if (id == null) {
        _toast('暂无到期复习词');
        setState(() => _starting = false);
        return;
      }
      context.push('/practice/session/$id');
    } catch (e) {
      if (!mounted) return;
      setState(() => _starting = false);
      _toast(e is PracticeException ? e.message : '无法开始复习：$e');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<DueReviewWord>> async = ref.watch(
      practiceDueProvider,
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回练习中心',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/practice'),
        ),
        title: const Text('今日复习'),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Text('加载失败：$error'),
        ),
        data: (List<DueReviewWord> words) {
          if (words.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.task_alt,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text('今日复习已完成', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      '没有到期的复习词：练习中作答过的单词会按 SM-2 间隔安排复习',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => context.go('/practice'),
                      child: const Text('去练习中心'),
                    ),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '共 ${words.length} 个到期词（按到期时间排序）',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _starting ? null : _startReview,
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(_starting ? '准备中…' : '开始复习'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: words.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final DueReviewWord item = words[index];
                    final word = item.word;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: <Widget>[
                                      Text(
                                        word.word,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if ((word.phonetic ?? '').isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 8,
                                          ),
                                          child: Text(
                                            word.phonetic!,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    word.meaningCn,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '已复习 ${item.reps} 次\n遗忘 ${item.lapses} 次',
                              textAlign: TextAlign.right,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
