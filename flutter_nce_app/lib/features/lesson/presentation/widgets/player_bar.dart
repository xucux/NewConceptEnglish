import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/lesson_providers.dart';
import '../../application/player_controller.dart';
import '../../domain/playback_options.dart';
import '../../domain/playback_preferences.dart';
import '../../domain/player_state.dart';
import 'lesson_sheets.dart';
import 'lesson_toast.dart';

/// 底部播放控制条：
/// 阅读模式循环（连读/点读/听读）、上一课、上一句、播放/暂停、下一句、下一课、倍速。
class PlayerBar extends ConsumerWidget {
  const PlayerBar({
    super.key,
    required this.lessonKey,
    required this.onPreviousLesson,
    required this.onNextLesson,
  });

  final LessonKey lessonKey;
  final VoidCallback onPreviousLesson;
  final VoidCallback onNextLesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (PlayerStatus, int, int, int) player = ref.watch(
      lessonPlayerProvider(lessonKey).select(
        (LessonPlayerState s) =>
            (s.status, s.positionMs, s.durationMs, s.currentIndex),
      ),
    );
    final PlayerStatus status = player.$1;
    final int positionMs = player.$2;
    final int durationMs = player.$3;
    final ReadingMode readingMode = ref.watch(
      playbackPrefsProvider.select((PlaybackPreferences p) => p.readingMode),
    );
    final double speed = ref.watch(
      playbackPrefsProvider.select((PlaybackPreferences p) => p.speed),
    );
    final LessonPlayerController controller = ref.read(
      lessonPlayerProvider(lessonKey).notifier,
    );
    final double progress = durationMs > 0
        ? (positionMs / durationMs).clamp(0.0, 1.0)
        : 0.0;
    final bool loading =
        status == PlayerStatus.idle || status == PlayerStatus.loading;
    final bool playing = status == PlayerStatus.playing;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
            width: 0.6,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LinearProgressIndicator(
              value: progress,
              minHeight: 2,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  IconButton(
                    tooltip: '阅读模式：${readingMode.label}',
                    onPressed: () {
                      ref
                          .read(playbackPrefsProvider.notifier)
                          .cycleReadingMode();
                      final ReadingMode next = ref
                          .read(playbackPrefsProvider)
                          .readingMode;
                      showLessonToast(context, '${next.label}模式');
                    },
                    icon: Icon(_modeIcon(readingMode), size: 22),
                    color: readingMode == ReadingMode.continuous
                        ? scheme.onSurfaceVariant
                        : scheme.primary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  _BarIconButton(
                    icon: Icons.keyboard_double_arrow_left,
                    tooltip: '上一课',
                    onTap: onPreviousLesson,
                  ),
                  _BarIconButton(
                    icon: Icons.skip_previous,
                    tooltip: '上一句',
                    onTap: controller.playPrevious,
                  ),
                  Tooltip(
                    message: playing ? '暂停' : '播放',
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: const CircleBorder(),
                        ),
                        onPressed: loading ? null : controller.togglePlay,
                        child: loading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : Icon(
                                playing ? Icons.pause : Icons.play_arrow,
                                size: 28,
                              ),
                      ),
                    ),
                  ),
                  _BarIconButton(
                    icon: Icons.skip_next,
                    tooltip: '下一句',
                    onTap: controller.playNext,
                  ),
                  _BarIconButton(
                    icon: Icons.keyboard_double_arrow_right,
                    tooltip: '下一课',
                    onTap: onNextLesson,
                  ),
                  Tooltip(
                    message: '播放倍速',
                    child: TextButton(
                      onPressed: () => showSpeedSheet(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: const Size(44, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        formatSpeed(speed),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: speed == PlaybackPreferences.defaultSpeed
                              ? scheme.onSurfaceVariant
                              : scheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _modeIcon(ReadingMode mode) {
    return switch (mode) {
      ReadingMode.continuous => Icons.play_circle_outline,
      ReadingMode.point => Icons.touch_app_outlined,
      ReadingMode.listen => Icons.headphones_outlined,
    };
  }
}

class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      color: scheme.onSurfaceVariant,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      visualDensity: VisualDensity.compact,
    );
  }
}
