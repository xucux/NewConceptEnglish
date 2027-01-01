import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/network/resource_source.dart';
import '../../../core/storage/storage_providers.dart';
import '../../downloads/application/downloads_controller.dart';
import '../../models/application/models_controller.dart';
import '../data/sync_api.dart';
import '../data/sync_service.dart';
import '../domain/sync_models.dart';

/// 「账号与同步」页面状态（全部可由 SharedPreferences 恢复）。
class SyncState {
  const SyncState({
    this.enabled = false,
    this.serverUrl = '',
    this.username = '',
    this.user,
    this.serverInfo,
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

  /// 云端账号资料（含昵称与头像版本）；未登录时为空。
  final SyncUser? user;

  /// 最近一次连通性检测结果。
  final SyncServerInfo? serverInfo;

  final bool loggedIn;
  final int lastRev;
  final int? lastSyncAtMs;
  final bool busy;
  final String? message;
  final String? error;

  /// 展示用昵称：云端资料优先，回退登录名。
  String get displayName => user?.displayName ?? username;

  /// 是否允许回到前台自动同步（由页面 / 测试控制，不持久化）。
  final bool autoSync;

  SyncState copyWith({
    bool? enabled,
    String? serverUrl,
    String? username,
    SyncUser? user,
    bool clearUser = false,
    SyncServerInfo? serverInfo,
    bool clearServerInfo = false,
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
      user: clearUser ? null : (user ?? this.user),
      serverInfo: clearServerInfo ? null : (serverInfo ?? this.serverInfo),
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

/// 账号与云端同步控制器：服务端地址、托管开关、注册/登录/账号资料、手动与自动同步。
class SyncController extends AsyncNotifier<SyncState> {
  static const Duration autoSyncMinInterval = Duration(seconds: 60);

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  SyncService get _service => ref.read(syncServiceProvider);

  SyncApi get _api => ref.read(syncApiProvider);

  @override
  SyncState build() => _readState();

  static SyncUser? _decodeUser(String? raw, String fallbackUsername) {
    if (raw != null && raw.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(raw);
        if (decoded is Map) {
          return SyncUser.fromJson(decoded.cast<String, dynamic>());
        }
      } catch (_) {
        // 缓存损坏时回退到用户名
      }
    }
    return fallbackUsername.isEmpty
        ? null
        : SyncUser(id: '', username: fallbackUsername);
  }

  SyncState _readState() {
    final SharedPreferences p = _prefs;
    final String token = p.getString(kPrefSyncToken) ?? '';
    final String username = p.getString(kPrefSyncUsername) ?? '';
    final SyncUser? user = _decodeUser(p.getString(kPrefSyncUser), username);
    return SyncState(
      enabled: p.getBool(kPrefSyncEnabled) ?? false,
      serverUrl: p.getString(kPrefSyncServerUrl) ?? '',
      username: username,
      user: user,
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
  static String? normalizeServerUrl(String raw) => normalizeServerBaseUrl(raw);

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

  Future<void> _persistUser(SyncUser user) async {
    final SharedPreferences p = _prefs;
    await p.setString(kPrefSyncUser, jsonEncode(user.toJson()));
    await p.setString(kPrefSyncUsername, user.username);
  }

  /// 清理本地登录态与同步游标（不删除本机学习数据）。
  Future<void> _clearAuth({bool clearSync = true}) async {
    final SharedPreferences p = _prefs;
    await p.remove(kPrefSyncToken);
    await p.remove(kPrefSyncUsername);
    await p.remove(kPrefSyncUser);
    await p.setBool(kPrefSyncEnabled, false);
    if (clearSync) await _service.clearLocalSyncState();
  }

  /// 令牌失效统一处理：清登录态，保留本机数据。
  Future<void> _handleUnauthorized([String? hint]) async {
    await _clearAuth();
    _set(
      _readState().copyWith(
        busy: false,
        error: hint ?? '登录已过期，请重新登录后再同步',
        clearMessage: true,
      ),
    );
  }

  // ------------------------------ 服务端地址 ------------------------------

  /// 保存私有云服务端地址并自动做一次连通性检测。
  /// 更换地址会清除当前登录态与同步游标（调用方应在有登录态时先向用户确认）。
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
    await _clearAuth(clearSync: false);
    await p.setString(kPrefSyncServerUrl, url);
    // 服务端地址变化可能改变离线资源清单来源，让下游重新解析并拉取
    ref.invalidate(downloadsControllerProvider);
    ref.invalidate(modelsControllerProvider);

    SyncState next = _readState().copyWith(serverUrl: url);
    _set(next.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      final SyncServerInfo info = await _api.health(url);
      next = _cur.copyWith(serverInfo: info);
      _ok(
        next,
        info.distReady
            ? '服务端地址已保存，连接正常：${info.service} v${info.version}（资源目录就绪），请登录或注册账号'
            : '服务端地址已保存，连接正常：${info.service} v${info.version}（仅账号与同步可用），请登录或注册账号',
      );
    } on SyncException catch (e) {
      _error(
        _cur,
        '服务端地址已保存，但连接失败：${e.message}（可稍后点「测试连接」重试）',
      );
    } catch (e) {
      _error(_cur, '服务端地址已保存，但连接失败：$e');
    }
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
        _cur.copyWith(serverInfo: info),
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

  /// 注册新账号；[nickname] 留空时服务端默认使用用户名。
  Future<bool> register(
    String username,
    String password, {
    String? nickname,
  }) {
    return _auth(username, password, isRegister: true, nickname: nickname);
  }

  Future<bool> login(String username, String password) {
    return _auth(username, password, isRegister: false);
  }

  Future<bool> _auth(
    String username,
    String password, {
    required bool isRegister,
    String? nickname,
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
          ? await _api.register(
              cur.serverUrl,
              u,
              password,
              nickname: nickname,
            )
          : await _api.login(cur.serverUrl, u, password);
      final String oldUserId = cur.user?.id ?? '';
      // 切换账号时本地影子与游标必须重置，避免把上一个账号的同步状态带过去
      if (oldUserId != res.user.id &&
          (oldUserId.isNotEmpty ||
              cur.username.toLowerCase() != res.user.username.toLowerCase())) {
        await _service.clearLocalSyncState();
      }
      await _prefs.setString(kPrefSyncToken, res.token);
      await _persistUser(res.user);
      await _prefs.setBool(kPrefSyncEnabled, true);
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

  /// 从服务端刷新账号资料（跨设备修改昵称/头像后对齐）。
  Future<bool> refreshProfile({bool silent = true}) async {
    final SyncState cur = _cur;
    if (cur.busy || !cur.loggedIn) return false;
    final String token = _prefs.getString(kPrefSyncToken) ?? '';
    if (token.isEmpty) return false;
    try {
      final SyncUser fresh = await _api.me(cur.serverUrl, token);
      await _persistUser(fresh);
      if (!ref.mounted) return true;
      _set(_readState().copyWith(clearMessage: silent, clearError: silent));
      return true;
    } on SyncException catch (e) {
      if (e.isUnauthorized) {
        await _handleUnauthorized();
      } else if (!silent) {
        _error(_cur, '刷新资料失败：${e.message}');
      }
      return false;
    } catch (e) {
      if (!silent) _error(_cur, '刷新资料失败：$e');
      return false;
    }
  }

  /// 更新云端账号昵称与/或头像（头像为压缩后的 JPEG/PNG/WebP data URL）。
  Future<bool> updateProfile({
    String? nickname,
    String? avatarDataUrl,
    bool clearAvatar = false,
  }) async {
    final SyncState cur = _cur;
    if (cur.busy) return false;
    if (!cur.loggedIn) {
      _error(cur, '请先登录');
      return false;
    }
    final String token = _prefs.getString(kPrefSyncToken) ?? '';
    if (token.isEmpty) {
      _error(cur, '请先登录');
      return false;
    }
    _set(cur.copyWith(busy: true, clearError: true, clearMessage: true));
    try {
      final SyncUser fresh = await _api.updateProfile(
        cur.serverUrl,
        token,
        nickname: nickname,
        avatarDataUrl: avatarDataUrl,
        clearAvatar: clearAvatar,
      );
      await _persistUser(fresh);
      _set(
        _readState().copyWith(
          busy: false,
          message: '个人资料已保存到云端',
          clearError: true,
        ),
      );
      return true;
    } on SyncException catch (e) {
      if (e.isUnauthorized) {
        await _handleUnauthorized();
      } else {
        _error(_cur, e.message);
      }
      return false;
    } catch (e) {
      _error(_cur, '保存资料失败：$e');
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
    await _clearAuth();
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
      if (e.isUnauthorized) {
        await _handleUnauthorized();
      } else {
        _error(_cur, e.message);
      }
      return false;
    } catch (e) {
      _error(_cur, '注销失败：$e');
      return false;
    }
    await _clearAuth();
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
        await _handleUnauthorized();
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

/// 读取当前会话令牌（供需要附带 Bearer 头的云端头像展示使用）。
String readSyncToken(WidgetRef ref) {
  try {
    return ref.read(sharedPreferencesProvider).getString(kPrefSyncToken) ?? '';
  } catch (_) {
    return '';
  }
}
