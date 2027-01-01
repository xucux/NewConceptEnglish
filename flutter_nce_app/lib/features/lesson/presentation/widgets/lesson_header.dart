import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../books/domain/lesson.dart';
import '../../domain/lesson_tab.dart';
import '../../domain/playback_options.dart';
import '../../domain/playback_preferences.dart';

/// 课文页顶部：渐变导航栏（返回 / 标题 / 文本显示模式 / 字号 / 搜索 / 设置）+ 句子·单词·练习 Tab。
class LessonHeader extends StatelessWidget {
  const LessonHeader({
    super.key,
    required this.lesson,
    required this.prefs,
    required this.effectivePronunciation,
    required this.activeTab,
    required this.onBack,
    required this.onToggleTextDisplay,
    required this.onOpenFontSize,
    required this.onOpenSearch,
    required this.onOpenSettings,
    required this.onTabChanged,
  });

  final Lesson lesson;
  final PlaybackPreferences prefs;
  final Pronunciation effectivePronunciation;
  final LessonTab activeTab;
  final VoidCallback onBack;
  final VoidCallback onToggleTextDisplay;
  final VoidCallback onOpenFontSize;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenSettings;
  final ValueChanged<LessonTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final String indexLabel = lesson.indexText.isNotEmpty
        ? lesson.indexText
        : '${lesson.id}';
    final String voiceLabel =
        effectivePronunciation == Pronunciation.uk ? '英' : '美';

    // 顶部配色跟随主题风格（默认蓝 / 薄荷绿 / 书卷陶土），不再写死蓝紫渐变。
    final NcePalette palette =
        Theme.of(context).extension<NcePalette>() ?? NcePalette.fallback;
    final Color fg = palette.onHeader;
    final Color accent = palette.headerAccent;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.headerGradient,
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: <Widget>[
            // 柔和光斑装饰，增加层次但不干扰文字
            Positioned(
              top: -78,
              right: -36,
              child: _Glow(size: 196, color: accent.withValues(alpha: 0.18)),
            ),
            Positioned(
              top: 78,
              right: 132,
              child: _Glow(size: 84, color: fg.withValues(alpha: 0.07)),
            ),
            Positioned(
              bottom: -96,
              left: -56,
              child: _Glow(size: 176, color: fg.withValues(alpha: 0.08)),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 52,
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: '返回',
                          onPressed: onBack,
                          icon: Icon(Icons.arrow_back, color: fg),
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                'Lesson $indexLabel（$voiceLabel）',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (lesson.title.isNotEmpty)
                                Text(
                                  lesson.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: fg.withValues(alpha: 0.82),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Tooltip(
                          message: '切换文本显示',
                          child: InkWell(
                            onTap: onToggleTextDisplay,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: fg.withValues(alpha: 0.12),
                                border: Border.all(
                                  color: fg.withValues(alpha: 0.45),
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                prefs.textDisplayMode.label,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        _HeaderIconButton(
                          icon: Icons.format_size,
                          tooltip: '字体大小',
                          color: fg,
                          onTap: onOpenFontSize,
                        ),
                        _HeaderIconButton(
                          icon: Icons.search,
                          tooltip: '搜索句子',
                          color: fg,
                          onTap: onOpenSearch,
                        ),
                        _HeaderIconButton(
                          icon: Icons.settings_outlined,
                          tooltip: '设置',
                          color: fg,
                          onTap: onOpenSettings,
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      children: <Widget>[
                        _TabButton(
                          label: '句子',
                          icon: Icons.format_list_bulleted,
                          color: fg,
                          active: activeTab == LessonTab.sentences,
                          onTap: () => onTabChanged(LessonTab.sentences),
                        ),
                        _TabButton(
                          label: '单词',
                          icon: Icons.menu_book_outlined,
                          color: fg,
                          active: activeTab == LessonTab.words,
                          onTap: () => onTabChanged(LessonTab.words),
                        ),
                        _TabButton(
                          label: '练习',
                          icon: Icons.edit_outlined,
                          color: fg,
                          active: activeTab == LessonTab.practice,
                          onTap: () => onTabChanged(LessonTab.practice),
                        ),
                      ],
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
}

/// 顶部渐变上的柔和光斑。
class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 21),
      color: color,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color contentColor = active
        ? color
        : color.withValues(alpha: 0.74);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 17, color: contentColor),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: contentColor,
                      fontSize: active ? 14 : 13,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Container(
                width: 22,
                height: 3,
                decoration: BoxDecoration(
                  color: active ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
