import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/practice_providers.dart';
import '../domain/practice_stats.dart';

/// 学习统计页：/stats（答题/正确率/词量/待复习/错题/7 天趋势/分册进度/最近练习）
class PracticeStatsPage extends ConsumerWidget {
  const PracticeStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<PracticeStats> async = ref.watch(practiceStatsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('学习统计')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Text('加载失败：$error'),
        ),
        data: (PracticeStats stats) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(practiceStatsProvider);
              await ref.read(practiceStatsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: <Widget>[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    _StatCard(label: '累计答题', value: '${stats.totalAttempts}', unit: '题'),
                    _StatCard(
                      label: '总正确率',
                      value: '${(stats.accuracy * 100).round()}',
                      unit: '%',
                    ),
                    _StatCard(label: '已学词', value: '${stats.wordsLearned}', unit: '词'),
                    _StatCard(
                      label: '复习跟踪',
                      value: '${stats.wordsTracked}',
                      unit: '词',
                    ),
                    _StatCard(label: '待复习', value: '${stats.wordsDue}', unit: '词'),
                    _StatCard(
                      label: '未掌握错题',
                      value: '${stats.wrongUnresolved}',
                      unit: '道',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  '最近 7 天',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    child: _WeekBars(days: stats.last7Days),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '分册学习进度',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: stats.books.isEmpty
                        ? const Text('暂无课程数据')
                        : Column(
                            children: <Widget>[
                              for (final BookProgress b in stats.books) ...<Widget>[
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        b.name,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    Text(
                                      '${b.completedLessons}/${b.totalLessons} 课',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: b.ratio,
                                    minHeight: 7,
                                    backgroundColor:
                                        theme.colorScheme.surfaceContainerHighest,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '最近练习',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: stats.recentSessions.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: Text('暂无练习记录'),
                          )
                        : Column(
                            children: <Widget>[
                              for (final SessionStat s
                                  in stats.recentSessions.take(5))
                                ListTile(
                                  dense: true,
                                  title: Text(_sessionLabel(s.type)),
                                  subtitle: Text(_formatTime(s.startedAt)),
                                  trailing: Text(
                                    s.finishedAt == null
                                        ? '未完成'
                                        : '${s.correct}/${s.total}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _sessionLabel(String type) {
    return switch (type) {
      'lesson' => '本课练习',
      'review' => '今日复习',
      'wrong' => '错题重练',
      'drill' => '专项练习',
      _ => type,
    };
  }

  static String _formatTime(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.month}/${t.day} ${two(t.hour)}:${two(t.minute)}';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 16 * 2 - 10) / 2,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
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
                  const SizedBox(width: 3),
                  Text(unit, style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days});

  final List<DayStat> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int maxAttempts = days.fold<int>(
      0,
      (int m, DayStat d) => d.attempts > m ? d.attempts : m,
    );
    final int total = days.fold<int>(0, (int s, DayStat d) => s + d.attempts);
    return Column(
      children: <Widget>[
        SizedBox(
          height: 90,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final DayStat d in days)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          d.attempts > 0 ? '${d.attempts}' : '',
                          style: const TextStyle(fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: maxAttempts == 0
                              ? 4
                              : 4 + 52 * (d.attempts / maxAttempts),
                          decoration: BoxDecoration(
                            color: d.attempts > 0
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day.month}/${d.day.day}',
                          style: TextStyle(
                            fontSize: 9,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '近 7 天共答题 $total 题',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
