/// 云端同步的领域模型（纯数据，不依赖 Flutter）。
library;

int asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

String asString(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

/// 已登录用户信息（登录名为不可变的 username，昵称与头像可编辑并随账号跨设备同步）。
class SyncUser {
  const SyncUser({
    required this.id,
    required this.username,
    this.nickname = '',
    this.avatarVersion = 0,
  });

  final String id;
  final String username;
  final String nickname;
  final int avatarVersion;

  bool get hasAvatar => avatarVersion > 0;

  /// 展示用昵称：未设置时回退登录名。
  String get displayName => nickname.trim().isEmpty ? username : nickname;

  /// 云端头像地址（版本号用于绕过缓存；需附带 Bearer 令牌请求）。
  String? avatarUrl(String serverUrl) {
    if (!hasAvatar || serverUrl.isEmpty) return null;
    final String base = serverUrl.endsWith('/')
        ? serverUrl.substring(0, serverUrl.length - 1)
        : serverUrl;
    return '$base/api/v1/me/avatar?v=$avatarVersion';
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'username': username,
    'nickname': nickname,
    'avatarVersion': avatarVersion,
  };

  factory SyncUser.fromJson(Map<String, dynamic> json) => SyncUser(
    id: asString(json['id']),
    username: asString(json['username']),
    nickname: asString(json['nickname']),
    avatarVersion: asInt(json['avatarVersion']),
  );
}

/// 注册/登录结果。
class SyncAuthResult {
  const SyncAuthResult({required this.token, required this.user});

  final String token;
  final SyncUser user;

  factory SyncAuthResult.fromJson(Map<String, dynamic> json) => SyncAuthResult(
    token: asString(json['token']),
    user: SyncUser.fromJson(
      (json['user'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
    ),
  );
}

/// 一条同步变更（推送用）。
class SyncChange {
  const SyncChange({
    required this.table,
    required this.key,
    required this.data,
    required this.deleted,
    required this.updatedAtMs,
    this.rev,
  });

  final String table;
  final String key;
  final Map<String, dynamic>? data;
  final bool deleted;
  final int updatedAtMs;

  /// 服务端修订号（仅拉取响应/服务端记录携带；推送时不填）。
  final int? rev;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'table': table,
    'key': key,
    if (deleted) 'deleted': true,
    if (!deleted && data != null) 'data': data,
    'updatedAtMs': updatedAtMs,
    if (rev != null) 'rev': rev,
  };

  factory SyncChange.fromJson(Map<String, dynamic> json) => SyncChange(
    table: asString(json['table']),
    key: asString(json['key']),
    data: (json['data'] as Map?)?.cast<String, dynamic>(),
    deleted: json['deleted'] == true,
    updatedAtMs: asInt(json['updatedAtMs']),
    rev: json['rev'] == null ? null : asInt(json['rev']),
  );
}

/// 单条推送结果；被拒绝时（[accepted] == false）服务端会回传其当前版本，
/// [deleted]/[data]/[updatedAtMs] 有效，客户端直接覆盖本地。
class SyncPushResult {
  const SyncPushResult({
    required this.table,
    required this.key,
    required this.accepted,
    required this.rev,
    this.deleted = false,
    this.data,
    this.updatedAtMs = 0,
  });

  final String table;
  final String key;
  final bool accepted;
  final int rev;
  final bool deleted;
  final Map<String, dynamic>? data;
  final int updatedAtMs;

  factory SyncPushResult.fromJson(Map<String, dynamic> json) => SyncPushResult(
    table: asString(json['table']),
    key: asString(json['key']),
    accepted: json['accepted'] == true,
    rev: asInt(json['rev']),
    deleted: json['deleted'] == true,
    data: (json['data'] as Map?)?.cast<String, dynamic>(),
    updatedAtMs: asInt(json['updatedAtMs']),
  );
}

/// 推送响应。
class SyncPushResponse {
  const SyncPushResponse({required this.results, required this.serverRev});

  final List<SyncPushResult> results;
  final int serverRev;
}

/// 拉取响应。
class SyncPullResponse {
  const SyncPullResponse({
    required this.changes,
    required this.nextRev,
    required this.serverRev,
    required this.hasMore,
  });

  final List<SyncChange> changes;
  final int nextRev;
  final int serverRev;
  final bool hasMore;

  factory SyncPullResponse.fromJson(Map<String, dynamic> json) =>
      SyncPullResponse(
        changes: ((json['changes'] as List?) ?? const <dynamic>[])
            .map(
              (dynamic e) => SyncChange.fromJson(
                (e as Map).cast<String, dynamic>(),
              ),
            )
            .toList(),
        nextRev: asInt(json['nextRev']),
        serverRev: asInt(json['serverRev']),
        hasMore: json['hasMore'] == true,
      );
}

/// 一次同步的统计。
class SyncSummary {
  const SyncSummary({
    required this.pushed,
    required this.pulled,
    required this.rev,
    required this.syncedAtMs,
  });

  final int pushed;
  final int pulled;
  final int rev;
  final int syncedAtMs;
}

/// 同步/账号请求异常（message 可直接展示给用户）。
class SyncException implements Exception {
  const SyncException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// 服务端连通性信息。
class SyncServerInfo {
  const SyncServerInfo({
    required this.version,
    required this.distReady,
    required this.service,
  });

  final String version;
  final String service;
  final bool distReady;
}

/// 一张需要同步的表及其稳定自然键定义。
class SyncTableSpec {
  const SyncTableSpec(
    this.table,
    this.keyColumns, {
    this.autoId = false,
  });

  /// SQLite 表名。
  final String table;

  /// 计算记录键（rowKey）的列（snake_case 列名）；对自增 id 表不含 id。
  final List<String> keyColumns;

  /// 是否有本机自增主键 id（不参与同步，应用远端记录时由本机重新分配）。
  final bool autoId;
}

/// 参与同步的 8 张用户学习数据表（与服务端白名单一致）。
/// 不含：设备偏好（app_settings）、资源包、模型、跟读录音文件、下载记录。
const List<SyncTableSpec> kSyncTables = <SyncTableSpec>[
  SyncTableSpec('study_progress', <String>['book_id', 'lesson_id']),
  SyncTableSpec(
    'study_sessions',
    <String>['book_id', 'lesson_id', 'started_at', 'mode'],
    autoId: true,
  ),
  SyncTableSpec('word_review', <String>['word_id']),
  SyncTableSpec(
    'practice_attempts',
    <String>['kind', 'ref_type', 'ref_key', 'created_at'],
    autoId: true,
  ),
  SyncTableSpec(
    'wrong_questions',
    <String>['kind', 'ref_type', 'ref_key'],
    autoId: true,
  ),
  SyncTableSpec(
    'practice_sessions',
    <String>['type', 'started_at'],
    autoId: true,
  ),
  SyncTableSpec(
    'shadowing_records',
    <String>['book_id', 'lesson_id', 'sentence_seq', 'created_at'],
    autoId: true,
  ),
  SyncTableSpec('wordbook', <String>['lemma']),
];
