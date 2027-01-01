import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/tts/word_tts.dart';
import '../../books/application/books_providers.dart';
import '../../books/domain/lesson.dart';
import '../../words/application/wordbook_providers.dart';
import '../../words/data/wordbook_repository.dart';
import '../../words/domain/wordbook_entry.dart';
import '../application/lesson_providers.dart';
import '../application/player_controller.dart';
import '../domain/lesson_detail.dart';
import '../domain/lesson_tab.dart';
import '../domain/playback_options.dart';
import '../domain/playback_preferences.dart';
import '../domain/player_state.dart';
import 'widgets/lesson_header.dart';
import 'widgets/lesson_practice_tab.dart';
import 'widgets/lesson_sheets.dart';
import 'widgets/lesson_toast.dart';
import 'widgets/lesson_words_tab.dart';
import 'widgets/player_bar.dart';
import 'widgets/sentence_list.dart';

/// 课文页：播放内核 + 句子/单词/练习三 Tab + 播放条 + 搜索/字号/设置。
class LessonPage extends ConsumerWidget {
  const LessonPage({
    super.key,
    required this.bookId,
    required this.lessonId,
    this.autoPlay = false,
    this.initialTab = LessonTab.sentences,
  });

  final int bookId;
  final int lessonId;
  final bool autoPlay;
  final LessonTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LessonKey key = (bookId: bookId, lessonId: lessonId);
    final AsyncValue<LessonDetail> detailAsync = ref.watch(
      lessonDetailProvider(key),
    );

    return detailAsync.when(
      loading: () => _PageScaffold(
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (Object error, StackTrace stackTrace) => _PageScaffold(
        body: _LessonErrorView(
          message: error is LessonLoadException ? error.message : '$error',
          onRetry: () => ref.invalidate(lessonDetailProvider(key)),
          onBack: () => _leavePage(context),
        ),
      ),
      data: (LessonDetail detail) => _LessonView(
        lessonKey: key,
        detail: detail,
        autoPlay: autoPlay,
        initialTab: initialTab,
      ),
    );
  }
}

void _leavePage(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/books');
  }
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _leavePage(context),
        ),
        title: const Text('课文'),
      ),
      body: body,
    );
  }
}

class _LessonErrorView extends StatelessWidget {
  const _LessonErrorView({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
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
            Text('未找到课文数据', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
            const SizedBox(height: 6),
            TextButton(onPressed: onBack, child: const Text('返回上一页')),
          ],
        ),
      ),
    );
  }
}

class _LessonView extends ConsumerStatefulWidget {
  const _LessonView({
    required this.lessonKey,
    required this.detail,
    required this.autoPlay,
    required this.initialTab,
  });

  final LessonKey lessonKey;
  final LessonDetail detail;
  final bool autoPlay;
  final LessonTab initialTab;

  @override
  ConsumerState<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends ConsumerState<_LessonView> {
  late LessonTab _tab;
  late final List<GlobalKey> _sentenceKeys;
  late final ScrollController _scrollController;
  late final WordTts _wordTts;
  final Set<int> _visibleSentences = <int>{};
  String? _speakingLemma;

  LessonKey get _key => widget.lessonKey;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _sentenceKeys = List<GlobalKey>.generate(
      widget.detail.sentences.length,
      (_) => GlobalKey(),
    );
    _scrollController = ScrollController();
    _wordTts = ref.read(wordTtsProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.autoPlay) {
        ref.read(lessonPlayerProvider(_key).notifier).requestAutoPlay();
      }
    });
  }

  @override
  void dispose() {
    unawaited(_wordTts.stop());
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // 单词朗读（离线 Kokoro 模型优先，系统 TTS 兜底；失败不回退课文句子音频）
  // ---------------------------------------------------------------------------

  Future<void> _speakWord(LessonWord item) async {
    final LessonPlayerController controller = ref.read(
      lessonPlayerProvider(_key).notifier,
    );
    if (ref.read(lessonPlayerProvider(_key)).status == PlayerStatus.playing) {
      await controller.pause();
    }
    if (!mounted) return;
    // 用实际生效的发音口音（仅美音资源包时选英音也会回退美音）
    final Pronunciation accent = ref
        .read(lessonPlayerProvider(_key))
        .effectivePronunciation;
    setState(() => _speakingLemma = item.word.lemma);
    try {
      final bool spoken = await _wordTts.speakWord(
        word: item.word.display,
        meaningCn: item.meaningCn,
        pronunciation: accent,
      );
      if (spoken || !mounted) return;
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
    } finally {
      if (mounted && _speakingLemma == item.word.lemma) {
        setState(() => _speakingLemma = null);
      }
    }
  }

  Future<void> _toggleWordbook(LessonWord item) async {
    final WordbookRepository repo = ref.read(wordbookRepositoryProvider);
    try {
      final bool added = await repo.toggle(
        WordbookEntry.fromLessonWord(
          item,
          bookId: _key.bookId,
          lessonId: _key.lessonId,
        ),
      );
      if (!mounted) return;
      showLessonToast(context, added ? '已收录到单词本：${item.word.display}' : '已移出单词本');
    } catch (_) {
      if (!mounted) return;
      showLessonToast(context, '单词本暂不可用，请稍后重试');
    }
  }

  // ---------------------------------------------------------------------------
  // 自动跟随 / 搜索定位
  // ---------------------------------------------------------------------------

  void _followSentence(int index, {bool force = false}) {
    if (!force && _tab != LessonTab.sentences) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (index < 0 || index >= _sentenceKeys.length) return;
      final BuildContext? ctx = _sentenceKeys[index].currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.35,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 导航：上一课 / 下一课 / 返回
  // ---------------------------------------------------------------------------

  Future<List<Lesson>> _loadLessons() async {
    final List<Lesson> cached =
        ref.read(lessonsProvider(_key.bookId)).value ?? const <Lesson>[];
    if (cached.isNotEmpty) return cached;
    try {
      return await ref.read(lessonsProvider(_key.bookId).future);
    } catch (_) {
      return const <Lesson>[];
    }
  }

  Future<void> _goPreviousLesson() async {
    final List<Lesson> lessons = await _loadLessons();
    if (!mounted) return;
    final int idx = lessons.indexWhere(
      (Lesson l) => l.id == widget.detail.lesson.id,
    );
    if (idx > 0) {
      final Lesson target = lessons[idx - 1];
      context.pushReplacement('/lesson/${_key.bookId}/${target.id}');
    } else {
      showLessonToast(context, '已经是第一课');
    }
  }

  Future<void> _goNextLesson({bool autoPlay = false}) async {
    final List<Lesson> lessons = await _loadLessons();
    if (!mounted) return;
    final int idx = lessons.indexWhere(
      (Lesson l) => l.id == widget.detail.lesson.id,
    );
    if (idx >= 0 && idx < lessons.length - 1) {
      final Lesson target = lessons[idx + 1];
      final String location = Uri(
        path: '/lesson/${_key.bookId}/${target.id}',
        queryParameters: autoPlay ? <String, String>{'autoplay': '1'} : null,
      ).toString();
      context.pushReplacement(location);
    } else {
      showLessonToast(context, '已经是最后一课');
    }
  }

  // ---------------------------------------------------------------------------
  // 搜索 / 设置
  // ---------------------------------------------------------------------------

  Future<void> _openSearch() async {
    final int? selected = await showSentenceSearchSheet(
      context: context,
      sentences: widget.detail.sentences,
      prefs: ref.read(playbackPrefsProvider),
    );
    if (selected == null || !mounted) return;
    if (_tab != LessonTab.sentences) {
      setState(() => _tab = LessonTab.sentences);
    }
    _followSentence(selected, force: true);
    unawaited(
      ref.read(lessonPlayerProvider(_key).notifier).playSentence(selected),
    );
  }

  void _onTabChanged(LessonTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    if (tab == LessonTab.sentences &&
        ref.read(playbackPrefsProvider).autoFollowMode ==
            AutoFollowMode.follow) {
      final int current = ref.read(lessonPlayerProvider(_key)).currentIndex;
      _followSentence(current, force: true);
    }
  }

  // ---------------------------------------------------------------------------
  // 构建
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final PlaybackPrefsNotifier prefsNotifier = ref.read(
      playbackPrefsProvider.notifier,
    );
    final PlaybackPreferences prefs = ref.watch(playbackPrefsProvider);
    final LessonPlayerController controller = ref.read(
      lessonPlayerProvider(_key).notifier,
    );
    final Pronunciation effectiveVoice = ref.watch(
      lessonPlayerProvider(_key).select(
        (LessonPlayerState s) => s.effectivePronunciation,
      ),
    );
    final int activeIndex = ref.watch(
      lessonPlayerProvider(_key).select((LessonPlayerState s) => s.currentIndex),
    );
    final String? errorMessage = ref.watch(
      lessonPlayerProvider(_key).select(
        (LessonPlayerState s) => s.status == PlayerStatus.error
            ? (s.errorMessage ?? '播放出错')
            : null,
      ),
    );

    // 当前句变化 → 自动跟随滚动（只在句子切换时触发，不随 50ms 位置流滚动）
    ref.listen<int>(
      lessonPlayerProvider(_key).select((LessonPlayerState s) => s.currentIndex),
      (int? prev, int next) {
        if (prev == next) return;
        if (prefs.autoFollowMode == AutoFollowMode.follow) {
          _followSentence(next);
        }
      },
    );
    // 一次性提示 → 轻提示
    ref.listen<int>(
      lessonPlayerProvider(
        _key,
      ).select((LessonPlayerState s) => s.messageTick),
      (int? prev, int next) {
        final String? msg = ref.read(lessonPlayerProvider(_key)).message;
        if (msg != null && msg.isNotEmpty) showLessonToast(context, msg);
      },
    );
    // 自动续集：整课播完 → 切下一课并自动播放
    ref.listen<int>(
      lessonPlayerProvider(
        _key,
      ).select((LessonPlayerState s) => s.autoContinueTick),
      (int? prev, int next) {
        if ((prev ?? 0) != next) {
          unawaited(_goNextLesson(autoPlay: true));
        }
      },
    );
    // 切换到听读模式时清空已「显示」的句子
    ref.listen<ReadingMode>(
      playbackPrefsProvider.select((PlaybackPreferences p) => p.readingMode),
      (ReadingMode? prev, ReadingMode next) {
        if (prev != null && next == ReadingMode.listen) {
          _visibleSentences.clear();
        }
      },
    );
    // 开始播放课文音频时停止正在进行的单词朗读，避免叠音
    ref.listen<PlayerStatus>(
      lessonPlayerProvider(_key).select((LessonPlayerState s) => s.status),
      (PlayerStatus? prev, PlayerStatus next) {
        if (next == PlayerStatus.playing && prev != PlayerStatus.playing) {
          unawaited(_wordTts.stop());
        }
      },
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: <Widget>[
          LessonHeader(
            lesson: widget.detail.lesson,
            prefs: prefs,
            effectivePronunciation: effectiveVoice,
            activeTab: _tab,
            onBack: () => _leavePage(context),
            onToggleTextDisplay: prefsNotifier.toggleTextDisplay,
            onOpenFontSize: () => showFontSizeSheet(context),
            onOpenSearch: _openSearch,
            onOpenSettings: () => showPlaybackSettingsSheet(context),
            onTabChanged: _onTabChanged,
          ),
          if (errorMessage != null)
            Container(
              width: double.infinity,
              color: scheme.errorContainer,
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.error_outline,
                    size: 18,
                    color: scheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(lessonPlayerProvider(_key)),
                    child: const Text('重试'),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildTabContent(prefs, effectiveVoice, activeIndex, controller)),
          PlayerBar(
            lessonKey: _key,
            onPreviousLesson: () => unawaited(_goPreviousLesson()),
            onNextLesson: () => unawaited(_goNextLesson()),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    PlaybackPreferences prefs,
    Pronunciation effectiveVoice,
    int activeIndex,
    LessonPlayerController controller,
  ) {
    switch (_tab) {
      case LessonTab.sentences:
        return SentenceList(
          sentences: widget.detail.sentences,
          itemKeys: _sentenceKeys,
          controller: _scrollController,
          prefs: prefs,
          activeIndex: activeIndex,
          visibleInListen: _visibleSentences,
          onTapSentence: (int index) => unawaited(controller.playSentence(index)),
          onToggleVisible: (int index) {
            setState(() {
              if (!_visibleSentences.add(index)) {
                _visibleSentences.remove(index);
              }
            });
          },
        );
      case LessonTab.words:
        final Set<String> bookmarked = ref.watch(wordbookLemmasProvider);
        return LessonWordsTab(
          words: widget.detail.words,
          pronunciation: effectiveVoice,
          fontSize: prefs.fontSize,
          bookmarkedLemmas: bookmarked,
          speakingLemma: _speakingLemma,
          onSpeakWord: (LessonWord item) => unawaited(_speakWord(item)),
          onToggleWordbook: (LessonWord item) =>
              unawaited(_toggleWordbook(item)),
        );
      case LessonTab.practice:
        return LessonPracticeTab(
          bookId: _key.bookId,
          lessonId: _key.lessonId,
          indexLabel: widget.detail.lesson.indexText.isEmpty
              ? '${widget.detail.lesson.id}'
              : widget.detail.lesson.indexText,
          hasWords: widget.detail.words.isNotEmpty,
        );
    }
  }
}
