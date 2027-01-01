import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/network/resource_source.dart';
import '../../../core/storage/storage_providers.dart';
import '../../downloads/application/downloads_controller.dart';
import '../application/version_check.dart';

/// 设置一级菜单 `/settings`：顶部金刚区（常用入口）+ 下方二级菜单（学习/偏好/支持与关于）。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          const _SectionLabel('常用功能'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                mainAxisSpacing: 6,
                childAspectRatio: 0.9,
                children: <Widget>[
                  _QuickTile(
                    icon: Icons.palette_outlined,
                    label: '外观字体',
                    onTap: () => context.push('/settings/appearance'),
                  ),
                  _QuickTile(
                    icon: Icons.play_circle_outline,
                    label: '播放设置',
                    onTap: () => context.push('/settings/playback'),
                  ),
                  _QuickTile(
                    icon: Icons.download_outlined,
                    label: '离线资源',
                    onTap: () => context.push('/downloads'),
                  ),
                  _QuickTile(
                    icon: Icons.psychology_outlined,
                    label: '模型中心',
                    onTap: () => context.push('/models'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('学习与资源'),
          Card(
            child: Column(
              children: <Widget>[
                _SettingsTile(
                  icon: Icons.bookmark_outline,
                  title: '单词本',
                  subtitle: '收藏的单词与朗读',
                  onTap: () => context.push('/words'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.bar_chart_outlined,
                  title: '学习统计',
                  subtitle: '答题正确率、词量、错题与分册进度',
                  onTap: () => context.push('/stats'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.download_outlined,
                  title: '离线资源管理',
                  subtitle: '资源地址、GitHub 镜像、分册下载、本地 zip 导入、离线模型',
                  onTap: () => context.push('/downloads'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.psychology_outlined,
                  title: '模型中心',
                  subtitle: '实时对齐 / 跟读评分模型下载与校验',
                  onTap: () => context.push('/models'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.backup_outlined,
                  title: '数据备份与恢复',
                  subtitle: '导出/导入练习记录、单词本与设置',
                  onTap: () => context.push('/backup'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.cloud_outlined,
                  title: '账号与同步',
                  subtitle: '可选：开启服务端托管，注册登录后同步学习数据（默认仅本机）',
                  onTap: () => context.push('/sync'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('偏好'),
          Card(
            child: Column(
              children: <Widget>[
                _SettingsTile(
                  icon: Icons.palette_outlined,
                  title: '外观与字体',
                  subtitle: '主题风格（默认/薄荷/书卷）、明暗模式、霞鹜文楷字体',
                  onTap: () => context.push('/settings/appearance'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.play_circle_outline,
                  title: '播放设置',
                  subtitle: '发音、阅读模式、自动跟随、智能校准',
                  onTap: () => context.push('/settings/playback'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('支持与关于'),
          Card(
            child: Column(
              children: <Widget>[
                _SettingsTile(
                  icon: Icons.chat_bubble_outline,
                  title: '意见反馈',
                  subtitle: '问题与建议（离线保存 / 可复制）',
                  onTap: () => context.push('/feedback'),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.description_outlined,
                  title: '用户协议与隐私说明',
                  subtitle: '资源来源、数据本地存储与可选云端托管、评分说明',
                  onTap: () => context.push('/agreement'),
                ),
                const Divider(),
                const _VersionCheckTile(),
                const Divider(),
                _SettingsTile(
                  icon: Icons.code_outlined,
                  title: '开源许可',
                  subtitle: 'Flutter、drift、just_audio、sherpa-onnx、Kokoro、开源字体等',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: kAppName,
                    applicationVersion: kAppVersion,
                  ),
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.info_outline,
                  title: '关于应用',
                  subtitle: '$kAppName $kAppVersion',
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) => AlertDialog(
                      title: const Text('关于应用'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('$kAppName  $kAppVersion'),
                          const SizedBox(height: 8),
                          Text(
                            '默认本地账户模式：学习记录、练习记录、单词本与录音均仅保存在本机；\n'
                            '可在「设置 → 账号与同步」开启云端托管，把学习数据同步到你自己填写的服务器；\n'
                            '离线资源包、端侧 ASR 模型与单词朗读语音模型需自行下载导入，模型不随安装包分发；\n'
                            '内置开源字体：霞鹜文楷、阿里巴巴普惠体、思源黑体、思源宋体、得意黑；\n'
                            '字体与组件许可详见「开源许可」。',
                            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('知道了'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '本地账户 · 默认仅保存在本机（可开启云端托管）',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.75),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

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
      onTap: onTap,
    );
  }
}

/// 检查更新：对比本地版本与资源服务 manifest 的 `minAppVersion` / `latestAppVersion`。
class _VersionCheckTile extends ConsumerStatefulWidget {
  const _VersionCheckTile();

  @override
  ConsumerState<_VersionCheckTile> createState() => _VersionCheckTileState();
}

class _VersionCheckTileState extends ConsumerState<_VersionCheckTile> {
  bool _checking = false;

  Future<void> _check() async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      SharedPreferences prefs;
      try {
        prefs = ref.read(sharedPreferencesProvider);
      } catch (_) {
        prefs = await SharedPreferences.getInstance();
      }
      final String url = readResourceSource(prefs).effectiveManifestUrl;
      const VersionCheckService service = DefaultVersionCheckService();
      final VersionCheckResult result = await service.check(
        currentVersion: kAppVersion,
        manifestUrl: url,
        fetchManifestJson: (String u) async {
          try {
            return await ref.read(resourceApiProvider).fetchManifestRaw(u);
          } catch (_) {
            return null;
          }
        },
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (BuildContext ctx) => AlertDialog(
          title: const Text('检查更新'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(result.message),
              if (result.status ==
                  VersionCheckStatus.updateAvailable) ...<Widget>[
                const SizedBox(height: 8),
                const Text('请通过新的安装包升级（应用不强制更新）。'),
              ],
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        Icons.system_update_outlined,
        color: theme.colorScheme.primary,
      ),
      title: const Text('检查更新'),
      subtitle: Text(
        '当前版本 $kAppVersion',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: _checking
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.chevron_right, color: theme.colorScheme.outline),
      onTap: _check,
    );
  }
}
