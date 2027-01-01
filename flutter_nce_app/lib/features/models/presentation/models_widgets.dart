import 'package:flutter/material.dart';

import '../application/models_controller.dart';
import '../domain/asr_model_info.dart';
import '../domain/models_state.dart';

/// 字节数可读格式：1.2 GB / 68.3 MB / 512 KB。
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const List<String> units = <String>['B', 'KB', 'MB', 'GB'];
  double v = bytes.toDouble();
  int i = 0;
  while (v >= 1024 && i < units.length - 1) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(i == 0 ? 0 : 1)} ${units[i]}';
}

/// 端侧模型列表：按角色分组展示（实时对齐 / 跟读评分），含下载、续传、启停、校验、删除。
/// 同时被模型中心 `/models` 与离线资源管理 `/downloads` 复用。
class ModelsList extends StatelessWidget {
  const ModelsList({super.key, required this.models, required this.controller});

  final List<ModelItemState> models;
  final ModelsController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final ModelRole role in ModelRole.values) ...<Widget>[
          if (models.any((ModelItemState m) => m.info.modelRole == role))
            ModelRoleSection(
              role: role,
              items: models
                  .where((ModelItemState m) => m.info.modelRole == role)
                  .toList(),
              controller: controller,
            ),
        ],
      ],
    );
  }
}

class ModelRoleSection extends StatelessWidget {
  const ModelRoleSection({
    super.key,
    required this.role,
    required this.items,
    required this.controller,
  });

  final ModelRole role;
  final List<ModelItemState> items;
  final ModelsController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            role.label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            role.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final ModelItemState item in items)
            ModelCard(item: item, controller: controller),
        ],
      ),
    );
  }
}

class ModelCard extends StatelessWidget {
  const ModelCard({super.key, required this.item, required this.controller});

  final ModelItemState item;
  final ModelsController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AsrModelInfo info = item.info;
    final bool downloading = item.status == ModelStatus.downloading;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        info.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v${info.version} · ${formatBytes(info.sizeBytes)} · ${info.runtime}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusChip(item: item),
              ],
            ),
            if (info.description.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                info.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
            if (item.hasUpdate) ...<Widget>[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '有更新：已安装 v${item.installedVersion} → 最新 v${info.version}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
            if (item.error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                item.error!,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
            if (downloading) ...<Widget>[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: item.progress),
              const SizedBox(height: 4),
              Text(
                item.progress == null
                    ? '正在下载… ${formatBytes(item.receivedBytes)}'
                    : '正在下载 ${(item.progress! * 100).toStringAsFixed(0)}% · '
                          '${formatBytes(item.receivedBytes)} / ${formatBytes(info.sizeBytes)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: _actions(context, scheme),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, ColorScheme scheme) {
    final List<Widget> out = <Widget>[];
    if (item.status == ModelStatus.downloading) {
      out.add(
        OutlinedButton.icon(
          onPressed: () => controller.cancelDownload(item.info.id),
          icon: const Icon(Icons.cancel_outlined, size: 18),
          label: const Text('取消'),
        ),
      );
      return out;
    }
    if (item.status == ModelStatus.notDownloaded) {
      final bool resume = item.receivedBytes > 0;
      out.add(
        FilledButton.icon(
          onPressed: () => controller.download(item.info.id),
          icon: const Icon(Icons.download, size: 18),
          label: Text(resume ? '继续下载' : '下载'),
        ),
      );
      return out;
    }
    if (item.status == ModelStatus.corrupt) {
      out.add(
        FilledButton.icon(
          onPressed: () => controller.download(item.info.id),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('重新下载'),
        ),
      );
      out.add(
        TextButton.icon(
          onPressed: () => _confirmDelete(context),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('删除'),
        ),
      );
      return out;
    }
    // installed
    out.add(
      Semantics(
        label: '${item.info.name} 启用开关',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Switch(
              value: item.enabled,
              onChanged: (bool v) => controller.setEnabled(item.info.id, v),
            ),
            Text(
              item.enabled ? '已启用' : '未启用',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
    if (item.hasUpdate) {
      out.add(
        FilledButton.tonalIcon(
          onPressed: () => controller.download(item.info.id),
          icon: const Icon(Icons.system_update_alt, size: 18),
          label: const Text('更新'),
        ),
      );
    }
    out.add(
      TextButton.icon(
        onPressed: () async {
          final bool ok = await controller.verifyDeep(item.info.id);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ok ? '校验通过：模型文件完整' : '校验失败：模型文件已损坏，请重新下载')),
          );
        },
        icon: const Icon(Icons.verified_outlined, size: 18),
        label: const Text('重新校验'),
      ),
    );
    out.add(
      TextButton.icon(
        onPressed: () => _confirmDelete(context),
        icon: const Icon(Icons.delete_outline, size: 18),
        label: const Text('删除'),
      ),
    );
    return out;
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('删除模型'),
        content: Text(
          '删除「${item.info.name}」将释放 ${formatBytes(item.info.sizeBytes)} 空间，'
          '对应功能会降级。确定删除？',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.deleteModel(item.info.id);
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.item});

  final ModelItemState item;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    late final String text;
    late final Color bg;
    late final Color fg;
    switch (item.status) {
      case ModelStatus.notDownloaded:
        text = ModelStatus.notDownloaded.label;
        bg = scheme.surfaceContainerHighest;
        fg = scheme.onSurfaceVariant;
      case ModelStatus.downloading:
        text = ModelStatus.downloading.label;
        bg = scheme.secondaryContainer;
        fg = scheme.onSecondaryContainer;
      case ModelStatus.corrupt:
        text = ModelStatus.corrupt.label;
        bg = scheme.errorContainer;
        fg = scheme.onErrorContainer;
      case ModelStatus.installed:
        text = item.enabled ? '已启用' : '已下载';
        bg = item.enabled
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest;
        fg = item.enabled ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}
