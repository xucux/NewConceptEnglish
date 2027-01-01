import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/models_controller.dart';
import '../domain/models_state.dart';
import 'models_widgets.dart';

/// 模型中心 `/models`：端侧模型下载管理（进度 / sha256 校验 / 启停 / 删除 / 版本更新 /
/// 缺失与损坏检测）。App 只按角色（实时对齐 / 跟读评分 / 单词朗读）消费模型。
class ModelsPage extends ConsumerWidget {
  const ModelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ModelsState> async = ref.watch(modelsControllerProvider);
    final ModelsController controller = ref.read(
      modelsControllerProvider.notifier,
    );
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('模型中心'),
        actions: <Widget>[
          IconButton(
            tooltip: '刷新模型清单',
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refresh(),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.cloud_off_outlined, size: 48, color: scheme.error),
                const SizedBox(height: 12),
                Text('模型清单加载失败', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  '$e',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => controller.refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('重试'),
                ),
              ],
            ),
          ),
        ),
        data: (ModelsState s) => RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.offline_pin_outlined,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '端侧离线模型',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '已占用 ${formatBytes(s.storageUsedBytes)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '模型不随主包分发，按需下载；下载完成后校验 sha256 并解压到应用私有目录。'
                        '删除模型后对应功能自动降级（实时对齐回退静默时间轴，跟读暂不可评分，'
                        '单词朗读回退系统 TTS）。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      if (s.error != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          s.error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (s.models.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.inbox_outlined,
                        size: 48,
                        color: scheme.outline,
                      ),
                      const SizedBox(height: 12),
                      Text('暂无可用模型', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        '请先在「离线资源管理」配置资源服务地址并确认服务端已放置模型清单（models/manifest.json）。',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ModelsList(models: s.models, controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}
