import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/practice_grader.dart';
import '../../domain/practice_question.dart';

/// 作答回调：[userAnswer] 用于回放/错题本展示，[score] 为 0..1。
typedef QuestionAnswerCallback =
    void Function(
      String userAnswer,
      bool isCorrect,
      double score, {
      bool usedHint,
    });

/// 按题型分发交互视图。
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.onAnswer,
    required this.onPlayAudio,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    switch (question.type) {
      case QuestionType.meaningChoice:
        return MeaningChoiceView(question: question, onAnswer: onAnswer);
      case QuestionType.spelling:
        return SpellingView(question: question, onAnswer: onAnswer);
      case QuestionType.cloze:
        return ClozeView(question: question, onAnswer: onAnswer);
      case QuestionType.listeningChoice:
        return ListeningChoiceView(
          question: question,
          onAnswer: onAnswer,
          onPlayAudio: onPlayAudio,
        );
      case QuestionType.sentenceOrder:
        return SentenceOrderView(question: question, onAnswer: onAnswer);
      case QuestionType.dictation:
        return DictationView(
          question: question,
          onAnswer: onAnswer,
          onPlayAudio: onPlayAudio,
        );
      case QuestionType.translationMatch:
        return TranslationMatchView(question: question, onAnswer: onAnswer);
    }
  }
}

// ---------------------------------------------------------------------------
// 1. 词义选择
// ---------------------------------------------------------------------------

class MeaningChoiceView extends StatelessWidget {
  const MeaningChoiceView({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Text(
                '选择正确的词义',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                question.prompt,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (question.subPrompt != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  question.subPrompt!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: String.fromCharCode(65 + i),
              text: question.options[i],
              onTap: () => onAnswer(
                question.options[i],
                i == question.correctIndex,
                i == question.correctIndex ? 1 : 0,
              ),
            ),
          ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.onTap,
  });

  final String label;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. 单词拼写（首字母提示可开关）
// ---------------------------------------------------------------------------

class SpellingView extends StatefulWidget {
  const SpellingView({super.key, required this.question, required this.onAnswer});

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;

  @override
  State<SpellingView> createState() => _SpellingViewState();
}

class _SpellingViewState extends State<SpellingView> {
  final TextEditingController _controller = TextEditingController();
  bool _showHint = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String input = _controller.text;
    if (input.trim().isEmpty) return;
    final bool correct = PracticeGrader.checkTextAnswer(widget.question, input);
    widget.onAnswer(
      input.trim(),
      correct,
      correct ? 1 : 0,
      usedHint: _showHint,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String answer = widget.question.answer;
    final String hint = answer.isEmpty
        ? ''
        : '${answer[0]}${'_' * (answer.length - 1)}（${answer.length} 个字母）';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '根据释义拼写单词',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Text(
                widget.question.prompt,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              if (widget.question.subPrompt != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  widget.question.subPrompt!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: '输入英文单词',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            TextButton.icon(
              onPressed: () => setState(() => _showHint = !_showHint),
              icon: Icon(
                _showHint ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
              ),
              label: Text(_showHint ? '隐藏首字母提示' : '首字母提示'),
            ),
          ],
        ),
        if (_showHint && hint.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '提示：$hint',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        FilledButton(
          onPressed: _submit,
          child: const Text('提交'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. 句子填空
// ---------------------------------------------------------------------------

class ClozeView extends StatefulWidget {
  const ClozeView({super.key, required this.question, required this.onAnswer});

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;

  @override
  State<ClozeView> createState() => _ClozeViewState();
}

class _ClozeViewState extends State<ClozeView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String input = _controller.text;
    if (input.trim().isEmpty) return;
    final bool correct = PracticeGrader.checkTextAnswer(widget.question, input);
    widget.onAnswer(input.trim(), correct, correct ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '填入句中缺失的单词',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            widget.question.prompt,
            style: theme.textTheme.titleMedium?.copyWith(
              height: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (widget.question.subPrompt != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            '提示：${widget.question.subPrompt}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: '输入缺失的单词',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _submit, child: const Text('提交')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. 听音选句
// ---------------------------------------------------------------------------

class ListeningChoiceView extends StatelessWidget {
  const ListeningChoiceView({
    super.key,
    required this.question,
    required this.onAnswer,
    required this.onPlayAudio,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;
  final VoidCallback onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Text(
                question.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onPlayAudio,
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('播放音频'),
              ),
              const SizedBox(height: 6),
              Text(
                '可重复播放，听完后选择你听到的句子',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: String.fromCharCode(65 + i),
              text: question.options[i],
              onTap: () => onAnswer(
                question.options[i],
                i == question.correctIndex,
                i == question.correctIndex ? 1 : 0,
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 5. 句子排序（点选词块，无需拖拽）
// ---------------------------------------------------------------------------

class SentenceOrderView extends StatefulWidget {
  const SentenceOrderView({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;

  @override
  State<SentenceOrderView> createState() => _SentenceOrderViewState();
}

class _SentenceOrderViewState extends State<SentenceOrderView> {
  final List<int> _selected = <int>[];

  bool get _allPlaced => _selected.length == widget.question.tokenPool.length;

  void _submit() {
    if (!_allPlaced) return;
    final List<String> built = <String>[
      for (final int i in _selected) widget.question.tokenPool[i],
    ];
    final bool correct = PracticeGrader.orderMatches(
      built,
      widget.question.answerTokens,
    );
    widget.onAnswer(built.join(' '), correct, correct ? 1 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<int> poolIndexes = <int>[
      for (int i = 0; i < widget.question.tokenPool.length; i++)
        if (!_selected.contains(i)) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          widget.question.prompt,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (widget.question.subPrompt != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            '参考译文：${widget.question.subPrompt}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        // 作答区
        Container(
          constraints: const BoxConstraints(minHeight: 76),
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: _selected.isEmpty
              ? Center(
                  child: Text(
                    '点击下方单词，按顺序组成句子',
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (int pos = 0; pos < _selected.length; pos++)
                      ActionChip(
                        label: Text(widget.question.tokenPool[_selected[pos]]),
                        onPressed: () =>
                            setState(() => _selected.removeAt(pos)),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        Text(
          '可选单词（点一下放入，再点已选词可撤回）',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final int i in poolIndexes)
              OutlinedButton(
                onPressed: () => setState(() => _selected.add(i)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 36),
                ),
                child: Text(widget.question.tokenPool[i]),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _allPlaced ? _submit : null,
          child: const Text('提交'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 6. 句子听写（按词判分）
// ---------------------------------------------------------------------------

class DictationView extends StatefulWidget {
  const DictationView({
    super.key,
    required this.question,
    required this.onAnswer,
    required this.onPlayAudio,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;
  final VoidCallback onPlayAudio;

  @override
  State<DictationView> createState() => _DictationViewState();
}

class _DictationViewState extends State<DictationView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String input = _controller.text.trim();
    if (input.isEmpty) return;
    final double score = PracticeGrader.dictationScore(
      input,
      widget.question.answer,
    );
    final bool correct = PracticeGrader.isDictationCorrect(score);
    widget.onAnswer(input, correct, score);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Text(
                widget.question.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: widget.onPlayAudio,
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('播放音频'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          minLines: 2,
          maxLines: 4,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: '写出你听到的英文句子',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _submit, child: const Text('提交')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 7. 中英互译配对
// ---------------------------------------------------------------------------

class TranslationMatchView extends StatefulWidget {
  const TranslationMatchView({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  final PracticeQuestion question;
  final QuestionAnswerCallback onAnswer;

  @override
  State<TranslationMatchView> createState() => _TranslationMatchViewState();
}

class _TranslationMatchViewState extends State<TranslationMatchView> {
  late final List<int> _enOrder;
  late final List<int> _cnOrder;
  final List<int> _matched = <int>[];
  int? _selectedEn;
  int? _selectedCn;
  int _mistakes = 0;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final int n = widget.question.pairs.length;
    final Random rng = Random(widget.question.id.hashCode & 0x7fffffff);
    _enOrder = List<int>.generate(n, (int i) => i)..shuffle(rng);
    _cnOrder = List<int>.generate(n, (int i) => i)..shuffle(rng);
  }

  void _tryMatch() {
    final int? en = _selectedEn;
    final int? cn = _selectedCn;
    if (en == null || cn == null) return;
    if (en == cn) {
      _matched.add(en);
      _selectedEn = null;
      _selectedCn = null;
      _error = false;
      if (_matched.length == widget.question.pairs.length) {
        final int total = widget.question.pairs.length;
        final bool correct = PracticeGrader.translationCorrect(_mistakes);
        final double score = PracticeGrader.translationScore(
          total,
          _mistakes,
        );
        widget.onAnswer(
          '配对完成（错误 $_mistakes 次）',
          correct,
          score,
        );
      }
    } else {
      _mistakes++;
      _selectedEn = null;
      _selectedCn = null;
      _error = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int remaining = widget.question.pairs.length - _matched.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '${widget.question.prompt}（剩余 $remaining 对）',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (_error) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            '配对错误，请重新选择',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.error,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  for (final int i in _enOrder)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PairTile(
                        text: widget.question.pairs[i].en,
                        matched: _matched.contains(i),
                        selected: _selectedEn == i,
                        onTap: _matched.contains(i)
                            ? null
                            : () {
                                setState(() {
                                  _selectedEn = _selectedEn == i ? null : i;
                                  _error = false;
                                });
                                _tryMatch();
                              },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                children: <Widget>[
                  for (final int i in _cnOrder)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PairTile(
                        text: widget.question.pairs[i].cn,
                        matched: _matched.contains(i),
                        selected: _selectedCn == i,
                        onTap: _matched.contains(i)
                            ? null
                            : () {
                                setState(() {
                                  _selectedCn = _selectedCn == i ? null : i;
                                  _error = false;
                                });
                                _tryMatch();
                              },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({
    required this.text,
    required this.matched,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool matched;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    Color bg = scheme.surfaceContainerHighest.withValues(alpha: 0.45);
    if (matched) bg = scheme.tertiaryContainer.withValues(alpha: 0.8);
    if (selected) bg = scheme.primaryContainer;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (matched)
                Padding(
                  padding: const EdgeInsets.only(right: 4, top: 1),
                  child: Icon(
                    Icons.check_circle,
                    size: 15,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
