import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../../../core/storage/hash_util.dart';
import '../domain/asr_model_info.dart';

class ModelInstallException implements Exception {
  const ModelInstallException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 已安装模型文件清单（写入模型目录 `.verified.json`，用于缺失/损坏检测与重新校验）。
class ModelVerifyMarker {
  const ModelVerifyMarker({required this.zipSha256, required this.files});

  final String zipSha256;

  /// 文件相对名 → {size, sha256}
  final Map<String, Map<String, Object>> files;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'zipSha256': zipSha256,
    'files': files,
  };

  static ModelVerifyMarker? tryParse(String raw) {
    try {
      final dynamic d = jsonDecode(raw);
      if (d is! Map<String, dynamic>) return null;
      final Map<String, Map<String, Object>> files =
          <String, Map<String, Object>>{};
      final dynamic f = d['files'];
      if (f is Map) {
        f.forEach((dynamic k, dynamic v) {
          if (v is Map) {
            files['$k'] = <String, Object>{
              'size': (v['size'] as num?)?.toInt() ?? 0,
              'sha256': '${v['sha256'] ?? ''}',
            };
          }
        });
      }
      return ModelVerifyMarker(
        zipSha256: '${d['zipSha256'] ?? ''}',
        files: files,
      );
    } catch (_) {
      return null;
    }
  }
}

/// 模型文件管理：目录规划、zip 安全解压、sha256 校验、缺失/损坏检测。
///
/// 目录约定：`<rootDir>/models/<modelId>/`（解压后的 onnx/tokens），`<rootDir>/models/.tmp/`（下载中）。
class ModelInstaller {
  ModelInstaller({required this.modelsDir});

  final Directory modelsDir;

  static const String markerName = '.verified.json';

  Directory modelDir(String id) => Directory(p.join(modelsDir.path, id));

  Directory get tmpDir => Directory(p.join(modelsDir.path, '.tmp'));

  File partZip(String id) => File(p.join(tmpDir.path, '$id.zip.part'));

  File markerFile(String id) => File(p.join(modelDir(id).path, markerName));

  /// 下载完成后的 zip：校验 sha256 → 安全解压到临时目录 → 原子替换模型目录 → 写校验标记。
  Future<void> installFromZip({
    required AsrModelInfo info,
    required File zipFile,
  }) async {
    final String actual = await sha256File(zipFile);
    if (info.sha256.isNotEmpty &&
        actual.toLowerCase() != info.sha256.toLowerCase()) {
      throw ModelInstallException(
        '模型文件 sha256 校验失败（期望 ${info.sha256.substring(0, 12)}…，实际 ${actual.substring(0, 12)}…）',
      );
    }
    await modelsDir.create(recursive: true);
    final Directory stage = Directory(
      p.join(
        modelsDir.path,
        '.stage_${info.id}_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
    await stage.create(recursive: true);
    final Map<String, Map<String, Object>> fileMeta =
        <String, Map<String, Object>>{};
    try {
      final Archive archive = ZipDecoder().decodeBytes(
        await zipFile.readAsBytes(),
        verify: true,
      );
      for (final ArchiveFile entry in archive) {
        if (!entry.isFile) continue;
        final String name = entry.name.replaceAll('\\', '/');
        if (!_isAllowedModelEntry(name) || entry.size > 1024 * 1024 * 1024) {
          throw ModelInstallException('模型包内包含非法条目：$name');
        }
        final File out = File(p.joinAll(<String>[stage.path, ...name.split('/')]));
        await out.parent.create(recursive: true);
        final IOSink sink = out.openWrite();
        try {
          await sink.addStream(
            Stream<List<int>>.value(entry.content as List<int>),
          );
        } finally {
          await sink.close();
        }
        fileMeta[name] = <String, Object>{
          'size': await out.length(),
          'sha256': await sha256File(out),
        };
      }
      if (fileMeta.isEmpty) {
        throw const ModelInstallException('模型包为空');
      }
      // 若清单声明了 files，必须全部存在
      for (final String f in info.files) {
        if (!fileMeta.containsKey(f)) {
          throw ModelInstallException('模型包缺少清单文件：$f');
        }
      }
      await File(p.join(stage.path, markerName)).writeAsString(
        jsonEncode(
          ModelVerifyMarker(zipSha256: actual, files: fileMeta).toJson(),
        ),
      );
      final Directory dest = modelDir(info.id);
      final Directory backup = Directory(
        '${dest.path}.old_${DateTime.now().millisecondsSinceEpoch}',
      );
      bool movedOld = false;
      if (await dest.exists()) {
        await dest.rename(backup.path);
        movedOld = true;
      }
      try {
        await stage.rename(dest.path);
      } catch (e) {
        if (movedOld) {
          try {
            await backup.rename(dest.path);
          } catch (_) {}
        }
        rethrow;
      }
      if (movedOld) {
        await _deleteQuietly(backup);
      }
    } finally {
      if (await stage.exists()) {
        await _deleteQuietly(stage);
      }
    }
  }

  /// 模型包条目白名单：允许单层/多层相对子目录（如 ASR/TTS 的 dict、espeak 等），
  /// 禁止绝对路径、`..`、盘符与非常见模型文件后缀。
  static final RegExp _entrySegment = RegExp(r'^[A-Za-z0-9_\-][A-Za-z0-9_.\-]*$');
  static const Set<String> _allowedExtensions = <String>{
    '.onnx',
    '.bin',
    '.txt',
    '.fst',
    '.json',
    '.utf8',
  };

  static bool _isAllowedModelEntry(String name) {
    if (name.isEmpty || name.startsWith('/') || name.contains(':') || name.contains('\\')) {
      return false;
    }
    final List<String> parts = name.split('/');
    if (parts.length > 4) return false;
    for (final String seg in parts) {
      if (seg.isEmpty || seg == '.' || seg == '..' || !_entrySegment.hasMatch(seg)) {
        return false;
      }
    }
    final String lower = name.toLowerCase();
    return _allowedExtensions.any(lower.endsWith);
  }

  /// 同步快速校验（标记存在 + 文件齐全 + 文件大小一致）。
  ///
  /// 用于页面/播放前加载模型可用性，避免大量异步文件 IO 造成首帧延迟；
  /// 深度校验（逐文件 sha256）仍走 [verify]。
  bool verifyQuickSync(String id) {
    final Directory dir = modelDir(id);
    if (!dir.existsSync()) return false;
    final File marker = markerFile(id);
    if (!marker.existsSync()) return false;
    final ModelVerifyMarker? meta = ModelVerifyMarker.tryParse(
      marker.readAsStringSync(),
    );
    if (meta == null || meta.files.isEmpty) return false;
    for (final MapEntry<String, Map<String, Object>> e in meta.files.entries) {
      final File f = File(p.joinAll(<String>[dir.path, ...e.key.split('/')]));
      if (!f.existsSync()) return false;
      if (f.lengthSync() != (e.value['size'] as int? ?? -1)) return false;
    }
    return true;
  }

  /// 检测已安装模型是否完整。
  ///
  /// [deep] 为 false 时做快速校验（标记存在 + 文件齐全 + 文件大小一致，用于启动/进入页面）；
  /// 为 true 时逐个重算 sha256（「重新校验」按钮）。
  Future<bool> verify(
    String id, {
    String? expectedVersion,
    bool deep = false,
  }) async {
    if (!deep) return verifyQuickSync(id);
    final Directory dir = modelDir(id);
    if (!await dir.exists()) return false;
    final File marker = markerFile(id);
    if (!await marker.exists()) return false;
    final ModelVerifyMarker? meta = ModelVerifyMarker.tryParse(
      await marker.readAsString(),
    );
    if (meta == null || meta.files.isEmpty) return false;
    for (final MapEntry<String, Map<String, Object>> e in meta.files.entries) {
      final File f = File(p.joinAll(<String>[dir.path, ...e.key.split('/')]));
      if (!await f.exists()) return false;
      if (await f.length() != (e.value['size'] as int? ?? -1)) return false;
      final String sha = await sha256File(f);
      if (sha != e.value['sha256']) return false;
    }
    return true;
  }

  Future<void> deleteModel(String id) async {
    await _deleteQuietly(modelDir(id));
    await _deleteQuietly(partZip(id));
    await _deleteQuietly(File('${modelDir(id).path}.old'));
    // 清理替换失败/中断遗留的备份目录（<id>.old_<timestamp>）
    if (await modelsDir.exists()) {
      final String prefix = '${p.basename(modelDir(id).path)}.old_';
      await for (final FileSystemEntity e in modelsDir.list()) {
        if (e is Directory && p.basename(e.path).startsWith(prefix)) {
          await _deleteQuietly(e);
        }
      }
    }
  }

  /// 计算目录体积（字节）。
  Future<int> dirSize(String path) async {
    final Directory d = Directory(path);
    if (!await d.exists()) return 0;
    int total = 0;
    await for (final FileSystemEntity e in d.list(recursive: true)) {
      if (e is File) {
        try {
          total += await e.length();
        } catch (_) {}
      }
    }
    return total;
  }

  static Future<void> _deleteQuietly(FileSystemEntity entity) async {
    try {
      if (await entity.exists()) {
        await entity.delete(recursive: true);
      }
    } catch (_) {}
  }
}
