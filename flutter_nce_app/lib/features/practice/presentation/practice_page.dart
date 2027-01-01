import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../books/application/books_providers.dart';
import '../../books/domain/book.dart';
import '../../books/domain/lesson.dart';
import '../application/practice_providers.dart';
import '../application/practice_service.dart';
import '../domain/practice_session.dart';
import '../domain/practice_stats.dart';

/// 练习 Tab：每日目标、今日复习、错题本、继续练习、按课练习入口。
class PracticePage extends ConsumerStatefulWidget {
  const PracticePage({super.key});

  @override
  ConsumerState<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends ConsumerState<PracticePage> {
  int? _selectedBookId;
  bool _starting = false;

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refresh() async {
    ref.invalidate(practiceDashboardProvider);
    await ref.read(practiceDashboardProvider.future);
    if (_selectedBookId != null) {
      ref.invalidate(lessonsProvider(_selectedBookId!));
    }
  }

  Future<void> _startLesson(int bookId, int lessonId) async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      final int id = await ref
          .read(practiceServiceProvider)
          .startLessonSession(
            bookId: bookId,
            lessonId: lessonId,
            originRoute: '/practice',
          );
      if (!mounted) return;
      context.push('/practice/session/$id');
    } catch (e) {
      _toast(e is PracticeException ? e.message : '无法开始练习：$e');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _editGoals(DailyGoals current) async {
    DailyGoals draft = current;
    final DailyGoals? saved = await showDialog<DailyGoals>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            Widget dropdown({
              required String label,
              required int value,
              required List<int> options,
              required ValueChanged<int> onChanged,
              required String unit,
            }) {
              final List<int> items = options.contains(value)
                  ? options
                  : (<int>[value, ...options]..sort());
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    SizedBox(width: 84, child: Text(label)),
                    Expanded(
                      child: DropdownButton<int>(
                        key: ValueKey<String>('goal-$label'),
                        value: value,
                        isExpanded: true,
                        items: <DropdownMenuItem<int>>[
                          for (final int v in items)
                            DropdownMenuItem<int>(
                              value: v,
                              child: Text('$v $unit'),
                            ),
                        ],
                        onChanged: (int? v) {
                          if (v != null) onChanged(v);
                        },
                      ),
                    ),
                  ],
                ),
              );
            }

            return AlertDialog(
              title: const Text('调整每日目标'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  dropdown(
                    label: '新学词',
                    value: draft.newWords,
                    options: DailyGoals.newWordOptions,
                    unit: '词',
                    onChanged: (int v) => setDialogState(
                      () => draft = draft.copyWith(newWords: v),
                    ),
                  ),
                  dropdown(
                    label: '复习词',
                    value: draft.reviewWords,
                    options: DailyGoals.reviewWordOptions,
                    unit: '词',
                    onChanged: (int v) => setDialogState(
                      () => draft = draft.copyWith(reviewWords: v),
                    ),
                  ),
                  dropdown(
                    label: '完成课',
                    value: draft.lessons,
                    options: DailyGoals.lessonOptions,
                    unit: '课',
                    onChanged: (int v) => setDialogState(
                      () => draft = draft.copyWith(lessons: v),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(draft),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
    if (saved == null || !mounted) return;
    await ref.read(practiceServiceProvider).saveGoals(saved);
    ref.invalidate(practiceDashboardProvider);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<PracticeDashboard> async = ref.watch(
      practiceDashboardProvider,
    );

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) => _DashboardError(
            message: '$error',
            onRetry: () => ref.invalidate(practiceDashboardProvider),
          ),
          data: (PracticeDashboard dashboard) {
            final int? selectedBookId =
                _selectedBookId ??
                (dashboard.books.isNotEmpty
                    ? dashboard.books.first.bookId
                    : null);
            _selectedBookId = selectedBookId;
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                children: <Widget>[
                  _Header(
                    onStats: () {
                      invalidatePracticeData(ref);
                      context.push('/stats');
                    },
                  ),
                  const SizedBox(height: 14),
                  _GoalsCard(
                    progress: dashboard.progress,
                    goals: dashboard.goals,
                    onEdit: () => _editGoals(dashboard.goals),
                  ),
                  if (dashboard.activeSession != null) ...<Widget>[
                    const SizedBox(height: 12),
                    _ResumeCard(
                      session: dashboard.activeSession!,
                      onTap: () => context.push(
                        '/practice/session/${dashboard.activeSession!.id}',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _TaskCard(
                          icon: Icons.event_repeat,
                          title: '今日复习',
                          value: '${dashboard.dueCount}',
                          unit: '个到期词',
                          hint: dashboard.dueCount > 0
                              ? '按 SM-2 间隔复习'
                              : '暂无到期词',
                          onTap: () => context.push('/practice/review'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TaskCard(
                          icon: Icons.assignment_late_outlined,
                          title: '错题本',
                          value: '${dashboard.wrongCount}',
                          unit: '道未掌握',
                          hint: dashboard.wrongCount > 0 ? '重练并消除错题' : '错题已清空',
                          onTap: () => context.push('/practice/wrong'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '按课练习',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '选择册别与课次，自动生成 10 题混合练习（离线出题、即时批改）',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (dashboard.books.isEmpty)
                    _NoBooksCard(onImport: () => context.push('/downloads'))
                  else ...<Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final Book book in dashboard.books)
                          ChoiceChip(
                            label: Text('第${book.bookId}册'),
                            selected: selectedBookId == book.bookId,
                            onSelected: (_) => setState(
                              () => _selectedBookId = book.bookId,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (selectedBookId != null)
                      _LessonList(
                        bookId: selectedBookId,
                        busy: _starting,
                        onTapLesson: (Lesson lesson) =>
                            _startLesson(selectedBookId, lesson.id),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onStats});

  final VoidCallback onStats;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '练习中心',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '基于本课词表与句子离线出题，错题自动收录并按 SM-2 安排复习',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '学习统计',
          onPressed: onStats,
          icon: const Icon(Icons.bar_chart_outlined),
        ),
      ],
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({
    required this.progress,
    required this.goals,
    required this.onEdit,
  });

  final DailyProgress progress;
  final DailyGoals goals;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 14),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  '每日目标',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onEdit,
                  child: const Text('调整目标'),
                ),
              ],
            ),
            _GoalRow(
              label: '新学词',
              value: progress.newWords,
              goal: goals.newWords,
              unit: '词',
            ),
            const SizedBox(height: 10),
            _GoalRow(
              label: '复习词',
              value: progress.reviewWords,
              goal: goals.reviewWords,
              unit: '词',
            ),
            const SizedBox(height: 10),
            _GoalRow(
              label: '完成课',
              value: progress.lessonsCompleted,
              goal: goals.lessons,
              unit: '课',
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
  });

  final String label;
  final int value;
  final int goal;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double ratio = goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0);
    final bool done = value >= goal && goal > 0;
    return Row(
      children: <Widget>[
        SizedBox(width: 56, child: Text(label, style: theme.textTheme.bodySmall)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              if (done)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    Icons.check_circle,
                    size: 14,
                    color: theme.colorScheme.primary,
                  ),
                ),
              Text(
                '$value/$goal$unit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: done
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.session, required this.onTap});

  final PracticeSessionState session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Icon(Icons.play_circle_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '继续上次练习',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${session.title} · 已答 ${session.answeredCount}/${session.total} 题',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(unit, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                hint,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonList extends ConsumerWidget {
  const _LessonList({
    required this.bookId,
    required this.busy,
    required this.onTapLesson,
  });

  final int bookId;
  final bool busy;
  final ValueChanged<Lesson> onTapLesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<Lesson>> lessonsAsync = ref.watch(
      lessonsProvider(bookId),
    );
    return lessonsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (Object error, StackTrace stackTrace) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text('课次加载失败：$error'),
      ),
      data: (List<Lesson> lessons) {
        if (lessons.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('该册暂无课次，请确认资源包已导入'),
          );
        }
        return Column(
          children: <Widget>[
            for (final Lesson lesson in lessons)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    dense: true,
                    onTap: busy ? null : () => onTapLesson(lesson),
                    leading: SizedBox(
                      width: 56,
                      height: 36,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            lesson.indexText.isEmpty
                                ? '${lesson.id}'
                                : lesson.indexText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      lesson.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '共 ${lesson.sentenceCount} 句 · ${lesson.wordCount} 个词',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Icon(
                      Icons.play_circle_outline,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NoBooksCard extends StatelessWidget {
  const _NoBooksCard({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.inbox_outlined,
              size: 44,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 8),
            const Text('尚无课程资源，请先导入资源包'),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: onImport,
              child: const Text('前往离线资源管理'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('练习中心加载失败', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}
