import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/practice_audio_player.dart';
import '../application/practice_providers.dart';
import '../application/practice_service.dart';
import '../domain/practice_question.dart';
import '../domain/practice_session.dart';
import 'widgets/question_views.dart';

/// 答题页：/practice/session/:sessionId
///
/// 每题作答后立即落库（attempts / SM-2 / 错题本 / 会话状态），退出或杀进程后
/// 可从练习中心「继续上次练习」恢复。
class PracticeSessionPage extends ConsumerStatefulWidget {
  const PracticeSessionPage({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<PracticeSessionPage> createState() =>
      _PracticeSessionPageState();
}

class _PracticeSessionPageState extends ConsumerState<PracticeSessionPage> {
  PracticeSessionState? _session;
  PracticeAnswerRecord? _answer;
  PracticeAudioPlayer? _audio;
  bool _loading = true;
  bool _submitting = false;
  bool _finishing = false;
  String? _error;
  DateTime _questionStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _audio = ref.read(practiceAudioPlayerProvider);
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_audio?.stop());
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final PracticeSessionState? s = await ref
          .read(practiceServiceProvider)
          .loadSession(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _session = s;
        _loading = false;
        _error = s == null ? '练习记录不存在或已完成' : null;
        _answer = s == null || s.answers.isEmpty ? null : s.lastAnswer;
        _questionStart = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '加载练习失败：$e';
      });
    }
  }

  void _playAudio(PracticeAudio? audio) {
    if (audio == null) return;
    unawaited(_audio?.playSegment(audio));
  }

  Future<void> _submit(
    PracticeQuestion question,
    String userAnswer,
    bool isCorrect,
    double score, {
    bool usedHint = false,
  }) async {
    final PracticeSessionState? session = _session;
    if (session == null || _answer != null || _submitting) return;
    setState(() => _submitting = true);
    final int durationMs = DateTime.now()
        .difference(_questionStart)
        .inMilliseconds;
    try {
      final PracticeSessionState updated = await ref
          .read(practiceServiceProvider)
          .submitAnswer(
            session: session,
            userAnswer: userAnswer,
            isCorrect: isCorrect,
            score: score,
            durationMs: durationMs,
            usedHint: usedHint,
          );
      if (!mounted) return;
      setState(() {
        _session = updated;
        _answer = updated.lastAnswer;
        _submitting = false;
      });
      invalidatePracticeData(ref);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final String msg = e is PracticeException ? e.message : '$e';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('提交失败：$msg')));
    }
  }

  Future<void> _nextOrFinish() async {
    final PracticeSessionState? session = _session;
    if (session == null) return;
    if (!session.isCompleted) {
      setState(() {
        _answer = null;
        _questionStart = DateTime.now();
      });
      return;
    }
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      final PracticeSessionResult result = await ref
          .read(practiceServiceProvider)
          .finishSession(session);
      invalidatePracticeData(ref);
      if (!mounted) return;
      context.pushReplacement('/practice/result/${result.sessionId}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _finishing = false);
      final String msg = e is PracticeException ? e.message : '$e';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('结算失败：$msg')));
    }
  }

  Future<void> _confirmExit() async {
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('退出练习？'),
        content: const Text('当前进度会保留，可在「练习中心 → 继续上次练习」接着做。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('继续练习'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('退出'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      unawaited(_audio?.stop());
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/practice');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final PracticeSessionState? session = _session;
    final PracticeQuestion? question = session?.currentQuestion;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '退出练习',
          icon: const Icon(Icons.close),
          onPressed: _confirmExit,
        ),
        title: Text(session?.title ?? '练习'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || session == null
          ? _SessionError(
              message: _error ?? '练习记录不存在',
              onBack: () => context.go('/practice'),
            )
          : _buildBody(theme, session, question),
    );
  }

  Widget _buildBody(
    ThemeData theme,
    PracticeSessionState session,
    PracticeQuestion? question,
  ) {
    final PracticeAnswerRecord? answer = _answer;
    final int displayIndex = answer == null
        ? session.answers.length + 1
        : session.answers.length;
    final PracticeQuestion? feedbackQuestion = answer != null &&
            session.answers.isNotEmpty
        ? session.questions[session.answers.length - 1]
        : null;
    final double progress = session.total == 0
        ? 0
        : session.answers.length / session.total;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: <Widget>[
              Text(
                '第 $displayIndex / ${session.total} 题',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              if ((answer != null ? feedbackQuestion : question)
                  case final PracticeQuestion q)
                Chip(
                  label: Text(q.type.label),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  padding: EdgeInsets.zero,
                ),
              const Spacer(),
              if (answer != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      answer.isCorrect
                          ? Icons.check_circle
                          : Icons.cancel,
                      size: 16,
                      color: answer.isCorrect
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      answer.isCorrect ? '正确' : '错误',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: answer.isCorrect
                            ? theme.colorScheme.primary
                            : theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        LinearProgressIndicator(value: progress, minHeight: 4),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: answer != null && feedbackQuestion != null
                ? _FeedbackCard(question: feedbackQuestion, answer: answer)
                : question != null
                ? QuestionView(
                    key: ValueKey<String>(question.id),
                    question: question,
                    onAnswer:
                        (
                          String userAnswer,
                          bool isCorrect,
                          double score, {
                          bool usedHint = false,
                        }) => unawaited(
                          _submit(
                            question,
                            userAnswer,
                            isCorrect,
                            score,
                            usedHint: usedHint,
                          ),
                        ),
                    onPlayAudio: () => _playAudio(question.audio),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: answer == null
                ? const SizedBox(height: 4)
                : SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: (_submitting || _finishing)
                          ? null
                          : _nextOrFinish,
                      child: Text(session.isCompleted ? '查看结果' : '下一题'),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _SessionError extends StatelessWidget {
  const _SessionError({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onBack, child: const Text('返回练习中心')),
          ],
        ),
      ),
    );
  }
}

/// 作答后反馈卡：对错、正确答案、你的答案、得分（听写/配对）与解析/例句。
class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.question, required this.answer});

  final PracticeQuestion question;
  final PracticeAnswerRecord answer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = answer.isCorrect ? scheme.primary : scheme.error;
    final Color bg = answer.isCorrect
        ? scheme.primaryContainer.withValues(alpha: 0.35)
        : scheme.errorContainer.withValues(alpha: 0.5);
    final bool partial = answer.score > 0 && answer.score < 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    answer.isCorrect ? Icons.check_circle : Icons.cancel,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    answer.isCorrect ? '回答正确' : '回答错误',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  const Spacer(),
                  if (partial) ...<Widget>[
                    Text(
                      '得分 ${(answer.score * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              _KeyValue(label: '题目', value: _questionBrief(question)),
              const SizedBox(height: 8),
              _KeyValue(
                label: '你的答案',
                value: answer.userAnswer.trim().isEmpty
                    ? '（未作答）'
                    : answer.userAnswer,
              ),
              const SizedBox(height: 8),
              _KeyValue(label: '正确答案', value: question.correctAnswerText),
              if (question.explanation != null &&
                  question.explanation!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                _KeyValue(label: '解析', value: question.explanation!.trim()),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _questionBrief(PracticeQuestion q) {
    if (q.type == QuestionType.translationMatch) return q.prompt;
    if (q.type == QuestionType.meaningChoice) {
      return '${q.prompt}${q.subPrompt == null ? '' : '（${q.subPrompt}）'}';
    }
    return q.prompt;
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 66,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
