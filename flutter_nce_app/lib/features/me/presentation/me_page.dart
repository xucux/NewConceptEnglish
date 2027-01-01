import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../sync/application/sync_controller.dart';
import '../application/avatar_picker.dart';
import '../application/local_profile.dart';
import 'avatar_image.dart';
import 'profile_edit_dialog.dart';

/// 我的 Tab：账户头像 + 昵称（登录后取云端资料，未登录取本地资料）+ 一级菜单。
class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final LocalProfile profile = ref.watch(localProfileProvider);
    final SyncState? sync = ref.watch(syncControllerProvider).value;
    final bool cloud = sync != null && sync.loggedIn;
    final String displayName = cloud ? sync.displayName : profile.nickname;
    final String accountBadge = cloud
        ? (sync.enabled
              ? '云端账号 · ${sync.username}'
              : '云端账号（托管已关闭）· ${sync.username}')
        : '本地账户 · 数据仅保存在本机';
    final String token = readSyncToken(ref);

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
              name: displayName,
              badge: accountBadge,
              avatar: AvatarImage(
                key: const ValueKey<String>('me-avatar'),
                cloudUrl: cloud ? sync.user?.avatarUrl(sync.serverUrl) : null,
                token: token,
                localDataUrl: profile.avatarDataUrl,
                size: 64,
                semanticLabel: cloud ? '云端账号头像' : '本地账户头像',
              ),
              onEdit: () => _editProfile(context, ref),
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
                    subtitle: '可选：配置私有云服务端，注册登录并同步学习数据',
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
              '学习记录、录音与反馈默认仅保存在本机；开启「账号与同步」后可同步到自建服务器，'
              '头像与昵称随云端账号一起保存。',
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

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final LocalProfile local = ref.read(localProfileProvider);
    final SyncState? sync = ref.read(syncControllerProvider).value;
    final bool cloud = sync != null && sync.loggedIn;
    final String token = readSyncToken(ref);
    final ProfileEditResult? result = await showProfileEditDialog(
      context: context,
      title: cloud ? '编辑云端账号资料' : '编辑本地账户昵称',
      initialNickname: cloud ? sync.displayName : local.nickname,
      cloud: cloud,
      avatarPreview: AvatarImage(
        cloudUrl: cloud ? sync.user?.avatarUrl(sync.serverUrl) : null,
        token: token,
        localDataUrl: local.avatarDataUrl,
        size: 64,
      ),
      pickAvatar: pickAvatarDataUrl,
    );
    if (result == null || !context.mounted) return;
    if (cloud) {
      final bool ok = await ref.read(syncControllerProvider.notifier).updateProfile(
            nickname: result.nickname.isEmpty ? null : result.nickname,
            avatarDataUrl: result.avatarDataUrl,
            clearAvatar: result.clearAvatar,
          );
      if (!ok && context.mounted) {
        final String? err = ref.read(syncControllerProvider).value?.error;
        if (err != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(err)));
        }
      }
      return;
    }
    final LocalProfileController ctrl = ref.read(localProfileProvider.notifier);
    await ctrl.setNickname(result.nickname);
    if (result.avatarDataUrl != null || result.clearAvatar) {
      await ctrl.setAvatar(result.avatarDataUrl);
    }
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.badge,
    required this.avatar,
    required this.onEdit,
  });

  final String name;
  final String badge;
  final Widget avatar;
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
            avatar,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        key: const ValueKey<String>('me-edit-profile'),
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
