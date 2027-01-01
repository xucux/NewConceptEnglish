import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../sync/application/sync_controller.dart';
import '../application/local_profile.dart';

/// 我的 Tab：本地账户（SVG 头像 + 昵称）+ 一级菜单（单词本 / 学习统计 / 数据备份与恢复 / 设置）。
class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final LocalProfile profile = ref.watch(localProfileProvider);
    final SyncState? sync = ref.watch(syncControllerProvider).value;
    final String accountBadge = (sync != null && sync.loggedIn && sync.enabled)
        ? '云端托管 · ${sync.username}'
        : '本地账户 · 数据仅保存在本机';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: <Widget>[
            Text(
              '我的',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _ProfileCard(
              profile: profile,
              badge: accountBadge,
              onEdit: () => _editNickname(context, ref, profile.nickname),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Column(
                children: <Widget>[
                  _EntryTile(
                    icon: Icons.bookmark_outline,
                    title: '单词本',
                    subtitle: '收录的单词，随时搜索、朗读与复习',
                    route: '/words',
                  ),
                  Divider(),
                  _EntryTile(
                    icon: Icons.bar_chart_outlined,
                    title: '学习统计',
                    subtitle: '答题正确率、词量、错题与分册进度',
                    route: '/stats',
                  ),
                  Divider(),
                  _EntryTile(
                    icon: Icons.backup_outlined,
                    title: '数据备份与恢复',
                    subtitle: '本地导出/导入练习记录、单词本与设置',
                    route: '/backup',
                  ),
                  Divider(),
                  _EntryTile(
                    icon: Icons.cloud_outlined,
                    title: '账号与同步',
                    subtitle: '可选：开启服务端托管，跨设备同步学习数据',
                    route: '/sync',
                  ),
                  Divider(),
                  _EntryTile(
                    icon: Icons.settings_outlined,
                    title: '设置',
                    subtitle: '外观字体、播放、离线资源与模型、意见反馈、检查更新',
                    route: '/settings',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '学习记录、录音与反馈默认仅保存在本机；开启「账号与同步」后可同步到自建服务器。模型不随安装包分发。',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editNickname(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => _NicknameDialog(initial: current),
    );
    if (result != null) {
      await ref.read(localProfileProvider.notifier).setNickname(result);
    }
  }
}

class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog({required this.initial});

  final String initial;

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('编辑本地账户昵称'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
        decoration: const InputDecoration(
          labelText: '昵称',
          hintText: '例如：英语学习者',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (String v) => Navigator.of(context).pop(v),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.badge,
    required this.onEdit,
  });

  final LocalProfile profile;
  final String badge;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Row(
          children: <Widget>[
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SvgPicture.asset(
                'assets/avatar/local_avatar.svg',
                width: 64,
                height: 64,
                semanticsLabel: '本地账户头像',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          profile.nickname,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: '修改昵称',
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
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
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.route,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? route;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? sub = subtitle;
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(title),
      subtitle: sub == null
          ? null
          : Text(
              sub,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Icon(Icons.chevron_right, color: theme.colorScheme.outline),
      onTap: () {
        final String? target = route;
        if (target != null) {
          context.push(target);
        }
      },
    );
  }
}


