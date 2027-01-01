import 'package:english_learn/features/sync/data/sync_api.dart';
import 'package:english_learn/features/sync/domain/sync_models.dart';

/// 测试用内存假服务端：完整模拟注册/登录/个人资料/头像/注销/推送 LWW/拉取/隔离。
class FakeSyncApi implements SyncApi {
  final Map<String, String> _passwords = <String, String>{};
  final Map<String, String> _usernames = <String, String>{};
  final Map<String, String> _nicknames = <String, String>{};
  final Map<String, String> _avatars = <String, String>{};
  final Map<String, int> _avatarVersions = <String, int>{};
  final Map<String, String> _tokens = <String, String>{}; // token -> usernameLower
  final Map<String, Map<String, SyncChange>> _state =
      <String, Map<String, SyncChange>>{};
  final Map<String, List<SyncChange>> _log = <String, List<SyncChange>>{};
  int rev = 0;
  int _tokenSeq = 0;
  int _avatarSeq = 0;
  bool offline = false;
  int pushCalls = 0;
  int pullCalls = 0;
  int lastPullLimit = 0;

  static final RegExp _usernameRe = RegExp(r'^[A-Za-z0-9_]{3,32}$');

  void _online() {
    if (offline) {
      throw const SyncException('无法连接到服务端，请检查地址是否正确、服务是否已启动');
    }
  }

  String _auth(String token) {
    final String? user = _tokens[token];
    if (user == null) {
      throw const SyncException('未登录或登录已过期', statusCode: 401);
    }
    return user;
  }

  SyncUser _userOf(String key) => SyncUser(
        id: 'id_$key',
        username: _usernames[key] ?? '',
        nickname: _nicknames[key] ?? '',
        avatarVersion: _avatarVersions[key] ?? 0,
      );

  SyncAuthResult _issue(String usernameLower) {
    final String token = 'tok_${++_tokenSeq}';
    _tokens[token] = usernameLower;
    return SyncAuthResult(token: token, user: _userOf(usernameLower));
  }

  @override
  Future<SyncServerInfo> health(String serverUrl) async {
    _online();
    return const SyncServerInfo(version: '1.0.0', distReady: true, service: 'nce-server');
  }

  @override
  Future<SyncAuthResult> register(
    String serverUrl,
    String username,
    String password, {
    String? nickname,
  }) async {
    _online();
    if (!_usernameRe.hasMatch(username)) {
      throw const SyncException('用户名需为 3-32 位字母、数字或下划线', statusCode: 400);
    }
    if (password.length < 6 || password.length > 128) {
      throw const SyncException('密码长度需为 6-128 位', statusCode: 400);
    }
    final String cleanNick = nickname?.trim() ?? '';
    if (cleanNick.isNotEmpty &&
        (cleanNick.runes.length > 32 ||
            cleanNick.runes.any((int r) => r < 32 || r == 127))) {
      throw const SyncException('昵称需为 1-32 个字符，且不能包含控制字符', statusCode: 400);
    }
    final String key = username.toLowerCase();
    if (_passwords.containsKey(key)) {
      throw const SyncException('用户名已被注册', statusCode: 409);
    }
    _passwords[key] = password;
    _usernames[key] = username;
    _nicknames[key] = cleanNick.isEmpty ? username : cleanNick;
    _state[key] = <String, SyncChange>{};
    _log[key] = <SyncChange>[];
    return _issue(key);
  }

  @override
  Future<SyncAuthResult> login(
    String serverUrl,
    String username,
    String password,
  ) async {
    _online();
    final String key = username.toLowerCase();
    if (_passwords[key] != password) {
      throw const SyncException('用户名或密码错误', statusCode: 401);
    }
    return _issue(key);
  }

  @override
  Future<SyncUser> me(String serverUrl, String token) async {
    _online();
    return _userOf(_auth(token));
  }

  @override
  Future<SyncUser> updateProfile(
    String serverUrl,
    String token, {
    String? nickname,
    String? avatarDataUrl,
    bool clearAvatar = false,
  }) async {
    _online();
    final String key = _auth(token);
    if (nickname != null) {
      final String clean = nickname.trim();
      if (clean.isEmpty ||
          clean.runes.length > 32 ||
          clean.runes.any((int r) => r < 32 || r == 127)) {
        throw const SyncException('昵称需为 1-32 个字符，且不能包含控制字符', statusCode: 400);
      }
      _nicknames[key] = clean;
    }
    if (clearAvatar) {
      _avatars.remove(key);
      _avatarVersions[key] = 0;
    } else if (avatarDataUrl != null) {
      if (!avatarDataUrl.startsWith('data:image/')) {
        throw const SyncException('头像格式不正确，仅支持 JPEG/PNG/WebP/GIF 的 data URL', statusCode: 400);
      }
      _avatars[key] = avatarDataUrl;
      _avatarVersions[key] = ++_avatarSeq;
    }
    return _userOf(key);
  }

  @override
  Future<void> logout(String serverUrl, String token) async {
    _online();
    _tokens.remove(token);
  }

  @override
  Future<void> deleteAccount(
    String serverUrl,
    String token,
    String password,
  ) async {
    _online();
    final String user = _auth(token);
    if (_passwords[user] != password) {
      throw const SyncException('密码不正确', statusCode: 403);
    }
    _passwords.remove(user);
    _usernames.remove(user);
    _nicknames.remove(user);
    _avatars.remove(user);
    _avatarVersions.remove(user);
    _state.remove(user);
    _log.remove(user);
    _tokens.removeWhere((String _, String u) => u == user);
  }

  @override
  Future<SyncPushResponse> push(
    String serverUrl,
    String token,
    List<SyncChange> changes,
  ) async {
    _online();
    pushCalls++;
    final String user = _auth(token);
    final Map<String, SyncChange> state = _state[user]!;
    final List<SyncChange> log = _log[user]!;
    final List<SyncPushResult> results = <SyncPushResult>[];
    for (final SyncChange c in changes) {
      final String sk = '${c.table}\u0000${c.key}';
      final SyncChange? existing = state[sk];
      if (existing != null && existing.updatedAtMs > c.updatedAtMs) {
        results.add(
          SyncPushResult(
            table: c.table,
            key: c.key,
            accepted: false,
            rev: existing.rev ?? 0,
            deleted: existing.deleted,
            data: existing.data,
            updatedAtMs: existing.updatedAtMs,
          ),
        );
        continue;
      }
      rev++;
      final SyncChange saved = SyncChange(
        table: c.table,
        key: c.key,
        data: c.deleted ? null : c.data,
        deleted: c.deleted,
        updatedAtMs: c.updatedAtMs,
      );
      final SyncChange withRev = SyncChange.fromJson(<String, dynamic>{
        ...saved.toJson(),
        'rev': rev,
      });
      state[sk] = withRev;
      log.add(withRev);
      results.add(
        SyncPushResult(
          table: c.table,
          key: c.key,
          accepted: true,
          rev: rev,
        ),
      );
    }
    return SyncPushResponse(results: results, serverRev: rev);
  }

  @override
  Future<SyncPullResponse> pull(
    String serverUrl,
    String token, {
    required int since,
    int limit = 200,
  }) async {
    _online();
    pullCalls++;
    lastPullLimit = limit;
    final String user = _auth(token);
    final List<SyncChange> pending = _log[user]!
        .where((SyncChange c) => (c.rev ?? 0) > since)
        .toList()
      ..sort((SyncChange a, SyncChange b) => (a.rev ?? 0).compareTo(b.rev ?? 0));
    final List<SyncChange> page = pending.take(limit).toList();
    final int nextRev = page.isEmpty ? since : (page.last.rev ?? since);
    return SyncPullResponse(
      changes: page,
      nextRev: nextRev,
      serverRev: rev,
      hasMore: pending.length > page.length,
    );
  }

  // ---- 测试辅助 ----
  Map<String, SyncChange> stateOf(String username) =>
      _state[username.toLowerCase()] ?? <String, SyncChange>{};

  String? avatarOf(String username) => _avatars[username.toLowerCase()];
}
