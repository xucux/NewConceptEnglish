import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/lesson_providers.dart';
import '../../domain/playback_options.dart';
import '../../domain/playback_preferences.dart';
import '../../domain/sentence.dart';
import 'lesson_toast.dart';

// ---------------------------------------------------------------------------
// 设置面板（发音 / 阅读模式 / 播完后 / 自动跟随 / 句首预卷）
// ---------------------------------------------------------------------------

/// 播放设置内容区：课文页设置弹层与 `/settings/playback` 共用。
class PlaybackSettingsPanel extends ConsumerWidget {
  const PlaybackSettingsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlaybackPreferences prefs = ref.watch(playbackPrefsProvider);
    final PlaybackPrefsNotifier notifier = ref.read(
      playbackPrefsProvider.notifier,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SettingsSection(
          title: '发音选择',
          description: '选择英式发音或美式发音（仅美音资源包自动回退美音）。',
          children: <Widget>[
            _OptionChip(
              label: '英式发音',
              selected: prefs.pronunciation == Pronunciation.uk,
              onTap: () => notifier.setPronunciation(Pronunciation.uk),
            ),
            _OptionChip(
              label: '美式发音',
              selected: prefs.pronunciation == Pronunciation.us,
              onTap: () => notifier.setPronunciation(Pronunciation.us),
            ),
          ],
        ),
        _SettingsSection(
          title: '阅读模式',
          description: '连读：自动播放下一句；点读：只播放当前句；听读：遮盖英文连播整篇。',
          children: <Widget>[
            for (final ReadingMode mode in ReadingMode.values)
              _OptionChip(
                label: mode.label,
                selected: prefs.readingMode == mode,
                onTap: () => notifier.setReadingMode(mode),
              ),
          ],
        ),
        _SettingsSection(
          title: '播完后',
          description: '单句循环：每句播完重播本句；整篇循环：播完回到第一句；自动续集：播完自动进入下一课。',
          children: <Widget>[
            for (final AfterPlaybackMode mode in AfterPlaybackMode.values)
              _OptionChip(
                label: mode.label,
                selected: prefs.afterPlaybackMode == mode,
                onTap: () => notifier.setAfterPlaybackMode(mode),
              ),
          ],
        ),
        _SettingsSection(
          title: '自动跟随',
          description: '播放时自动滚动定位到当前句子。',
          children: <Widget>[
            for (final AutoFollowMode mode in AutoFollowMode.values)
              _OptionChip(
                label: mode.label,
                selected: prefs.autoFollowMode == mode,
                onTap: () => notifier.setAutoFollowMode(mode),
              ),
          ],
        ),
        _SettingsSection(
          title: '句首预卷',
          description: '每句从起点前 100ms 开始播放，减少句首吞字（默认关闭）。',
          children: <Widget>[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('100ms 预卷'),
              value: prefs.preRollMs > 0,
              onChanged: (bool value) =>
                  notifier.setPreRollMs(value ? 100 : 0),
            ),
          ],
        ),
        _SettingsSection(
          title: '智能对齐校准',
          description: '默认开启（无需模型）：播放经过句间静音时自动修正细微时间偏移，3 句内收敛；偏移过大时提示对齐异常。',
          children: <Widget>[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('运行时静音区间校准'),
              value: prefs.smartCalibrate,
              onChanged: notifier.setSmartCalibrate,
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? scheme.primary
          : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(Icons.check, size: 15, color: scheme.onPrimary),
                ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showPlaybackSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
              child: Row(
                children: <Widget>[
                  Text(
                    '设置',
                    style: Theme.of(sheetContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: PlaybackSettingsPanel(),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// 倍速选择
// ---------------------------------------------------------------------------

Future<void> showSpeedSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => const _SpeedSheet(),
  );
}

class _SpeedSheet extends ConsumerWidget {
  const _SpeedSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double current = ref.watch(
      playbackPrefsProvider.select((PlaybackPreferences p) => p.speed),
    );
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '选择播放倍速',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final double speed in PlaybackPreferences.speedOptions)
                ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: speed == current,
                  selectedTileColor: scheme.primaryContainer.withValues(
                    alpha: 0.5,
                  ),
                  title: Text(formatSpeed(speed)),
                  trailing: speed == current
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: () {
                    ref.read(playbackPrefsProvider.notifier).setSpeed(speed);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 字体大小
// ---------------------------------------------------------------------------

Future<void> showFontSizeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => const _FontSizeSheet(),
  );
}

class _FontSizeSheet extends ConsumerWidget {
  const _FontSizeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double fontSize = ref.watch(
      playbackPrefsProvider.select((PlaybackPreferences p) => p.fontSize),
    );
    final PlaybackPrefsNotifier notifier = ref.read(
      playbackPrefsProvider.notifier,
    );
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '字体大小',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                const Text('小'),
                Expanded(
                  child: Slider(
                    value: fontSize.clamp(
                      PlaybackPreferences.minFontSize,
                      PlaybackPreferences.maxFontSize,
                    ),
                    min: PlaybackPreferences.minFontSize,
                    max: PlaybackPreferences.maxFontSize,
                    divisions: 12,
                    label: fontSize.round().toString(),
                    onChanged: notifier.setFontSize,
                  ),
                ),
                const Text('大'),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Preview Text 预览文本',
                style: TextStyle(fontSize: fontSize),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 本课搜索
// ---------------------------------------------------------------------------

Future<int?> showSentenceSearchSheet({
  required BuildContext context,
  required List<Sentence> sentences,
  required PlaybackPreferences prefs,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => _SentenceSearchSheet(
      sentences: sentences,
      prefs: prefs,
    ),
  );
}

class _SentenceSearchSheet extends StatefulWidget {
  const _SentenceSearchSheet({
    required this.sentences,
    required this.prefs,
  });

  final List<Sentence> sentences;
  final PlaybackPreferences prefs;

  @override
  State<_SentenceSearchSheet> createState() => _SentenceSearchSheetState();
}

class _SentenceSearchSheetState extends State<_SentenceSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<({int index, Sentence sentence})> get _results {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return const <({int index, Sentence sentence})>[];
    final List<({int index, Sentence sentence})> out =
        <({int index, Sentence sentence})>[];
    for (int i = 0; i < widget.sentences.length; i++) {
      final Sentence s = widget.sentences[i];
      if (s.en.toLowerCase().contains(q) || s.cn.toLowerCase().contains(q)) {
        out.add((index: i, sentence: s));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<({int index, Sentence sentence})> results = _results;
    final bool hasQuery = _query.trim().isNotEmpty;
    final Size screen = MediaQuery.sizeOf(context);
    final bool showEn =
        widget.prefs.textDisplayMode != TextDisplayMode.cn;
    final bool showCn =
        widget.prefs.textDisplayMode != TextDisplayMode.en;

    return SizedBox(
      height: screen.height * 0.86,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
            child: Row(
              children: <Widget>[
                IconButton(
                  tooltip: '关闭搜索',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: '搜索句子...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      filled: true,
                      fillColor: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (String value) {
                      setState(() => _query = value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: !hasQuery
                ? _SearchHint(
                    icon: Icons.search,
                    text: '输入关键词开始搜索',
                  )
                : results.isEmpty
                ? _SearchHint(
                    icon: Icons.search_off,
                    text: '未找到匹配的句子',
                  )
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int i) {
                      final ({int index, Sentence sentence}) hit =
                          results[i];
                      return InkWell(
                        onTap: () => Navigator.of(context).pop(hit.index),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.volume_up_outlined,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    if (showEn)
                                      Text(
                                        hit.sentence.en,
                                        style: TextStyle(
                                          fontSize: widget.prefs.fontSize,
                                          height: 1.4,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    if (showEn && showCn) const SizedBox(height: 4),
                                    if (showCn)
                                      Text(
                                        hit.sentence.cn,
                                        style: TextStyle(
                                          fontSize:
                                              widget.prefs.fontSize * 0.85,
                                          height: 1.4,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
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
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 56, color: scheme.outline),
          const SizedBox(height: 10),
          Text(
            text,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// 播放设置独立页（/settings/playback）使用的轻提示封装（与课文页一致）。
void showSettingsToast(BuildContext context, String message) {
  showLessonToast(context, message);
}
