import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/practice_providers.dart';
import '../application/practice_service.dart';
import '../domain/practice_stats.dart';

/// 错题本：/practice/wrong（按册筛选、标记已掌握、错题重练）
class PracticeWrongPage extends ConsumerStatefulWidget {
  const PracticeWrongPage({super.key});

  @override
  ConsumerState<PracticeWrongPage> createState() => _PracticeWrongPageState();
}

class _PracticeWrongPageState extends ConsumerState<PracticeWrongPage> {
  int? _filterBookId;
  bool _starting = false;

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startWrongSession() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      final int? id = await ref
          .read(practiceServiceProvider)
          .startWrongSession(
            bookId: _filterBookId,
            originRoute: '/practice/wrong',
          );
      if (!mounted) return;
      if (id == null) {
        _toast('没有可重练的错题');
        return;
      }
      context.push('/practice/session/$id');
    } catch (e) {
      _toast(e is PracticeException ? e.message : '无法开始重练：$e');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _resolve(WrongQuestionItem item) async {
    await ref
        .read(practiceRepositoryProvider)
        .resolveWrongById(item.id, DateTime.now());
    invalidatePracticeData(ref);
    _toast('已标记为掌握');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<WrongQuestionItem>> async = ref.watch(
      practiceWrongProvider,
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回练习中心',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/practice'),
        ),
        title: const Text('错题本'),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Text('加载失败：$error'),
        ),
        data: (List<WrongQuestionItem> all) {
          if (all.isEmpty) {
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
                    Text('暂无错题', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      '练习中答错的题目会自动收录到这里，答对重练后自动移出',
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
          final Set<int> books = <int>{
            for (final WrongQuestionItem w in all)
              if (w.bookId > 0) w.bookId,
          };
          final List<WrongQuestionItem> items = _filterBookId == null
              ? all
              : all
                    .where((WrongQuestionItem w) => w.bookId == _filterBookId)
                    .toList();
          final int retryable = items
              .where((WrongQuestionItem w) => w.question != null)
              .length;
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          ChoiceChip(
                            label: Text('全部 ${all.length}'),
                            selected: _filterBookId == null,
                            onSelected: (_) =>
                                setState(() => _filterBookId = null),
                          ),
                          for (final int b in books.toList()..sort())
                            ChoiceChip(
                              label: Text('第$b册'),
                              selected: _filterBookId == b,
                              onSelected: (_) =>
                                  setState(() => _filterBookId = b),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: (_starting || retryable == 0)
                          ? null
                          : _startWrongSession,
                      icon: const Icon(Icons.replay, size: 18),
                      label: Text('错题重练（$retryable）'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final WrongQuestionItem item = items[index];
                    final PracticeQuestionViewData? view =
                        item.question == null
                        ? null
                        : PracticeQuestionViewData.fromQuestion(item);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .errorContainer
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.typeLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: theme
                                          .colorScheme
                                          .onErrorContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.bookId > 0
                                      ? '第${item.bookId}册 · 第${item.lessonId}课'
                                      : '',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '错 ${item.wrongCount} 次',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.error,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                view?.prompt ?? item.promptText,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            if (view != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4, right: 6),
                                child: Text(
                                  '正确答案：${view.correctAnswerText}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _resolve(item),
                                child: const Text('标记已掌握'),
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

/// 错题展示辅助：从 [WrongQuestionItem] 取题干与正确答案文本。
class PracticeQuestionViewData {
  const PracticeQuestionViewData({
    required this.prompt,
    required this.correctAnswerText,
  });

  final String prompt;
  final String correctAnswerText;

  static PracticeQuestionViewData fromQuestion(WrongQuestionItem item) {
    final q = item.question!;
    String prompt = q.prompt;
    if (q.type.name == 'meaningChoice') {
      prompt = '${q.prompt}${q.subPrompt == null ? '' : '（${q.subPrompt}）'}';
    }
    return PracticeQuestionViewData(
      prompt: prompt,
      correctAnswerText: q.correctAnswerText,
    );
  }
}
