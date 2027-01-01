import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'pack_exceptions.dart';
import 'pack_models.dart';
import 'zip_safety.dart';

/// 解压到暂存目录后的结果（尚未移动到最终 packs/ 目录，也尚未写库）。
class ExtractedPack {
  const ExtractedPack({
    required this.pack,
    required this.rootKey,
    required this.bookDir,
    required this.stageRoot,
    required this.totalBytes,
  });

  final PackData pack;

  /// zip 内顶层目录名，如 `NCE1`。
  final String rootKey;

  /// 解压后的册目录：`stageRoot/rootKey`（含 pack.json 与 audio/）。
  final Directory bookDir;

  final Directory stageRoot;
  final int totalBytes;
}

/// 资源文件系统管理：`packs/packKey/` 放已安装册；`tmp/` 放下载中与解压暂存。
class ResourceStorage {
  ResourceStorage({required this.rootDir});

  final Directory rootDir;

  static Future<ResourceStorage> forApp() async {
    final Directory docs = await getApplicationDocumentsDirectory();
    return ResourceStorage(rootDir: Directory(p.join(docs.path, 'nce_app')));
  }

  Directory get packsDir => Directory(p.join(rootDir.path, 'packs'));

  Directory get tmpDir => Directory(p.join(rootDir.path, 'tmp'));

  Directory packDir(String packKey) => Directory(p.join(packsDir.path, packKey));

  /// 资源包内相对路径（posix）→ 设备绝对路径。
  String resolvePackFile(String packKey, String relPath) => p.joinAll(<String>[
    packsDir.path,
    packKey,
    ...relPath.split('/'),
  ]);

  /// 把外部流（如 SAF content URI 的文件流）落成临时 zip 文件。
  Future<File> writeTempZip(
    Stream<List<int>> stream, {
    String prefix = 'picked',
  }) async {
    await tmpDir.create(recursive: true);
    final File file = File(
      p.join(tmpDir.path, '${prefix}_${DateTime.now().millisecondsSinceEpoch}.zip'),
    );
    final IOSink sink = file.openWrite();
    try {
      await sink.addStream(stream);
      await sink.flush();
    } finally {
      await sink.close();
    }
    return file;
  }

  /// 解压并做安全/结构校验；失败抛 [PackException]。
  ///
  /// - 校验 zip 条目名（防 zip-slip）、条目数/单条/总大小上限、后缀白名单；
  /// - 要求有且仅有一个 `<root>/pack.json`，且 schemaVersion=3、bookId ∈ 1..4、
  ///   packKey 与根目录一致、totalLessons 与 lessons 数量一致；
  /// - 解压后校验每课引用的音频文件都存在。
  Future<ExtractedPack> extractToStaging(
    File zipFile, {
    void Function(double progress)? onProgress,
  }) async {
    await tmpDir.create(recursive: true);
    if (!await zipFile.exists()) {
      throw const PackException(PackErrorCode.io, '压缩包文件不存在');
    }

    final InputFileStream input = InputFileStream(zipFile.path);
    Directory? stageRoot;
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input, verify: false);
      } catch (_) {
        throw const PackException(PackErrorCode.zipCorrupt, '压缩包损坏或不是有效的 zip 文件');
      }

      final List<ArchiveFile> files = archive.files;
      final ZipValidator validator = const ZipValidator();
      final List<String> entryErrors = validator.validate(
        files
            .map(
              (ArchiveFile f) => ZipEntryMeta(
                name: f.name,
                size: f.size,
                isDirectory: f.isDirectory,
              ),
            )
            .toList(),
      );
      if (entryErrors.isNotEmpty) {
        throw PackException(
          PackErrorCode.zipUnsafe,
          '资源包校验未通过：${entryErrors.take(3).join('；')}',
        );
      }

      final String rootKey = validator.rootKeyOf(
        files.map((ArchiveFile f) => ZipEntryMeta(name: f.name, size: f.size)).toList(),
      );
      final ArchiveFile? packJsonEntry = _findEntry(files, '$rootKey/pack.json');
      if (packJsonEntry == null) {
        throw PackException(PackErrorCode.invalidPack, '压缩包缺少 $rootKey/pack.json');
      }

      final PackData pack;
      try {
        final Uint8List bytes = Uint8List.fromList(packJsonEntry.readBytes() ?? const <int>[]);
        pack = PackData.fromJson(jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
      } catch (_) {
        throw const PackException(PackErrorCode.invalidPack, 'pack.json 解析失败');
      }

      if (pack.schemaVersion != 3) {
        throw PackException(
          PackErrorCode.invalidPack,
          '不支持的资源包版本 schemaVersion=${pack.schemaVersion}（需要 3）',
        );
      }
      if (pack.bookId < 1 || pack.bookId > 4) {
        throw PackException(PackErrorCode.invalidPack, 'bookId=${pack.bookId} 非法');
      }
      if (rootKey != 'NCE${pack.bookId}') {
        throw PackException(
          PackErrorCode.invalidPack,
          '目录名 $rootKey 与 bookId=${pack.bookId} 不匹配（应为 NCE${pack.bookId}）',
        );
      }
      if (pack.lessons.isEmpty || pack.totalLessons != pack.lessons.length) {
        throw PackException(
          PackErrorCode.invalidPack,
          'totalLessons(${pack.totalLessons}) 与 lessons 数量(${pack.lessons.length}) 不一致',
        );
      }

      stageRoot = Directory(
        p.join(tmpDir.path, 'stage_${DateTime.now().millisecondsSinceEpoch}'),
      );
      final Directory stage = stageRoot;
      final Directory bookDir = Directory(p.join(stage.path, rootKey));
      await stage.create(recursive: true);

      int totalBytes = 0;
      for (final ArchiveFile f in files) {
        if (f.isFile && f.size > 0) totalBytes += f.size;
      }

      int done = 0;
      try {
        for (final ArchiveFile f in files) {
          if (f.isDirectory) continue;
          final String rel = f.name.substring(rootKey.length + 1);
          final String dest = p.normalize(
            p.joinAll(<String>[bookDir.path, ...rel.split('/')]),
          );
          if (!p.isWithin(bookDir.path, dest)) {
            throw PackException(PackErrorCode.zipUnsafe, '存在越界路径条目：${f.name}');
          }
          final File out = File(dest);
          await out.parent.create(recursive: true);
          final List<int>? data = f.readBytes();
          if (data == null) {
            throw PackException(PackErrorCode.zipCorrupt, '读取条目失败：${f.name}');
          }
          await out.writeAsBytes(data, flush: false);
          done += data.length;
          onProgress?.call(totalBytes > 0 ? (done / totalBytes).clamp(0.0, 1.0) : 0);
        }
      } catch (e) {
        await deleteQuietly(stage);
        rethrow;
      }

      // 校验音频文件齐全
      final List<String> missing = <String>[];
      for (final PackLesson lesson in pack.lessons) {
        final Iterable<String> rels = <String>[
          lesson.usAudio,
          if (lesson.ukAudio != null) lesson.ukAudio!,
        ];
        for (final String rel in rels) {
          final String fp = p.normalize(
            p.joinAll(<String>[bookDir.path, ...rel.split('/')]),
          );
          if (!p.isWithin(bookDir.path, fp) || !File(fp).existsSync()) {
            missing.add(rel);
          }
        }
      }
      if (missing.isNotEmpty) {
        await deleteQuietly(stage);
        throw PackException(
          PackErrorCode.invalidPack,
          '资源包缺少音频文件（${missing.length} 个，如 ${missing.first}）',
        );
      }

      onProgress?.call(1);
      return ExtractedPack(
        pack: pack,
        rootKey: rootKey,
        bookDir: bookDir,
        stageRoot: stage,
        totalBytes: totalBytes,
      );
    } catch (_) {
      final Directory? pending = stageRoot;
      if (pending != null) {
        // 内部路径可能已清理过，这里兜底
        await deleteQuietly(pending);
      }
      rethrow;
    } finally {
      try {
        await input.close();
      } catch (_) {
        // ignore
      }
    }
  }

  static ArchiveFile? _findEntry(List<ArchiveFile> files, String name) {
    for (final ArchiveFile f in files) {
      if (f.isFile && f.name == name) return f;
    }
    return null;
  }

  static Future<void> deleteQuietly(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // ignore
    }
  }
}
