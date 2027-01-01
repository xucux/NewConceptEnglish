import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_appearance.dart';
import '../../lesson/application/lesson_providers.dart';
import '../../practice/application/practice_providers.dart';
import '../../words/application/wordbook_providers.dart';
import '../data/backup_service.dart';

/// 数据备份与恢复 `/backup`：导出/导入本地 JSON 备份（练习记录、错题、复习、学习进度、单词本、设置偏好）。
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;
  String? _message;
  String? _error;

  Future<void> _exportToFile() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
      _error = null;
    });
    try {
      final BackupService service = await ref.read(backupServiceProvider.future);
      final String json = await service.exportJson();
      final DateTime now = DateTime.now();
      String two(int v) => v.toString().padLeft(2, '0');
      final String name =
          'nce_backup_${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}.json';
      final Uri? saved = await FilePicker.saveFile(
        dialogTitle: '导出本地备份',
        fileName: name,
        bytes: Uint8List.fromList(utf8.encode(json)),
        mimeType: 'application/json',
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = saved == null ? '已取消导出' : '备份已导出：$name';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '导出失败：$e';
      });
    }
  }

  Future<void> _copyJson() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
      _error = null;
    });
    try {
      final BackupService service = await ref.read(backupServiceProvider.future);
      final String json = await service.exportJson();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = '备份 JSON 已复制到剪贴板';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '复制失败：$e';
      });
    }
  }

  Future<void> _importFromFile() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
      _error = null;
    });
    try {
      final PlatformFile? picked = await FilePicker.pickFile(
        dialogTitle: '选择备份文件（.json）',
        type: FileType.custom,
        allowedExtensions: <String>['json'],
      );
      if (picked == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final Uint8List bytes = await picked.readAsBytes();
      final String raw = utf8.decode(bytes);
      await _confirmAndImport(raw);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is BackupException ? e.message : '导入失败：$e';
      });
    }
  }

  Future<void> _confirmAndImport(String raw) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('导入备份？'),
        content: const Text(
          '导入会用备份内容覆盖当前的学习进度、练习记录、错题、复习、跟读记录、单词本与设置偏好；\n'
          '不会影响已下载的资源包与模型文件。',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('覆盖导入'),
          ),
        ],
      ),
    );
    if (ok != true) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final BackupService service = await ref.read(backupServiceProvider.future);
    final BackupImportResult result = await service.importJson(raw);
    if (!mounted) return;
    // 恢复后刷新相关内存状态
    ref.invalidate(appearanceProvider);
    ref.invalidate(playbackPrefsProvider);
    ref.invalidate(wordbookListProvider);
    invalidatePracticeData(ref);
    setState(() {
      _busy = false;
      _message =
          '导入完成：${result.tables} 张表 / ${result.rows} 条记录 / ${result.prefs} 项偏好';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('数据备份与恢复')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.backup_outlined, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '本地备份内容',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '包含：学习进度、学习会话、练习记录、错题本、SM-2 复习进度、跟读记录、单词本、'
                    '应用设置（每日目标/进行中练习等）、外观与字体、播放偏好、本地账户昵称、意见反馈、'
                    '资源地址与 GitHub 镜像配置、音量校准偏移。\n'
                    '不包含：离线资源包、端侧 ASR 模型文件、下载记录（换机后请重新下载）。\n'
                    '所有数据仅保存到本机文件，不会上传。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: _busy ? null : _exportToFile,
                    icon: const Icon(Icons.file_upload_outlined),
                    label: const Text('导出备份到文件'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _importFromFile,
                    icon: const Icon(Icons.file_download_outlined),
                    label: const Text('从备份文件导入'),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _busy ? null : _copyJson,
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('复制备份 JSON 到剪贴板'),
                  ),
                ],
              ),
            ),
          ),
          if (_busy) ...<Widget>[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_message != null) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_outline,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _message!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.error_outline, color: scheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
