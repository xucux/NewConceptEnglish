import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/db/database.dart';
import '../domain/sync_models.dart';
import 'sync_api.dart';

class _LocalRow {
  const _LocalRow({required this.key, required this.payload, required this.hash});

  final String key;
  final Map<String, dynamic> payload;
  final String hash;
}

/// 学习数据同步服务：
/// - 使用本机 `sync_shadow` 影子表对比本地快照，识别新增/修改/删除（墓碑）；
/// - 推送本地变更（LWW，客户端毫秒时间戳）；被服务端拒绝时用回传的服务端版本覆盖本地；
/// - 从 `sync.lastRev` 起增量拉取云端变更并应用到本地 SQLite，再推进游标。
///
/// 设计要点：
/// - 自增 id 是本机字段，不参与同步；每张表用稳定自然键（见 [kSyncTables.keyColumns]）识别同一条记录；
/// - 应用远端记录时忽略远端 id，由本机重新分配，避免多设备 id 冲突；
/// - 所有应用操作幂等，可重复推送/拉取；
/// - 仅同步 8 张学习数据表，不同步设备偏好、资源包、模型与录音文件。
class SyncService {
  SyncService({required this.db, required this.prefs, required this.api});

  final AppDatabase db;
  final SharedPreferences prefs;
  final SyncApi api;

  static const int pushChunkSize = 200;
  static const int pullPageSize = 200;
  static const int maxPullPages = 100;

  final Map<String, List<String>> _columnCache = <String, List<String>>{};

  // ------------------------------ 公共工具 ------------------------------

  /// 清空本地同步元数据（退出登录 / 切换账号 / 更换服务端地址时调用）。
  /// 只清影子与游标，不删除本机学习数据。
  Future<void> clearLocalSyncState() async {
    await db.customStatement('DELETE FROM sync_shadow');
    await prefs.remove(kPrefSyncLastRev);
    await prefs.remove(kPrefSyncLastSyncAtMs);
  }

  static SyncTableSpec? _specOf(String table) {
    for (final SyncTableSpec s in kSyncTables) {
      if (s.table == table) return s;
    }
    return null;
  }

  Future<List<String>> _columnsOf(String table) async {
    final List<String>? cached = _columnCache[table];
    if (cached != null) return cached;
    final List<QueryRow> rows = await db
        .customSelect('PRAGMA table_info("$table")')
        .get();
    final List<String> cols = rows
        .map((QueryRow r) => r.data['name'] as String)
        .toList();
    _columnCache[table] = cols;
    return cols;
  }

  static dynamic _normalizeValue(dynamic v) {
    if (v is bool) return v ? 1 : 0;
    return v;
  }

  static Variable<Object> _var(Object? v) => Variable<Object>(v);

  String _canonicalHash(Map<String, dynamic> payload) {
    final List<String> keys = payload.keys.toList()..sort();
    final Map<String, dynamic> ordered = <String, dynamic>{
      for (final String k in keys) k: payload[k],
    };
    return sha256.convert(utf8.encode(jsonEncode(ordered))).toString();
  }

  Future<Map<String, _LocalRow>> _scanTable(
    SyncTableSpec spec,
    List<String> cols,
  ) async {
    final List<QueryRow> rows = await db
        .customSelect('SELECT * FROM "${spec.table}"')
        .get();
    final Map<String, _LocalRow> out = <String, _LocalRow>{};
    for (final QueryRow r in rows) {
      final Map<String, dynamic> raw = Map<String, dynamic>.from(r.data);
      final List<dynamic> keyVals = <dynamic>[];
      for (final String c in spec.keyColumns) {
        if (!raw.containsKey(c)) {
          throw SyncException('数据表 ${spec.table} 缺少同步键列 $c');
        }
        keyVals.add(_normalizeValue(raw[c]));
      }
      final String key = jsonEncode(keyVals);
      final Map<String, dynamic> payload = <String, dynamic>{};
      for (final String c in cols) {
        if (spec.autoId && c == 'id') continue;
        payload[c] = _normalizeValue(raw[c]);
      }
      out[key] = _LocalRow(
        key: key,
        payload: payload,
        hash: _canonicalHash(payload),
      );
    }
    return out;
  }

  Future<Map<String, String>> _loadShadow() async {
    final List<QueryRow> rows = await db
        .customSelect('SELECT table_name, row_key, hash FROM sync_shadow')
        .get();
    return <String, String>{
      for (final QueryRow r in rows)
        '${r.data['table_name']}\u0000${r.data['row_key']}':
            r.data['hash'] as String,
    };
  }

  Future<void> _putShadow(String table, String key, String hash) async {
    await db.customStatement(
      'INSERT OR REPLACE INTO sync_shadow (table_name, row_key, hash) VALUES (?, ?, ?)',
      <Object?>[table, key, hash],
    );
  }

  Future<void> _deleteShadow(String table, String key) async {
    await db.customStatement(
      'DELETE FROM sync_shadow WHERE table_name = ? AND row_key = ?',
      <Object?>[table, key],
    );
  }

  // ------------------------------ 主流程 ------------------------------

  /// 执行一次完整同步：推送本地变更 → 应用被拒服务端版本 → 增量拉取云端变更。
  Future<SyncSummary> syncNow({
    required String serverUrl,
    required String token,
  }) async {
    // 1) 扫描本地 8 张表与影子表
    final Map<String, Map<String, _LocalRow>> local =
        <String, Map<String, _LocalRow>>{};
    for (final SyncTableSpec spec in kSyncTables) {
      final List<String> cols = await _columnsOf(spec.table);
      local[spec.table] = await _scanTable(spec, cols);
    }
    final Map<String, String> prev = await _loadShadow();
    final int nowMs = DateTime.now().millisecondsSinceEpoch;

    // 2) 计算本地待推送变更：影子缺失/哈希变化 → upsert；影子存在但本地缺失 → 墓碑
    final List<SyncChange> pending = <SyncChange>[];
    final Map<String, _LocalRow?> pendingRows = <String, _LocalRow?>{};
    for (final SyncTableSpec spec in kSyncTables) {
      final String t = spec.table;
      final Map<String, _LocalRow> rows = local[t]!;
      for (final MapEntry<String, _LocalRow> e in rows.entries) {
        final String shadowKey = '$t\u0000${e.key}';
        if (prev[shadowKey] != e.value.hash) {
          pending.add(
            SyncChange(
              table: t,
              key: e.key,
              data: e.value.payload,
              deleted: false,
              updatedAtMs: nowMs,
            ),
          );
          pendingRows[shadowKey] = e.value;
        }
      }
      final String prefix = '$t\u0000';
      for (final String shadowKey in prev.keys) {
        if (!shadowKey.startsWith(prefix)) continue;
        final String key = shadowKey.substring(prefix.length);
        if (rows.containsKey(key)) continue;
        pending.add(
          SyncChange(
            table: t,
            key: key,
            data: null,
            deleted: true,
            updatedAtMs: nowMs,
          ),
        );
        pendingRows[shadowKey] = null;
      }
    }
    pending.sort((SyncChange a, SyncChange b) {
      final int c = a.table.compareTo(b.table);
      return c != 0 ? c : a.key.compareTo(b.key);
    });

    // 3) 分批推送
    int pushed = 0;
    final List<({SyncChange change, SyncPushResult result})> rejected =
        <({SyncChange change, SyncPushResult result})>[];
    for (int start = 0; start < pending.length; start += pushChunkSize) {
      final int end = start + pushChunkSize > pending.length
          ? pending.length
          : start + pushChunkSize;
      final List<SyncChange> chunk = pending.sublist(start, end);
      final SyncPushResponse resp = await api.push(serverUrl, token, chunk);
      if (resp.results.length != chunk.length) {
        throw const SyncException('服务端返回的同步结果数量与请求不一致');
      }
      for (int i = 0; i < chunk.length; i++) {
        final SyncChange change = chunk[i];
        final SyncPushResult res = resp.results[i];
        if (!res.accepted) {
          rejected.add((change: change, result: res));
          continue;
        }
        pushed++;
        if (change.deleted) {
          await _deleteShadow(change.table, change.key);
        } else {
          final _LocalRow? row = pendingRows['${change.table}\u0000${change.key}'];
          if (row != null) {
            await _putShadow(change.table, change.key, row.hash);
          }
        }
      }
    }

    // 4) 被拒绝的变更：服务端版本更新，直接用回传版本覆盖本地
    for (final ({SyncChange change, SyncPushResult result}) r in rejected) {
      await _applyRemote(
        table: r.change.table,
        key: r.change.key,
        deleted: r.result.deleted,
        data: r.result.data,
      );
    }

    // 5) 增量拉取云端变更
    int pulled = 0;
    int since = prefs.getInt(kPrefSyncLastRev) ?? 0;
    bool resetTried = false;
    for (int page = 0; page < maxPullPages; page++) {
      final SyncPullResponse resp = await api.pull(
        serverUrl,
        token,
        since: since,
        limit: pullPageSize,
      );
      // 服务端数据被重置（serverRev < 本地游标）→ 游标归零重新全量对齐一次
      if (!resetTried && resp.serverRev < since) {
        resetTried = true;
        since = 0;
        continue;
      }
      for (final SyncChange ch in resp.changes) {
        await _applyRemote(
          table: ch.table,
          key: ch.key,
          deleted: ch.deleted,
          data: ch.data,
        );
        pulled++;
      }
      final int next = resp.nextRev >= since ? resp.nextRev : since;
      since = next;
      if (!resp.hasMore) break;
    }

    await prefs.setInt(kPrefSyncLastRev, since);
    await prefs.setInt(kPrefSyncLastSyncAtMs, nowMs);
    return SyncSummary(
      pushed: pushed,
      pulled: pulled,
      rev: since,
      syncedAtMs: nowMs,
    );
  }

  // ------------------------------ 应用远端记录 ------------------------------

  Future<void> _applyRemote({
    required String table,
    required String key,
    required bool deleted,
    Map<String, dynamic>? data,
  }) async {
    final SyncTableSpec? spec = _specOf(table);
    if (spec == null) return; // 未知表忽略（向前兼容）
    final List<String> cols = await _columnsOf(table);
    final List<dynamic> keyVals;
    try {
      keyVals = (jsonDecode(key) as List).cast<dynamic>();
    } catch (_) {
      throw SyncException('同步记录键格式不正确（表 $table）');
    }
    if (keyVals.length != spec.keyColumns.length) {
      throw SyncException('同步记录键与表 $table 不匹配');
    }
    final String where = spec.keyColumns
        .map((String c) => '"$c" IS ?')
        .join(' AND ');
    final List<Variable<Object>> keyVariables = keyVals
        .map((dynamic v) => _var(_normalizeValue(v)))
        .toList();

    final List<QueryRow> existing = await db
        .customSelect(
          'SELECT rowid AS __rid FROM "$table" WHERE $where LIMIT 1',
          variables: keyVariables,
        )
        .get();
    final int? rid = existing.isEmpty
        ? null
        : asInt(existing.first.data['__rid']);

    if (deleted || data == null) {
      if (rid != null) {
        await db.customStatement('DELETE FROM "$table" WHERE rowid = ?', <Object?>[rid]);
      }
      await _deleteShadow(table, key);
      return;
    }

    // 只取本机存在的列；忽略远端 id；bool 归一为 0/1
    final Map<String, dynamic> values = <String, dynamic>{};
    for (final String c in cols) {
      if (spec.autoId && c == 'id') continue;
      if (!data.containsKey(c)) continue;
      values[c] = _normalizeValue(data[c]);
    }

    if (rid == null) {
      if (values.isEmpty) return;
      final List<String> names = values.keys.toList();
      final String colSql = names.map((String c) => '"$c"').join(', ');
      final String marks = List<String>.filled(names.length, '?').join(', ');
      await db.customStatement(
        'INSERT INTO "$table" ($colSql) VALUES ($marks)',
        names.map((String c) => values[c]).toList(),
      );
    } else if (values.isNotEmpty) {
      final String setSql = values.keys
          .map((String c) => '"$c" = ?')
          .join(', ');
      await db.customStatement(
        'UPDATE "$table" SET $setSql WHERE rowid = ?',
        <Object?>[...values.values, rid],
      );
    }

    // 以应用后的本机行为准重算影子哈希
    final List<QueryRow> applied = await db
        .customSelect(
          'SELECT * FROM "$table" WHERE $where LIMIT 1',
          variables: keyVariables,
        )
        .get();
    if (applied.isNotEmpty) {
      final Map<String, dynamic> raw = Map<String, dynamic>.from(
        applied.first.data,
      );
      final Map<String, dynamic> payload = <String, dynamic>{};
      for (final String c in cols) {
        if (spec.autoId && c == 'id') continue;
        payload[c] = _normalizeValue(raw[c]);
      }
      await _putShadow(table, key, _canonicalHash(payload));
    }
  }
}
