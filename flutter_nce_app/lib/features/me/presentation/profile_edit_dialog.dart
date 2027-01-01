import 'package:flutter/material.dart';

import '../application/avatar_picker.dart';

/// 个人资料编辑结果。[avatarDataUrl] 为新选择的图片；[clearAvatar] 表示用户明确移除头像。
class ProfileEditResult {
  const ProfileEditResult({
    required this.nickname,
    this.avatarDataUrl,
    this.clearAvatar = false,
  });

  final String nickname;
  final String? avatarDataUrl;
  final bool clearAvatar;
}

/// 头像 + 昵称统一编辑弹窗（本地账户与云端账号共用）。
Future<ProfileEditResult?> showProfileEditDialog({
  required BuildContext context,
  required String title,
  required String initialNickname,
  required Widget avatarPreview,
  required Future<String?> Function() pickAvatar,
  bool cloud = false,
}) {
  return showDialog<ProfileEditResult>(
    context: context,
    builder: (BuildContext ctx) => _ProfileEditDialog(
      title: title,
      initialNickname: initialNickname,
      avatarPreview: avatarPreview,
      pickAvatar: pickAvatar,
      cloud: cloud,
    ),
  );
}

class _ProfileEditDialog extends StatefulWidget {
  const _ProfileEditDialog({
    required this.title,
    required this.initialNickname,
    required this.avatarPreview,
    required this.pickAvatar,
    required this.cloud,
  });

  final String title;
  final String initialNickname;
  final Widget avatarPreview;
  final Future<String?> Function() pickAvatar;
  final bool cloud;

  @override
  State<_ProfileEditDialog> createState() => _ProfileEditDialogState();
}

class _ProfileEditDialogState extends State<_ProfileEditDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialNickname,
  );
  String? _avatarDataUrl;
  bool _clearAvatar = false;
  bool _picking = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final String? dataUrl = await widget.pickAvatar();
      if (!mounted) return;
      if (dataUrl != null) {
        setState(() {
          _avatarDataUrl = dataUrl;
          _clearAvatar = false;
        });
      }
    } on AvatarException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = '选择头像失败，请重试');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _save() {
    Navigator.of(context).pop(
      ProfileEditResult(
        nickname: _controller.text.trim(),
        avatarDataUrl: _avatarDataUrl,
        clearAvatar: _clearAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                widget.avatarPreview,
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      OutlinedButton.icon(
                        key: const ValueKey<String>('profile-pick-avatar'),
                        onPressed: _picking ? null : _pick,
                        icon: _picking
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add_photo_alternate_outlined, size: 18),
                        label: const Text('更换头像'),
                      ),
                      TextButton(
                        key: const ValueKey<String>('profile-clear-avatar'),
                        onPressed: () => setState(() {
                          _avatarDataUrl = null;
                          _clearAvatar = true;
                        }),
                        child: const Text('移除'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey<String>('profile-nickname-field'),
              controller: _controller,
              autofocus: true,
              maxLength: 32,
              decoration: InputDecoration(
                labelText: '昵称',
                hintText: '例如：英语学习者',
                helperText: widget.cloud
                    ? '昵称与头像保存在云端，登录同一账号的其他设备自动同步'
                    : '本地资料仅在未登录时使用；登录云端账号后以云端资料为准',
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('profile-save'),
          onPressed: _save,
          child: const Text('保存'),
        ),
      ],
    );
  }
}
