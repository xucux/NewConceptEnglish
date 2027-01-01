import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/resource_source.dart';
import '../../../core/network/resource_url_config.dart';
import '../../../core/storage/pack_models.dart';
import '../../books/presentation/widgets/book_cover.dart';
import '../../models/application/models_controller.dart';
import '../../models/domain/models_state.dart';
import '../../models/presentation/models_widgets.dart';
import '../application/downloads_controller.dart';
import '../application/downloads_state.dart';

String _mb(int bytes) => bytes <= 0
    ? '0MB'
    : '${(bytes / 1048576).toStringAsFixed(bytes >= 104857600 ? 0 : 1)}MB';

/// 离线资源管理页：分 3 个子 Tab 配置与管理。
/// - 资源地址：跟随同步服务端 / 自定义清单地址、服务端拉取、GitHub 镜像加速；
/// - 分册下载：拉取到的 manifest 分册列表（完整包 / 仅美音、断点续传）；
/// - 本地管理：本地 zip 导入、已安装资源删除、端侧离线模型。
class DownloadsPage extends ConsumerWidget {
  const DownloadsPage({super.key, this.initialTab = 0});

  /// 初始子 Tab：0=资源地址，1=分册下载，2=本地管理。
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DownloadsState> async = ref.watch(
      downloadsControllerProvider,
    );
    final DownloadsController notifier = ref.read(
      downloadsControllerProvider.notifier,
    );

    return DefaultTabController(
      length: 3,
      initialIndex: initialTab.clamp(0, 2),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('离线资源管理'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: '资源地址', icon: Icon(Icons.link_outlined)),
              Tab(text: '分册下载', icon: Icon(Icons.cloud_download_outlined)),
              Tab(text: '本地管理', icon: Icon(Icons.inventory_2_outlined)),
            ],
          ),
        ),
        body: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('加载失败：$error', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(downloadsControllerProvider),
                    child: const Text('重试'),
                  ),
                ],
              ),
            ),
          ),
          data: (DownloadsState s) => Column(
            children: <Widget>[
              if (s.message != null) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _MessageBanner(text: s.message!),
                ),
              ],
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    _buildSourceTab(context, ref, s, notifier),
                    _buildDownloadTab(context, ref, s, notifier),
                    _buildLocalTab(context, ref, s, notifier),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceTab(
    BuildContext context,
    WidgetRef ref,
    DownloadsState s,
    DownloadsController notifier,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool syncMode = s.sourceMode == ResourceSourceMode.syncServer;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        const _SectionTitle('资源来源'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SegmentedButton<ResourceSourceMode>(
                  segments: const <ButtonSegment<ResourceSourceMode>>[
                    ButtonSegment<ResourceSourceMode>(
                      value: ResourceSourceMode.syncServer,
                      label: Text('跟随同步服务端'),
                      icon: Icon(Icons.dns_outlined),
                    ),
                    ButtonSegment<ResourceSourceMode>(
                      value: ResourceSourceMode.custom,
                      label: Text('自定义地址'),
                      icon: Icon(Icons.link_outlined),
                    ),
                  ],
                  selected: <ResourceSourceMode>{s.sourceMode},
                  onSelectionChanged: (Set<ResourceSourceMode> next) {
                    final ResourceSourceMode mode = next.first;
                    if (mode != s.sourceMode) notifier.setSourceMode(mode);
                  },
                ),
                const SizedBox(height: 14),
                if (syncMode) ...<Widget>[
                  Text(
                    '同步服务端地址（来自「账号与同步」）',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    s.syncServerUrl.isEmpty ? '未填写' : s.syncServerUrl,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (s.syncServerUrl.isEmpty) ...<Widget>[
                    OutlinedButton.icon(
                      onPressed: () => context.push('/sync'),
                      icon: const Icon(Icons.settings_outlined, size: 18),
                      label: const Text('去设置服务端地址'),
                    ),
                  ] else ...<Widget>[
                    Text(
                      '当前资源清单（模型清单与版本检查同源）',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      s.manifestUrl,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: s.loadingManifest
                                ? null
                                : () async {
                                    await notifier.fetchManifest();
                                    ref.invalidate(modelsControllerProvider);
                                  },
                            icon: s.loadingManifest
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.cloud_download_outlined,
                                    size: 18,
                                  ),
                            label: Text(
                              s.loadingManifest ? '拉取中…' : '测试并拉取',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => context.push('/sync'),
                          child: const Text('修改服务端'),
                        ),
                      ],
                    ),
                    if (s.manifest != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '已拉取：数据版本 v${s.manifest!.dataVersion}，共 ${s.manifest!.books.length} 册',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => DefaultTabController.of(
                              context,
                            ).animateTo(1),
                            child: const Text('去分册下载 →'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ] else ...<Widget>[
                  _ManifestUrlField(
                    url: s.customManifestUrl,
                    busy: s.loadingManifest,
                    onSave: (String url) async {
                      final bool ok = await notifier.saveManifestUrl(url);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? '资源地址已保存'
                                  : '地址无效：请填写 http(s) 开头的 URL',
                            ),
                          ),
                        );
                      }
                      return ok;
                    },
                    onFetch: (String url) async {
                      await notifier.saveAndFetch(url);
                      ref.invalidate(modelsControllerProvider);
                    },
                    onReset: () async {
                      await notifier.resetManifestUrl();
                      ref.invalidate(modelsControllerProvider);
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '默认使用内置 GitHub 直链（清单与资源包发布在 GitHub Release）；'
                    '本地资源服务或自建服务端启动后，可直接填 http://192.168.x.x:8000/manifest.json，'
                    '或切换上方「跟随同步服务端」自动使用已设置的服务端地址。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  if (s.manifest != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            DefaultTabController.of(context).animateTo(1),
                        child: const Text('已获取资源列表，去分册下载 →'),
                      ),
                    ),
                  ],
                ],
                if (s.manifestError != null) ...<Widget>[
                  const SizedBox(height: 10),
                  _ErrorBox(text: s.manifestError!),
                ],
              ],
            ),
          ),
        ),
        const _SectionTitle('GitHub 镜像加速'),
        const _GithubMirrorCard(),
      ],
    );
  }

  Widget _buildDownloadTab(
    BuildContext context,
    WidgetRef ref,
    DownloadsState s,
    DownloadsController notifier,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        if (s.manifest != null) ..._buildManifestSection(s, notifier)
        else ...<Widget>[
          const _SectionTitle('可下载资源'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    s.loadingManifest
                        ? '正在从服务端获取资源列表…'
                        : '尚未获取资源列表',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '请先在「资源地址」选择跟随同步服务端或填写自定义清单地址，'
                    '再拉取 manifest 查看可下载的分册。',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  if (s.manifestError != null) ...<Widget>[
                    const SizedBox(height: 10),
                    _ErrorBox(text: s.manifestError!),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: s.loadingManifest
                            ? null
                            : () async {
                                if (s.sourceMode ==
                                        ResourceSourceMode.syncServer &&
                                    s.syncServerUrl.isEmpty) {
                                  DefaultTabController.of(
                                    context,
                                  ).animateTo(0);
                                  return;
                                }
                                await notifier.fetchManifest();
                                ref.invalidate(modelsControllerProvider);
                              },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('立即拉取'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            DefaultTabController.of(context).animateTo(0),
                        child: const Text('配置资源地址'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocalTab(
    BuildContext context,
    WidgetRef ref,
    DownloadsState s,
    DownloadsController notifier,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        const _SectionTitle('本地导入'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '手动选择手机里的资源包 zip 导入。微信/网盘收到的 zip 请先保存到手机（或“用其他应用打开”后保存），再在这里选择。',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.tonalIcon(
                      onPressed: s.importing ? null : notifier.importLocalZip,
                      icon: s.importing
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.file_upload_outlined, size: 18),
                      label: Text(s.importing ? '导入中…' : '导入 zip'),
                    ),
                  ],
                ),
                if (s.importing && s.importingName != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '正在解压并导入 ${s.importingName}…',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (s.installed.isNotEmpty) ...<Widget>[
          const _SectionTitle('已安装资源'),
          for (final InstalledPackInfo p in s.installed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InstalledTile(
                pack: p,
                onDelete: () => _confirmDelete(context, notifier, p),
              ),
            ),
        ],
        const _OfflineModelsSection(),
      ],
    );
  }

  List<Widget> _buildManifestSection(
    DownloadsState s,
    DownloadsController notifier,
  ) {
    final PackManifest manifest = s.manifest!;
    return <Widget>[
      _SectionTitle('可下载资源（数据版本 v${manifest.dataVersion}）'),
      for (final ManifestBook book in manifest.books)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ManifestBookCard(
            book: book,
            installed: s.installedOf(book.bookId),
            task: s.tasks[book.bookId],
            onDownload: (bool usOnly) =>
                notifier.downloadAndInstall(book.bookId, usOnly: usOnly),
            onCancel: () => notifier.cancelDownload(book.bookId),
          ),
        ),
    ];
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DownloadsController notifier,
    InstalledPackInfo pack,
  ) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('删除已安装资源？'),
        content: Text('将删除《${pack.title}》的音频文件与课次数据；学习进度会一并清除，历史练习记录保留。'),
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
      await notifier.deleteBook(pack.bookId);
    }
  }
}

class _ManifestUrlField extends StatefulWidget {
  const _ManifestUrlField({
    required this.url,
    required this.busy,
    required this.onFetch,
    required this.onReset,
    required this.onSave,
  });

  final String url;
  final bool busy;
  final Future<void> Function(String) onFetch;
  final Future<void> Function() onReset;
  final Future<bool> Function(String) onSave;

  @override
  State<_ManifestUrlField> createState() => _ManifestUrlFieldState();
}

class _ManifestUrlFieldState extends State<_ManifestUrlField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.url,
  );

  @override
  void didUpdateWidget(covariant _ManifestUrlField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url && _controller.text != widget.url) {
      _controller.text = widget.url;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: _controller,
          enabled: !widget.busy,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'manifest.json 地址',
            isDense: true,
            border: OutlineInputBorder(),
          ),
          onSubmitted: widget.busy
              ? null
              : (String value) {
                  widget.onFetch(value);
                },
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                onPressed: widget.busy
                    ? null
                    : () {
                        widget.onFetch(_controller.text);
                      },
                icon: widget.busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_download_outlined, size: 18),
                label: Text(widget.busy ? '获取中…' : '获取资源列表'),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: widget.busy
                  ? null
                  : () {
                      widget.onReset();
                    },
              child: const Text('重置默认'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: widget.busy
                ? null
                : () {
                    widget.onSave(_controller.text);
                  },
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('仅保存地址'),
          ),
        ),
      ],
    );
  }
}

/// GitHub 镜像加速预设：只重写 GitHub 域名的下载链接，可自定义前缀（支持 `{url}` 占位）。
class _GithubMirrorCard extends ConsumerStatefulWidget {
  const _GithubMirrorCard();

  @override
  ConsumerState<_GithubMirrorCard> createState() => _GithubMirrorCardState();
}

class _GithubMirrorCardState extends ConsumerState<_GithubMirrorCard> {
  late final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _apply(void Function() write, {String? toast}) async {
    write();
    ref.invalidate(modelsControllerProvider);
    if (!mounted) return;
    if (toast != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
    }
    setState(() {});
  }

  Future<void> _saveCustom(ResourceUrlConfigController ctrl) async {
    final String raw = _customController.text.trim();
    if (raw.isNotEmpty && !raw.startsWith('http://') && !raw.startsWith('https://')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('自定义镜像需以 http:// 或 https:// 开头')),
      );
      return;
    }
    await ctrl.setCustomPrefix(raw);
    if (!mounted) return;
    ref.invalidate(modelsControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(raw.isEmpty ? '自定义镜像前缀已清空' : '镜像地址已保存')),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final ResourceUrlConfig config = ref.watch(resourceUrlConfigProvider);
    final ResourceUrlConfigController ctrl = ref.read(
      resourceUrlConfigProvider.notifier,
    );
    if (_customController.text.isEmpty && config.customPrefix.isNotEmpty) {
      _customController.text = config.customPrefix;
    }
    final String sample = config.rewrite(
      'https://github.com/your-name/nce-resources/releases/download/v1/model.tar.gz',
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '资源推送到 GitHub Release 后，可为模型与离线资源包选择镜像加速；仅重写 github.com 等 GitHub 域名，局域网资源地址不受影响。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                for (final GithubMirrorPreset p in GithubMirrorPreset.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: config.mirror == p,
                    onSelected: (_) => _apply(
                      () => ctrl.setMirror(p),
                      toast: p == GithubMirrorPreset.custom
                          ? '请填写自定义镜像前缀后保存'
                          : '已切换镜像：${p.label}',
                    ),
                  ),
              ],
            ),
            if (config.mirror == GithubMirrorPreset.custom) ...<Widget>[
              const SizedBox(height: 10),
              TextField(
                controller: _customController,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: '自定义镜像前缀',
                  hintText: 'https://gh-proxy.com/ 或 https://mirror.example/?url={url}',
                  helperText: '前缀 + 原始 GitHub 链接；使用 {url} 占位可自定义拼接方式',
                  helperMaxLines: 2,
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _saveCustom(ctrl),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: () => _saveCustom(ctrl),
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('保存镜像地址'),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    config.hasMirror ? '当前生效示例' : '当前未启用镜像',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    sample,
                    style: theme.textTheme.bodySmall,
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

/// 端侧离线模型：复用模型中心列表，支持在离线资源管理内直接下载/续传/启停/删除。
class _OfflineModelsSection extends ConsumerWidget {
  const _OfflineModelsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ModelsState> async = ref.watch(modelsControllerProvider);
    final ModelsController controller = ref.read(
      modelsControllerProvider.notifier,
    );
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle('端侧离线模型'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.offline_pin_outlined, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '实时对齐 / 跟读评分 / 单词朗读模型（不随主包分发，按需下载并校验 sha256）',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => controller.refresh(),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('刷新'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '模型清单与资源清单同源（资源地址/models/manifest.json）；下载后可在模型中心或此处启用、删除、重新校验。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
        async.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (Object e, StackTrace st) => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _ErrorBox(text: '模型清单加载失败：$e'),
          ),
          data: (ModelsState s) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (s.error != null) ...<Widget>[
                const SizedBox(height: 10),
                _ErrorBox(text: s.error!),
              ],
              if (s.models.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    '暂无可用模型：请确认资源服务已提供 models/manifest.json。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else ...<Widget>[
                const SizedBox(height: 10),
                ModelsList(models: s.models, controller: controller),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ManifestBookCard extends StatelessWidget {
  const _ManifestBookCard({
    required this.book,
    required this.installed,
    required this.task,
    required this.onDownload,
    required this.onCancel,
  });

  final ManifestBook book;
  final InstalledPackInfo? installed;
  final DownloadTask? task;
  final void Function(bool usOnly) onDownload;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final InstalledPackInfo? inst = installed;
    final DownloadTask? t = task;
    final bool upToDate = inst != null && inst.dataVersion >= book.dataVersion;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                BookCover(
                  url: book.coverUrl,
                  label: book.title,
                  width: 48,
                  height: 64,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              book.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (inst != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: upToDate
                                    ? scheme.primaryContainer
                                    : scheme.tertiaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                upToDate
                                    ? '已安装 v${inst.dataVersion}'
                                    : '可更新 v${book.dataVersion}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: upToDate
                                      ? scheme.onPrimaryContainer
                                      : scheme.onTertiaryContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${book.subtitle} · 共 ${book.lessons} 课 / ${book.sentences} 句',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '完整包 ${_mb(book.sizeBytes)}'
                        '${book.usOnlyVariant != null ? ' · 仅美音 ${_mb(book.usOnlyVariant!.sizeBytes)}' : ''}'
                        ' · ${book.voices.contains('uk') ? '美音+英音' : '仅美音'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (t != null && t.active)
              _TaskProgress(
                task: t,
                onCancel: t.phase == 'downloading' ? onCancel : null,
              )
            else ...<Widget>[
              if (t != null && t.error != null) ...<Widget>[
                _ErrorBox(text: t.error!),
                const SizedBox(height: 8),
              ],
              if (!upToDate || t != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonal(
                      onPressed: () => onDownload(false),
                      child: Text(
                        inst == null
                            ? '下载完整包'
                            : '${inst.dataVersion < book.dataVersion ? '更新' : '重新下载'}完整包',
                      ),
                    ),
                    if (book.usOnlyVariant != null)
                      OutlinedButton(
                        onPressed: () => onDownload(true),
                        child: Text(inst == null ? '下载仅美音' : '仅美音包'),
                      ),
                  ],
                )
              else
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '已安装 v${inst.dataVersion}（${inst.sourceLabel}），可直接在「课程」中学习',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaskProgress extends StatelessWidget {
  const _TaskProgress({required this.task, this.onCancel});

  final DownloadTask task;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool downloading = task.phase == 'downloading';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: downloading
                ? task.progress
                : task.phase == 'importing'
                ? (task.extractProgress > 0 ? task.extractProgress : null)
                : null,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                downloading
                    ? '${task.phaseLabel} ${(task.progress * 100).toStringAsFixed(0)}%（${_mb(task.received)} / ${_mb(task.total)}）'
                    : task.phase == 'importing' && task.extractProgress > 0
                    ? '${task.phaseLabel} ${(task.extractProgress * 100).toStringAsFixed(0)}%'
                    : task.phaseLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onCancel != null)
              TextButton(onPressed: onCancel, child: const Text('取消')),
          ],
        ),
      ],
    );
  }
}

class _InstalledTile extends StatelessWidget {
  const _InstalledTile({required this.pack, required this.onDelete});

  final InstalledPackInfo pack;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? at = pack.importedAtLabel;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: <Widget>[
            Icon(Icons.offline_pin_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    pack.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'v${pack.dataVersion} · ${pack.sourceLabel}${at != null ? ' · $at' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: '删除',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline, size: 18, color: scheme.onPrimaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: scheme.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.error_outline, size: 16, color: scheme.onErrorContainer),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onErrorContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
