import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../practice/application/practice_providers.dart';
import '../../../practice/application/practice_service.dart';
import '../../../practice/domain/practice_question.dart';
import '../../application/lesson_providers.dart';
import '../../domain/player_state.dart';
import 'lesson_toast.dart';

/// 课文页「练习」Tab：开始本课 10 题混合练习，或按题型开始专项练习。
class LessonPracticeTab extends ConsumerStatefulWidget {
  const LessonPracticeTab({
    super.key,
    required this.bookId,
    required this.lessonId,
    required this.indexLabel,
    required this.hasWords,
  });

  final int bookId;
  final int lessonId;
  final String indexLabel;
  final bool hasWords;

  @override
  ConsumerState<LessonPracticeTab> createState() => _LessonPracticeTabState();
}

class _LessonPracticeTabState extends ConsumerState<LessonPracticeTab> {
  bool _busy = false;

  Future<void> _start(QuestionType? type) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final LessonKey key = (bookId: widget.bookId, lessonId: widget.lessonId);
      if (ref.read(lessonPlayerProvider(key)).status == PlayerStatus.playing) {
        await ref.read(lessonPlayerProvider(key).notifier).pause();
      }
      final int id = await ref
          .read(practiceServiceProvider)
          .startLessonSession(
            bookId: widget.bookId,
            lessonId: widget.lessonId,
            onlyType: type,
            count: 5,
            originRoute: '/lesson/${widget.bookId}/${widget.lessonId}',
          );
      if (!mounted) return;
      unawaited(context.push('/practice/session/$id'));
    } catch (e) {
      if (mounted) {
        showLessonToast(
          context,
          e is PracticeException ? e.message : '无法开始练习：$e',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startShadowing() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final LessonKey key = (bookId: widget.bookId, lessonId: widget.lessonId);
      if (ref.read(lessonPlayerProvider(key)).status == PlayerStatus.playing) {
        await ref.read(lessonPlayerProvider(key).notifier).pause();
      }
      final detail = await ref
          .read(lessonRepositoryProvider)
          .loadLesson(widget.bookId, widget.lessonId);
      final sentences = detail.sentences
          .where((s) => s.en.trim().isNotEmpty)
          .toList();
      if (sentences.isEmpty) {
        if (mounted) {
          showLessonToast(context, '本课暂无可跟读句子，请重新导入资源包');
        }
        return;
      }
      if (!mounted) return;
      unawaited(
        context.push(
          '/shadowing/${widget.bookId}/${widget.lessonId}/${sentences.first.seq}',
        ),
      );
    } catch (e) {
      if (mounted) showLessonToast(context, '无法进入跟读练习：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.quiz_outlined, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      '第${widget.indexLabel}课 · 本课练习',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '混合练习共 10 题：词义选择 4 + 句子填空 3 + 听音选句 2 + 句子排序 1。'
                  '离线出题、即时批改，答错自动收录错题本。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _start(null),
                    icon: _busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow),
                    label: Text(_busy ? '正在准备题目…' : '开始混合练习（10 题）'),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!widget.hasWords) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '当前资源包未包含本课词表，词义选择 / 单词拼写 / 句子填空不可用；'
                    '请重新导入最新资源包（含词表）。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          '专项练习',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '选择单个题型集中训练（每类最多 5 题；中英互译含 4 对句子）',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final QuestionType type in QuestionType.values)
              ActionChip(
                label: Text(type.label),
                onPressed: _busy ? null : () => _start(type),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.record_voice_over_outlined,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '跟读练习（听原音 → 录音 → 评分）',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '逐句跟读：文本准确度（WER，0–60）+ 完整度（0–20）+ 流利度（0–20），'
                  '结果逐词高亮并可回放原音与自己的录音对比；需要麦克风权限与跟读评分模型。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _startShadowing,
                  icon: const Icon(Icons.mic_none),
                  label: const Text('进入跟读练习'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
