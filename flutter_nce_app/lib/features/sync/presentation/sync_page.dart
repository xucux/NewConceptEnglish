import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/sync_controller.dart';

/// 账号与同步 `/sync`：可选开启服务端托管（默认关闭，数据仅在本机）。
class SyncPage extends ConsumerStatefulWidget {
  const SyncPage({super.key});

  @override
  ConsumerState<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends ConsumerState<SyncPage> {
  final TextEditingController _urlCtrl = TextEditingController();
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final SyncState? s = await ref.read(syncControllerProvider.future);
      if (!mounted || s == null) return;
      setState(() {
        _seeded = true;
        _urlCtrl.text = s.serverUrl;
        _userCtrl.text = s.username;
      });
      unawaited(ref.read(syncControllerProvider.notifier).autoSync());
    });
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  String _fmtTime(int? ms) {
    if (ms == null || ms <= 0) return '尚未同步';
    final DateTime t = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
  }

  Future<void> _saveUrl() async {
    FocusScope.of(context).unfocus();
    await ref.read(syncControllerProvider.notifier).saveServerUrl(_urlCtrl.text);
    if (!mounted) return;
    final SyncState? s = ref.read(syncControllerProvider).value;
    if (s != null && s.serverUrl.isNotEmpty) {
      _urlCtrl.text = s.serverUrl;
    }
  }

  Future<void> _loginOrRegister({required bool register}) async {
    FocusScope.of(context).unfocus();
    final SyncController c = ref.read(syncControllerProvider.notifier);
    if (register) {
      await c.register(_userCtrl.text, _passCtrl.text);
    } else {
      await c.login(_userCtrl.text, _passCtrl.text);
    }
    _passCtrl.clear();
  }

  Future<void> _deleteAccount() async {
    final String? password = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => const _DeleteAccountDialog(),
    );
    if (password != null && mounted) {
      await ref.read(syncControllerProvider.notifier).deleteAccount(password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AsyncValue<SyncState> async = ref.watch(syncControllerProvider);
    final SyncState s = async.value ?? const SyncState();
    final SyncController c = ref.read(syncControllerProvider.notifier);
    final bool busy = s.busy;
    if (!_seeded && s.serverUrl.isNotEmpty) {
      _seeded = true;
      _urlCtrl.text = s.serverUrl;
      if (_userCtrl.text.isEmpty) _userCtrl.text = s.username;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('账号与同步')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          if (busy) const LinearProgressIndicator(minHeight: 2),
          _StatusCard(
            state: s,
            fmtTime: _fmtTime,
            onToggle: busy ? null : (bool v) => c.setEnabled(v),
          ),
          const SizedBox(height: 16),
          Text(
            '服务端地址',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextField(
                    key: const ValueKey<String>('sync-url-field'),
                    controller: _urlCtrl,
                    enabled: !busy,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: '服务端地址',
                      hintText: 'http://192.168.1.10:8080',
                      helperText: '填写自建后端的 base 地址（协议+主机+端口，不带路径）；\n与「离线资源」里填的 manifest.json 地址是同一台服务器',
                      helperMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      FilledButton(
                        key: const ValueKey<String>('sync-save-url'),
                        onPressed: busy ? null : _saveUrl,
                        child: const Text('保存地址'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const ValueKey<String>('sync-test-btn'),
                        onPressed: busy ? null : c.testConnection,
                        child: const Text('测试连接'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '账号',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: s.loggedIn ? _buildLoggedIn(s, c) : _buildLoggedOut(s, c),
            ),
          ),
          if (s.error != null) ...<Widget>[
            const SizedBox(height: 12),
            _Banner(
              key: const ValueKey<String>('sync-error'),
              icon: Icons.error_outline,
              color: scheme.error,
              text: s.error!,
            ),
          ],
          if (s.message != null) ...<Widget>[
            const SizedBox(height: 12),
            _Banner(
              key: const ValueKey<String>('sync-message'),
              icon: Icons.check_circle_outline,
              color: scheme.primary,
              text: s.message!,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            '同步说明\n'
            '· 仅当开启「云端托管」并登录后才会把数据上传到你填写的服务器；关闭时与本机离线使用完全一致。\n'
            '· 同步范围：学习进度、学习会话、单词复习、练习作答、错题本、练习会话、跟读评分、单词本，共 8 项。\n'
            '· 不同步：外观/播放等设备偏好、资源包与模型文件、跟读录音文件、下载记录。\n'
            '· 冲突处理：同一条记录以更新时间较新的版本为准；删除会以墓碑同步到其他设备。\n'
            '· 退出登录或注销账号不会删除本机学习数据；更换服务端地址会清空本机登录态与同步游标。\n'
            '· 服务端地址与登录令牌保存在本机应用私有目录；请使用自己信任的服务器（公网建议 HTTPS）。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedOut(SyncState s, SyncController c) {
    final bool busy = s.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('sync-username-field'),
          controller: _userCtrl,
          enabled: !busy,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: '用户名',
            helperText: '3-32 位字母、数字或下划线',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey<String>('sync-password-field'),
          controller: _passCtrl,
          enabled: !busy,
          obscureText: true,
          onSubmitted: (_) => _loginOrRegister(register: false),
          decoration: const InputDecoration(
            labelText: '密码',
            helperText: '6-128 位；忘记密码无法找回，请牢记',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            FilledButton(
              key: const ValueKey<String>('sync-login-btn'),
              onPressed: busy ? null : () => _loginOrRegister(register: false),
              child: const Text('登录'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              key: const ValueKey<String>('sync-register-btn'),
              onPressed: busy ? null : () => _loginOrRegister(register: true),
              child: const Text('注册并登录'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '尚未登录。注册即在该服务器创建新账号并自动登录；仅填写并使用自己信任的服务器。',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLoggedIn(SyncState s, SyncController c) {
    final bool busy = s.busy;
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(s.username),
          subtitle: Text(
            s.enabled ? '云端托管已开启' : '云端托管已关闭（开启后才会同步）',
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              key: const ValueKey<String>('sync-now-btn'),
              onPressed: busy ? null : () => c.syncNow(),
              icon: const Icon(Icons.sync, size: 18),
              label: const Text('立即同步'),
            ),
            OutlinedButton(
              key: const ValueKey<String>('sync-logout-btn'),
              onPressed: busy ? null : c.logout,
              child: const Text('退出登录'),
            ),
            TextButton(
              key: const ValueKey<String>('sync-delete-btn'),
              onPressed: busy ? null : _deleteAccount,
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              child: const Text('注销云端账号'),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _pwd = TextEditingController();

  @override
  void dispose() {
    _pwd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('注销云端账号？'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '注销后服务器上的账号与全部同步数据将被永久删除，无法恢复；\n'
            '本机学习数据会保留，但不再上传。请输入密码确认：',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey<String>('sync-delete-password'),
            controller: _pwd,
            obscureText: true,
            decoration: const InputDecoration(labelText: '密码'),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('sync-delete-confirm'),
          onPressed: () => Navigator.of(context).pop(_pwd.text),
          child: const Text('确认注销'),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.state,
    required this.fmtTime,
    required this.onToggle,
  });

  final SyncState state;
  final String Function(int?) fmtTime;
  final ValueChanged<bool>? onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Column(
        children: <Widget>[
          SwitchListTile(
            key: const ValueKey<String>('sync-toggle'),
            secondary: Icon(
              state.enabled ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              color: state.enabled ? scheme.primary : scheme.onSurfaceVariant,
            ),
            title: const Text('开启用户信息服务端托管'),
            subtitle: Text(
              state.enabled
                  ? '学习数据会同步到：${state.serverUrl.isEmpty ? '未填写服务端地址' : state.serverUrl}'
                  : '关闭时所有数据仅保存在本机，不会上传',
            ),
            value: state.enabled,
            onChanged: onToggle,
          ),
          const Divider(height: 1),
          ListTile(
            dense: true,
            leading: const Icon(Icons.schedule_outlined, size: 20),
            title: Text('上次同步：${fmtTime(state.lastSyncAtMs)}'),
            subtitle: Text(
              state.loggedIn
                  ? '账号：${state.username} · 同步游标 rev ${state.lastRev}'
                  : '未登录${state.serverUrl.isEmpty ? '' : ' · 服务端 ${state.serverUrl}'}',
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
