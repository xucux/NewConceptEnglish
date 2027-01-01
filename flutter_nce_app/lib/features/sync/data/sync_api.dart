import 'package:dio/dio.dart';

import '../domain/sync_models.dart';

/// 账号与同步接口抽象（测试可替换为 Fake）。
abstract class SyncApi {
  Future<SyncServerInfo> health(String serverUrl);
  Future<SyncAuthResult> register(
    String serverUrl,
    String username,
    String password, {
    String? nickname,
  });
  Future<SyncAuthResult> login(
    String serverUrl,
    String username,
    String password,
  );
  Future<SyncUser> me(String serverUrl, String token);
  Future<SyncUser> updateProfile(
    String serverUrl,
    String token, {
    String? nickname,
    String? avatarDataUrl,
    bool clearAvatar = false,
  });
  Future<void> logout(String serverUrl, String token);
  Future<void> deleteAccount(String serverUrl, String token, String password);
  Future<SyncPushResponse> push(
    String serverUrl,
    String token,
    List<SyncChange> changes,
  );
  Future<SyncPullResponse> pull(
    String serverUrl,
    String token, {
    required int since,
    int limit = 200,
  });
}

/// 基于 Dio 的 HTTP 实现。服务端返回 `{"error":"..."}` 时透传中文原因。
class HttpSyncApi implements SyncApi {
  HttpSyncApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              sendTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: const <String, dynamic>{
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
              // 统一在下面判断状态码，便于解析错误信息。
              validateStatus: (int? _) => true,
            ),
          );

  final Dio _dio;

  String _u(String base, String path) {
    final String b = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    return '$b$path';
  }

  Never _fail(Response<dynamic> res) {
    String message = '服务端返回错误（${res.statusCode}）';
    final dynamic data = res.data;
    if (data is Map && data['error'] != null) {
      message = data['error'].toString();
    } else if (data is String && data.trim().isNotEmpty) {
      message = data.trim();
    }
    throw SyncException(message, statusCode: res.statusCode);
  }

  Future<dynamic> _send(
    Future<Response<dynamic>> Function() call, {
    bool Function(int status)? ok,
  }) async {
    Response<dynamic> res;
    try {
      res = await call();
    } on DioException catch (e) {
      final String reason;
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          reason = '连接服务端超时，请检查服务端地址与网络';
        case DioExceptionType.connectionError:
          reason = '无法连接到服务端，请检查地址是否正确、服务是否已启动';
        default:
          reason = '网络请求失败：${e.message ?? e.type.name}';
      }
      throw SyncException(reason);
    }
    final int status = res.statusCode ?? 0;
    final bool valid = ok != null
        ? ok(status)
        : status >= 200 && status < 300;
    if (!valid) _fail(res);
    return res.data;
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const SyncException('服务端返回格式不正确');
  }

  Options _auth(String token) => Options(
    headers: <String, dynamic>{'Authorization': 'Bearer $token'},
  );

  @override
  Future<SyncServerInfo> health(String serverUrl) async {
    final Map<String, dynamic> m = _asMap(
      await _send(() => _dio.get<dynamic>(_u(serverUrl, '/health'))),
    );
    return SyncServerInfo(
      version: asString(m['version']),
      service: asString(m['service']),
      distReady: m['distReady'] == true,
    );
  }

  @override
  Future<SyncAuthResult> register(
    String serverUrl,
    String username,
    String password, {
    String? nickname,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'username': username,
      'password': password,
    };
    final String? cleanNickname = nickname?.trim();
    if (cleanNickname != null && cleanNickname.isNotEmpty) {
      body['nickname'] = cleanNickname;
    }
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.post<dynamic>(
          _u(serverUrl, '/api/v1/auth/register'),
          data: body,
        ),
      ),
    );
    return SyncAuthResult.fromJson(m);
  }

  @override
  Future<SyncAuthResult> login(
    String serverUrl,
    String username,
    String password,
  ) async {
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.post<dynamic>(
          _u(serverUrl, '/api/v1/auth/login'),
          data: <String, dynamic>{'username': username, 'password': password},
        ),
      ),
    );
    return SyncAuthResult.fromJson(m);
  }

  @override
  Future<SyncUser> me(String serverUrl, String token) async {
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.get<dynamic>(
          _u(serverUrl, '/api/v1/me'),
          options: _auth(token),
        ),
      ),
    );
    return SyncUser.fromJson(
      (m['user'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
    );
  }

  @override
  Future<SyncUser> updateProfile(
    String serverUrl,
    String token, {
    String? nickname,
    String? avatarDataUrl,
    bool clearAvatar = false,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (nickname != null) body['nickname'] = nickname;
    if (clearAvatar) {
      body['avatar'] = null;
    } else if (avatarDataUrl != null) {
      body['avatar'] = avatarDataUrl;
    }
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.patch<dynamic>(
          _u(serverUrl, '/api/v1/me'),
          data: body,
          options: _auth(token),
        ),
      ),
    );
    return SyncUser.fromJson(
      (m['user'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
    );
  }

  @override
  Future<void> logout(String serverUrl, String token) async {
    await _send(
      () => _dio.post<dynamic>(
        _u(serverUrl, '/api/v1/auth/logout'),
        options: _auth(token),
      ),
    );
  }

  @override
  Future<void> deleteAccount(
    String serverUrl,
    String token,
    String password,
  ) async {
    await _send(
      () => _dio.delete<dynamic>(
        _u(serverUrl, '/api/v1/me'),
        data: <String, dynamic>{'password': password},
        options: _auth(token),
      ),
    );
  }

  @override
  Future<SyncPushResponse> push(
    String serverUrl,
    String token,
    List<SyncChange> changes,
  ) async {
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.post<dynamic>(
          _u(serverUrl, '/api/v1/sync/push'),
          data: <String, dynamic>{
            'changes': changes.map((SyncChange c) => c.toJson()).toList(),
          },
          options: _auth(token),
        ),
      ),
    );
    final List<SyncPushResult> results =
        ((m['results'] as List?) ?? const <dynamic>[])
            .map(
              (dynamic e) =>
                  SyncPushResult.fromJson((e as Map).cast<String, dynamic>()),
            )
            .toList();
    return SyncPushResponse(
      results: results,
      serverRev: asInt(m['serverRev']),
    );
  }

  @override
  Future<SyncPullResponse> pull(
    String serverUrl,
    String token, {
    required int since,
    int limit = 200,
  }) async {
    final Map<String, dynamic> m = _asMap(
      await _send(
        () => _dio.get<dynamic>(
          _u(serverUrl, '/api/v1/sync/pull'),
          queryParameters: <String, dynamic>{'since': since, 'limit': limit},
          options: _auth(token),
        ),
      ),
    );
    return SyncPullResponse.fromJson(m);
  }
}
