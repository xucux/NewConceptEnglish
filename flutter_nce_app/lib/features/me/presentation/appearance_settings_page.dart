import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_appearance.dart';

/// 外观与字体设置页 `/settings/appearance`。
class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppAppearance appearance = ref.watch(appearanceProvider);
    final AppearanceController controller = ref.read(
      appearanceProvider.notifier,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('外观与字体')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          AppearanceCard(appearance: appearance, controller: controller),
        ],
      ),
    );
  }
}

/// 外观与字体：主题风格（默认/薄荷/书卷）、明暗模式、界面字体（系统默认/霞鹜文楷）。
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({
    super.key,
    required this.appearance,
    required this.controller,
  });

  final AppAppearance appearance;
  final AppearanceController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.palette_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  '外观与字体',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '实时生效',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _AppearanceLabel('主题风格'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                for (final AppThemeStyle style in AppThemeStyle.values)
                  Tooltip(
                    message: style.description,
                    child: ChoiceChip(
                      avatar: CircleAvatar(
                        backgroundColor: style.seedColor,
                        radius: 7,
                      ),
                      label: Text(style.label),
                      selected: appearance.style == style,
                      onSelected: (_) => controller.setStyle(style),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              appearance.style.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            const _AppearanceLabel('明暗模式'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                for (final ThemeMode mode in ThemeMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: appearance.themeMode == mode,
                    onSelected: (_) => controller.setThemeMode(mode),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const _AppearanceLabel('界面字体'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                for (final AppFontChoice font in AppFontChoice.values)
                  ChoiceChip(
                    label: Text(font.label),
                    selected: appearance.font == font,
                    onSelected: (_) => controller.setFont(font),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              appearance.font.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '字体与配色预览',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '新概念英语 · Lesson 1',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('Excuse me! 打扰一下！', style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppearanceLabel extends StatelessWidget {
  const _AppearanceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
