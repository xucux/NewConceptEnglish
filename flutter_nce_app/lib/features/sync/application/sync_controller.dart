import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/storage/storage_providers.dart';
import '../data/sync_api.dart';
import '../data/sync_service.dart';
import '../domain/sync_models.dart';

/// 「账号与同步」页面状态（全部可由 SharedPreferences 恢复）。
class SyncState {
  const SyncState({
    this.enabled = false,
    this.serverUrl = '',
    this.username = '',
    this.loggedIn = false,
    this.lastRev = 0,
    this.lastSyncAtMs,
    this.busy = false,
    this.message,
    this.error,
    this.autoSync = true,
  });

  final bool enabled;
  final String serverUrl;
  final String username;
  final bool loggedIn;
  final int lastRev;
  final int? lastSyncAtMs;
  final bool busy;
  final String? message;
  final String? error;

  /// 是否允许回到前台自动同步（由页面 / 测试控制，不持久化）。
  final bool autoSync;

  SyncState copyWith({
    bool? enabled,
    String? serverUrl,
    String? username,
    bool? loggedIn,
    int? lastRev,
    int? lastSyncAtMs,
    bool clearLastSync = false,
    bool? busy,
    String? message,
    bool clearMessage = false,
    String? error,
    bool clearError = false,
    bool? autoSync,
  }) {
    return SyncState(
      enabled: enabled ?? this.enabled,
      serverUrl: serverUrl ?? this.serverUrl,
      username: username ?? this.username,
      loggedIn: loggedIn ?? this.loggedIn,
      lastRev: lastRev ?? this.lastRev,
      lastSyncAtMs: clearLastSync ? null : (lastSyncAtMs ?? this.lastSyncAtMs),
      busy: busy ?? this.busy,
      message: clearMessage ? null : (message ?? this.message),
      error: clearError ? null : (error ?? this.error),
      autoSync: autoSync ?? this.autoSync,
    );
  }
}

final syncApiProvider = Provider<SyncApi>((Ref ref) => HttpSyncApi());

final syncServiceProvider = Provider<SyncService>((Ref ref) {
  return SyncService(
    db: ref.watch(appDatabaseProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    api: ref.watch(syncApiProvider),
  );
});

final syncControllerProvider = AsyncNotifierProvider<SyncController, SyncState>(
  SyncController.new,
);

/// 账号与云端同步控制器：服务端地址、托管开关、注册/登录/退出/注销、手动与自动同步。
class SyncController extends AsyncNotifier<SyncState> {
  static const Duration autoSyncMinInterval = Duration(seconds: 60);

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  SyncService get _service => ref.read(syncServiceProvider);

  SyncApi get _api => ref.read(syncApiProvider);

  @override
  Future<SyncState> build() async {
    return _readState();
  }

  SyncState _readState() {
    final SharedPreferences p = _prefs;
    final String token = p.getString(kPrefSyncToken) ?? '';
    final String username = p.getString(kPrefSyncUsername) ?? '';
    return SyncState(
      enabled: p.getBool(kPrefSyncEnabled) ?? false,
      serverUrl: p.getString(kPrefSyncServerUrl) ?? '',
      username: username,
      loggedIn: token.isNotEmpty && username.isNotEmpty,
      lastRev: p.getInt(kPrefSyncLastRev) ?? 0,
      lastSyncAtMs: p.getInt(kPrefSyncLastSyncAtMs),
    );
  }

  SyncState get _cur => state.value ?? const SyncState();

  void _set(SyncState next) {
    if (!ref.mounted) return;
    state = AsyncData<SyncState>(next);
  }

  /// 规范化并校验服务端地址；不合法时返回 null。
  static String? normalizeServerUrl(String raw) {
    String v = raw.trim();
    if (v.isEmpty) return null;
    if (!v.startsWith('http://') && !v.startsWith('https://')) {
      v = 'http://$v';
    }
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    final Uri? uri = Uri.tryParse(v);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.path.isNotEmpty && uri.path != '/') return null;
    return '$uri'.replaceAll(RegExp(r'/$'), '');
  }

  SyncState _error(SyncState cur, String msg) {
    final SyncState next = cur.copyWith(busy: false, error: msg, clearMessage: true);
    _set(next);
    return next;
  }

  SyncState _ok(SyncState cur, String msg) {
    final SyncState next = cur.copyWith(busy: false, message: msg, clearError: true);
    _set(next);
    return next;
  }

  // ------------------------------ 服务端地址 ------------------------------

  Future<void> saveServerUrl(String raw) async {
    final SyncState cur = _cur;
    if (cur.busy) return;
    final String? url = normalizeServerUrl(raw);
    if (url == null) {
      _error(cur, '服务端地址格式不正确，例如 http://192.168.1.10:8080');
      return;
    }
    final SharedPreferences p = _prefs;
    final String old = p.getString(kPrefSyncServerUrl) ?? '';
    if (old == url) {
      _ok(cur.copyWith(serverUrl: url), '服务端地址已保存');
      return;
    }
    // 更换服务端：旧令牌与同步元数据不再适用，需重新登录
    await _service.clearLocalSyncState();
    await p.setString(kPrefSyncServerUrl, url);
    await p.remove(kPrefSyncToken);
    await p.remove(kPrefSyncUsername);
    await p.setBool(kPrefSyncEnabled, false);
    final SyncState next = _readState().copyWith(
      serverUrl: url,
      message: '服务端地址已保存，请登录或注册账号',
      clearError: true,
    );
    _set(next);
  }

  Future<void> testConnection() async {
    final SyncState cur = _cur;
    if (cur.busy) return;
    final String? url = normalizeServerUrl(cur.serverUrl);
    if (url == null) {
      _error(cur, '请先填写并保存服务端地址');
      return;
    }
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      final SyncServerInfo info = await _api.health(url);
      _ok(
        _cur,
        info.distReady
            ? '服务端可用：${info.service} v${info.version}（资源目录就绪）'
            : '服务端可用：${info.service} v${info.version}（未挂载资源目录，仅账号与同步可用）',
      );
    } on SyncException catch (e) {
      _error(_cur, e.message);
    } catch (e) {
      _error(_cur, '连接失败：$e');
    }
  }

  // ------------------------------ 托管开关 ------------------------------

  Future<void> setEnabled(bool value) async {
    final SyncState cur = _cur;
    if (cur.busy) return;
    if (value && cur.serverUrl.isEmpty) {
      _error(cur, '请先填写并保存服务端地址');
      return;
    }
    await _prefs.setBool(kPrefSyncEnabled, value);
    if (!value) {
      _ok(cur.copyWith(enabled: false), '已关闭云端托管，学习数据仅保存在本机');
      return;
    }
    _ok(
      cur.copyWith(enabled: true),
      cur.loggedIn ? '已开启云端托管' : '已开启云端托管，登录后开始同步',
    );
    if (cur.loggedIn) {
      await syncNow(silent: true);
    }
  }

  // ------------------------------ 账号 ------------------------------

  Future<bool> register(String username, String password) async {
    return _auth(username, password, isRegister: true);
  }

  Future<bool> login(String username, String password) async {
    return _auth(username, password, isRegister: false);
  }

  Future<bool> _auth(
    String username,
    String password, {
    required bool isRegister,
  }) async {
    final SyncState cur = _cur;
    if (cur.busy) return false;
    final String u = username.trim();
    if (cur.serverUrl.isEmpty) {
      _error(cur, '请先填写并保存服务端地址');
      return false;
    }
    if (u.isEmpty || password.isEmpty) {
      _error(cur, '请填写用户名和密码');
      return false;
    }
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      final SyncAuthResult res = isRegister
          ? await _api.register(cur.serverUrl, u, password)
          : await _api.login(cur.serverUrl, u, password);
      final SharedPreferences p = _prefs;
      // 切换账号时本地影子与游标必须重置，避免把上一个账号的同步状态带过去
      if ((p.getString(kPrefSyncUsername) ?? '') != res.user.username) {
        await _service.clearLocalSyncState();
      }
      await p.setString(kPrefSyncToken, res.token);
      await p.setString(kPrefSyncUsername, res.user.username);
      await p.setBool(kPrefSyncEnabled, true);
      _set(
        _readState().copyWith(
          busy: false,
          enabled: true,
          message: isRegister ? '注册成功，已开启云端托管' : '登录成功',
          clearError: true,
        ),
      );
      if (!_cur.autoSync) return true;
      await syncNow(silent: true);
      return _cur.error == null;
    } on SyncException catch (e) {
      _error(_cur, e.message);
      return false;
    } catch (e) {
      _error(_cur, '操作失败：$e');
      return false;
    }
  }

  Future<void> logout() async {
    final SyncState cur = _cur;
    if (cur.busy) return;
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    final String token = _prefs.getString(kPrefSyncToken) ?? '';
    if (token.isNotEmpty && cur.serverUrl.isNotEmpty) {
      try {
        await _api.logout(cur.serverUrl, token);
      } catch (_) {
        // 服务端不可达也允许本地退出
      }
    }
    final SharedPreferences p = _prefs;
    await p.remove(kPrefSyncToken);
    await p.remove(kPrefSyncUsername);
    await p.setBool(kPrefSyncEnabled, false);
    await _service.clearLocalSyncState();
    _set(
      _readState().copyWith(
        busy: false,
        message: '已退出登录，本机学习数据已保留',
        clearError: true,
      ),
    );
  }

  Future<bool> deleteAccount(String password) async {
    final SyncState cur = _cur;
    if (cur.busy) return false;
    if (!cur.loggedIn) {
      _error(cur, '请先登录');
      return false;
    }
    if (password.isEmpty) {
      _error(cur, '请输入密码以确认注销');
      return false;
    }
    final String token = _prefs.getString(kPrefSyncToken) ?? '';
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      await _api.deleteAccount(cur.serverUrl, token, password);
    } on SyncException catch (e) {
      _error(_cur, e.message);
      return false;
    } catch (e) {
      _error(_cur, '注销失败：$e');
      return false;
    }
    final SharedPreferences p = _prefs;
    await p.remove(kPrefSyncToken);
    await p.remove(kPrefSyncUsername);
    await p.setBool(kPrefSyncEnabled, false);
    await _service.clearLocalSyncState();
    _set(
      _readState().copyWith(
        busy: false,
        message: '云端账号已注销，本机学习数据已保留',
        clearError: true,
      ),
    );
    return true;
  }

  // ------------------------------ 同步 ------------------------------

  Future<void> syncNow({bool silent = false}) async {
    final SyncState cur = _cur;
    if (cur.busy) return;
    if (!cur.enabled) {
      if (!silent) _error(cur, '请先开启云端托管');
      return;
    }
    if (!cur.loggedIn) {
      if (!silent) _error(cur, '请先登录账号');
      return;
    }
    final String token = _prefs.getString(kPrefSyncToken) ?? '';
    if (token.isEmpty) {
      if (!silent) _error(cur, '请先登录账号');
      return;
    }
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      final SyncSummary sum = await _service.syncNow(
        serverUrl: cur.serverUrl,
        token: token,
      );
      final SharedPreferences p = _prefs;
      _set(
        _cur.copyWith(
          busy: false,
          lastRev: sum.rev,
          lastSyncAtMs: sum.syncedAtMs,
          message: '同步完成：上传 ${sum.pushed} 条，应用云端变更 ${sum.pulled} 条',
          clearError: true,
        ),
      );
      await p.setInt(kPrefSyncLastSyncAtMs, sum.syncedAtMs);
    } on SyncException catch (e) {
      if (e.isUnauthorized) {
        // 令牌失效：清除本地登录态，保留本机数据
        final SharedPreferences p = _prefs;
        await p.remove(kPrefSyncToken);
        await p.remove(kPrefSyncUsername);
        await p.setBool(kPrefSyncEnabled, false);
        _set(
          _readState().copyWith(
            busy: false,
            error: '登录已过期，请重新登录后再同步',
          ),
        );
        return;
      }
      if (silent) {
        _set(cur.copyWith(busy: false));
      } else {
        _error(_cur, '同步失败：${e.message}');
      }
    } catch (e) {
      if (silent) {
        _set(cur.copyWith(busy: false));
      } else {
        _error(_cur, '同步失败：$e');
      }
    }
  }

  /// 应用回到前台 / 进入同步页时的自动同步（节流 [autoSyncMinInterval]，静默失败）。
  Future<void> autoSync() async {
    final SyncState cur = _cur;
    if (cur.busy || !cur.enabled || !cur.loggedIn || !cur.autoSync) return;
    final int? last = cur.lastSyncAtMs;
    if (last != null &&
        DateTime.now().millisecondsSinceEpoch - last <
            autoSyncMinInterval.inMilliseconds) {
      return;
    }
    await syncNow(silent: true);
  }
}
