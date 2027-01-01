import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/db/database.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/storage/storage_providers.dart';

/// 备份包含的用户数据表（不含资源包、模型文件、下载记录等设备绑定数据）。
const List<String> kBackupTables = <String>[
  'study_progress',
  'study_sessions',
  'word_review',
  'practice_attempts',
  'wrong_questions',
  'practice_sessions',
  'shadowing_records',
  'app_settings',
  'wordbook',
];

/// 备份包含的本地偏好前缀（外观/播放/账号/反馈/资源地址与镜像/校准偏移）。
const List<String> kBackupPrefPrefixes = <String>[
  'appearance.',
  'profile.',
  'feedback.',
  'playback.',
  'resource.',
  'alignment.calib.',
];

class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupImportResult {
  const BackupImportResult({
    required this.content,
    required this.tables,
    required this.rows,
    required this.prefs,
  });

  final String content;
  final int tables;
  final int rows;
  final int prefs;
}

/// 本地备份/恢复：把练习记录、学习进度、单词本、错题、复习、跟读记录与设置偏好导出为 JSON。
class BackupService {
  BackupService({required this.db, required this.prefs});

  final AppDatabase db;
  final SharedPreferences prefs;

  static const String appTag = 'english_learn';
  static const int formatVersion = 1;

  Future<String> exportJson() async {
    final Map<String, dynamic> tables = <String, dynamic>{};
    for (final String table in kBackupTables) {
      final List<QueryRow> rows = await db.customSelect('SELECT * FROM "$table"').get();
      tables[table] = rows.map((QueryRow r) => r.data).toList();
    }
    final Map<String, dynamic> prefMap = <String, dynamic>{};
    for (final String key in prefs.getKeys()) {
      if (!_includedPref(key)) continue;
      final Object? value = prefs.get(key);
      if (value != null) prefMap[key] = value;
    }
    final Map<String, dynamic> payload = <String, dynamic>{
      'app': appTag,
      'formatVersion': formatVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': tables,
      'prefs': prefMap,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<BackupImportResult> importJson(String raw) async {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      throw const BackupException('备份文件不是有效的 JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const BackupException('备份文件格式不正确');
    }
    if (decoded['app'] != appTag) {
      throw const BackupException('不是本应用生成的备份文件');
    }
    final dynamic tablesRaw = decoded['tables'];
    if (tablesRaw is! Map) {
      throw const BackupException('备份文件缺少数据表内容');
    }

    final Map<String, List<Map<String, dynamic>>> tables =
        <String, List<Map<String, dynamic>>>{};
    for (final MapEntry<dynamic, dynamic> entry in tablesRaw.entries) {
      final String name = '${entry.key}';
      if (!kBackupTables.contains(name)) continue;
      final dynamic list = entry.value;
      if (list is! List) {
        throw BackupException('备份数据表 $name 格式不正确');
      }
      final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[];
      for (final dynamic item in list) {
        if (item is! Map) {
          throw BackupException('备份数据表 $name 包含非法行');
        }
        final Map<String, dynamic> row = <String, dynamic>{};
        for (final MapEntry<dynamic, dynamic> cell in item.entries) {
          final String col = '${cell.key}';
          if (!RegExp(r'^[a-z_][a-z0-9_]*$').hasMatch(col)) {
            throw BackupException('备份数据表 $name 包含非法列名：$col');
          }
          row[col] = cell.value;
        }
        rows.add(row);
      }
      tables[name] = rows;
    }

    final Map<String, dynamic> prefMap = <String, dynamic>{};
    final dynamic prefsRaw = decoded['prefs'];
    if (prefsRaw is Map) {
      for (final MapEntry<dynamic, dynamic> entry in prefsRaw.entries) {
        final String key = '${entry.key}';
        if (!_includedPref(key)) continue;
        final dynamic value = entry.value;
        if (value is String ||
            value is num ||
            value is bool ||
            value is List) {
          prefMap[key] = value;
        }
      }
    }

    int rowCount = 0;
    for (final List<Map<String, dynamic>> rows in tables.values) {
      rowCount += rows.length;
    }

    // 事务内先清空用户表再写入，失败整体回滚。
    await db.transaction(() async {
      for (final String table in kBackupTables) {
        await db.customStatement('DELETE FROM "$table"');
      }
      for (final MapEntry<String, List<Map<String, dynamic>>> entry
          in tables.entries) {
        for (final Map<String, dynamic> row in entry.value) {
          if (row.isEmpty) continue;
          final List<String> cols = row.keys.toList();
          final String colSql = cols.map((String c) => '"$c"').join(', ');
          final String marks = List<String>.filled(cols.length, '?').join(', ');
          await db.customStatement(
            'INSERT INTO "${entry.key}" ($colSql) VALUES ($marks)',
            cols.map((String c) => row[c]).toList(),
          );
        }
      }
    });

    // 恢复偏好（仅覆盖备份范围内前缀）。
    for (final String key
        in prefs.getKeys().where(_includedPref).toList()) {
      await prefs.remove(key);
    }
    int prefCount = 0;
    for (final MapEntry<String, dynamic> entry in prefMap.entries) {
      final String key = entry.key;
      final dynamic value = entry.value;
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is List) {
        await prefs.setStringList(
          key,
          value.map((dynamic e) => '$e').toList(),
        );
      } else {
        continue;
      }
      prefCount++;
    }

    return BackupImportResult(
      content: '${decoded['exportedAt'] ?? ''}'.trim(),
      tables: tables.length,
      rows: rowCount,
      prefs: prefCount,
    );
  }

  bool _includedPref(String key) =>
      kBackupPrefPrefixes.any((String p) => key.startsWith(p));
}

final backupServiceProvider = FutureProvider<BackupService>((Ref ref) async {
  SharedPreferences prefs;
  try {
    prefs = ref.read(sharedPreferencesProvider);
  } catch (_) {
    prefs = await SharedPreferences.getInstance();
  }
  return BackupService(db: ref.watch(appDatabaseProvider), prefs: prefs);
});
