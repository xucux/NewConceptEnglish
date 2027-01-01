import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 应用版本检查结果。
enum VersionCheckStatus { upToDate, updateAvailable, failed }

class VersionCheckResult {
  const VersionCheckResult(this.status, this.message, {this.latestVersion});

  final VersionCheckStatus status;
  final String message;
  final String? latestVersion;
}

/// 版本检查：读取本地版本，对比资源服务 manifest 的 `minAppVersion`。
/// 不强制升级，仅提示。
abstract class VersionCheckService {
  Future<VersionCheckResult> check({
    required String currentVersion,
    required String manifestUrl,
    required Future<Map<String, dynamic>?> Function(String url)
    fetchManifestJson,
  });
}

class DefaultVersionCheckService implements VersionCheckService {
  const DefaultVersionCheckService();

  @override
  Future<VersionCheckResult> check({
    required String currentVersion,
    required String manifestUrl,
    required Future<Map<String, dynamic>?> Function(String url)
    fetchManifestJson,
  }) async {
    try {
      final Map<String, dynamic>? json = await fetchManifestJson(manifestUrl);
      if (json == null) {
        return const VersionCheckResult(
          VersionCheckStatus.failed,
          '无法连接到资源服务，请检查地址与网络',
        );
      }
      final String? required = json['minAppVersion'] as String?;
      final String? latest = (json['latestAppVersion'] as String?) ?? required;
      if (latest != null && compareVersions(latest, currentVersion) > 0) {
        return VersionCheckResult(
          VersionCheckStatus.updateAvailable,
          '发现新版本 $latest（当前 $currentVersion）',
          latestVersion: latest,
        );
      }
      return VersionCheckResult(
        VersionCheckStatus.upToDate,
        '当前已是最新版本 $currentVersion',
      );
    } catch (e) {
      return VersionCheckResult(VersionCheckStatus.failed, '检查更新失败：$e');
    }
  }
}

/// 语义化版本比较：`1.2.3` > `1.2.0`，忽略 `+build` 后缀。
int compareVersions(String a, String b) {
  List<int> parse(String v) {
    final String core = v.split('+').first.split('-').first;
    return core.split('.').map((String p) => int.tryParse(p) ?? 0).toList();
  }

  final List<int> pa = parse(a);
  final List<int> pb = parse(b);
  final int len = pa.length > pb.length ? pa.length : pb.length;
  for (int i = 0; i < len; i++) {
    final int va = i < pa.length ? pa[i] : 0;
    final int vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

/// 意见反馈本地存储（不联网上传；所有内容只保存在本机）。
class FeedbackStore {
  FeedbackStore(this._prefs);

  final SharedPreferences _prefs;

  static const String kFeedbackListKey = 'feedback.records';

  List<Map<String, dynamic>> loadAll() {
    final String? raw = _prefs.getString(kFeedbackListKey);
    if (raw == null || raw.isEmpty) return const <Map<String, dynamic>>[];
    try {
      final dynamic d = jsonDecode(raw);
      if (d is List) {
        return d
            .whereType<Map>()
            .map((Map e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return const <Map<String, dynamic>>[];
  }

  Future<void> append({
    required String type,
    required String content,
    String contact = '',
  }) async {
    final List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(loadAll());
    list.insert(0, <String, dynamic>{
      'type': type,
      'content': content,
      'contact': contact,
      'createdAt': DateTime.now().toIso8601String(),
    });
    // 仅保留最近 50 条
    final List<Map<String, dynamic>> trimmed = list.length > 50
        ? list.sublist(0, 50)
        : list;
    await _prefs.setString(kFeedbackListKey, jsonEncode(trimmed));
  }
}
