import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';

/// 离线资源清单来源：跟随「账号与同步」的服务端地址，或使用自定义 manifest.json 地址。
enum ResourceSourceMode {
  syncServer('syncServer', '同步服务端'),
  custom('custom', '自定义地址');

  const ResourceSourceMode(this.key, this.label);

  final String key;
  final String label;

  static ResourceSourceMode fromKey(String? key) {
    for (final ResourceSourceMode m in values) {
      if (m.key == key) return m;
    }
    return custom;
  }
}

/// 规范化服务端 base 地址：自动补 `http://`、去末尾 `/`、拒绝带路径的地址。
/// 与「账号与同步」页保存的地址格式完全一致。
String? normalizeServerBaseUrl(String raw) {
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

/// 由服务端 base 地址推导资源清单地址（server_go / Python 资源服务均为 `/manifest.json`）。
String manifestUrlOfServer(String serverBaseUrl) {
  final String? base = normalizeServerBaseUrl(serverBaseUrl);
  if (base == null) return kDefaultManifestUrl;
  return '$base/manifest.json';
}

/// 当前生效的资源来源配置。
class ResourceSource {
  const ResourceSource({
    required this.mode,
    required this.syncServerUrl,
    required this.customManifestUrl,
  });

  final ResourceSourceMode mode;
  final String syncServerUrl;
  final String customManifestUrl;

  /// 是否正在跟随同步服务端且服务端地址已填写。
  bool get usingSyncServer =>
      mode == ResourceSourceMode.syncServer && syncServerUrl.isNotEmpty;

  /// 当前生效的 manifest.json 地址（资源包、模型清单、版本检查同源）。
  String get effectiveManifestUrl => usingSyncServer
      ? manifestUrlOfServer(syncServerUrl)
      : customManifestUrl;

  /// 跟随同步服务端但还没填服务端地址。
  bool get missingSyncServerUrl =>
      mode == ResourceSourceMode.syncServer && syncServerUrl.isEmpty;

  ResourceSource copyWith({
    ResourceSourceMode? mode,
    String? syncServerUrl,
    String? customManifestUrl,
  }) => ResourceSource(
    mode: mode ?? this.mode,
    syncServerUrl: syncServerUrl ?? this.syncServerUrl,
    customManifestUrl: customManifestUrl ?? this.customManifestUrl,
  );
}

/// 读取资源来源偏好。
///
/// 未显式设置来源时：若已在「账号与同步」填写服务端地址，则默认跟随该服务端，
/// 否则沿用 [kPrefManifestUrl]（内置默认 GitHub 直链或用户此前手填的地址）。
ResourceSource readResourceSource(SharedPreferences prefs) {
  final String syncServerUrl = prefs.getString(kPrefSyncServerUrl) ?? '';
  final String customManifestUrl =
      prefs.getString(kPrefManifestUrl) ?? kDefaultManifestUrl;
  final String? savedMode = prefs.getString(kPrefResourceSourceMode);
  final ResourceSourceMode mode = savedMode == null
      ? (syncServerUrl.isNotEmpty
            ? ResourceSourceMode.syncServer
            : ResourceSourceMode.custom)
      : ResourceSourceMode.fromKey(savedMode);
  return ResourceSource(
    mode: mode,
    syncServerUrl: syncServerUrl,
    customManifestUrl: customManifestUrl,
  );
}
