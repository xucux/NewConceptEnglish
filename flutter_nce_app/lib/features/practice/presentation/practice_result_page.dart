import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/practice_providers.dart';
import '../application/practice_service.dart';
import '../domain/practice_session.dart';

/// 练习结果页：/practice/result/:sessionId
class PracticeResultPage extends ConsumerStatefulWidget {
  const PracticeResultPage({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<PracticeResultPage> createState() => _PracticeResultPageState();
}

class _PracticeResultPageState extends ConsumerState<PracticeResultPage> {
  PracticeSessionResult? _result;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final PracticeSessionResult? r = await ref
          .read(practiceServiceProvider)
          .loadResult(widget.sessionId);
      invalidatePracticeData(ref);
      if (!mounted) return;
      setState(() {
        _result = r;
        _loading = false;
        _error = r == null ? '成绩单不存在或已失效' : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '加载成绩单失败：$e';
      });
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _leave() {
    final PracticeSessionResult? r = _result;
    final String target = (r == null || r.originRoute.isEmpty)
        ? '/practice'
        : r.originRoute;
    context.go(target);
  }

  Future<void> _retry() async {
    final PracticeSessionResult? r = _result;
    if (r == null || _busy) return;
    setState(() => _busy = true);
    try {
      final PracticeService service = ref.read(practiceServiceProvider);
      int? id;
      switch (r.type) {
        case PracticeSessionType.lesson:
        case PracticeSessionType.drill:
          id = await service.startLessonSession(
            bookId: r.bookId,
            lessonId: r.lessonId,
            onlyType: r.drillType,
            count: 5,
            originRoute: r.originRoute,
          );
        case PracticeSessionType.review:
          id = await service.startReviewSession(originRoute: r.originRoute);
        case PracticeSessionType.wrong:
          id = await service.startWrongSession(originRoute: r.originRoute);
      }
      if (!mounted) return;
      if (id == null) {
        setState(() => _busy = false);
        _toast(
          r.type == PracticeSessionType.review ? '暂无到期复习词' : '暂无需要重练的错题',
        );
        return;
      }
      context.pushReplacement('/practice/session/$id');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast(e is PracticeException ? e.message : '$e');
    }
  }

  String _retryLabel(PracticeSessionResult r) {
    if (r.type == PracticeSessionType.review) return '再复习一组';
    if (r.type == PracticeSessionType.wrong) return '再练错题';
    return '再练一组';
  }

  String _returnLabel(PracticeSessionResult r) {
    if (r.originRoute.startsWith('/lesson/')) return '返回课文';
    if (r.originRoute.startsWith('/practice/review')) return '返回复习队列';
    if (r.originRoute.startsWith('/practice/wrong')) return '返回错题本';
    return '返回练习中心';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final PracticeSessionResult? result = _result;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: '返回',
          icon: const Icon(Icons.close),
          onPressed: _leave,
        ),
        title: const Text('练习结果'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : result == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline,
                      size: 56,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(_error ?? '成绩单不存在'),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => context.go('/practice'),
                      child: const Text('返回练习中心'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                    child: Column(
                      children: <Widget>[
                        Text(
                          result.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: 112,
                          height: 112,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 112,
                                height: 112,
                                child: CircularProgressIndicator(
                                  value: result.score.clamp(0.0, 1.0),
                                  strokeWidth: 9,
                                  backgroundColor: theme
                                      .colorScheme
                                      .surfaceContainerHighest,
                                ),
                              ),
                              Text(
                                '${result.accuracyPercent}%',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '答对 ${result.correct} / ${result.total} 题',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '用时 ${_formatDuration(result.durationMs)} · ${_typeLabel(result.type)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (result.wrongItems.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.emoji_events_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '全部答对，太棒了！',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...<Widget>[
                  Text(
                    '错题回顾（${result.wrongItems.length}）',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final PracticeWrongItem item in result.wrongItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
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
                                          .withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.type.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: theme
                                            .colorScheme
                                            .onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.prompt,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '你的答案：${item.userAnswer.isEmpty ? '（未作答）' : item.userAnswer}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '正确答案：${item.correctAnswer}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : _retry,
                  icon: const Icon(Icons.replay),
                  label: Text(_retryLabel(result)),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _busy ? null : _leave,
                  child: Text(_returnLabel(result)),
                ),
              ],
            ),
    );
  }

  static String _formatDuration(int ms) {
    final int secs = (ms / 1000).round();
    final int m = secs ~/ 60;
    final int s = secs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String _typeLabel(PracticeSessionType type) {
    return switch (type) {
      PracticeSessionType.lesson => '本课练习',
      PracticeSessionType.review => '今日复习',
      PracticeSessionType.wrong => '错题重练',
      PracticeSessionType.drill => '专项练习',
    };
  }
}
