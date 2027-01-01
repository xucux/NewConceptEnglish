import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../storage/storage_providers.dart';

/// GitHub 资源下载镜像加速预设。
enum GithubMirrorPreset {
  none('none', '不使用镜像', ''),
  ghProxy('ghProxy', 'gh-proxy.com', 'https://gh-proxy.com/'),
  ghFast('ghFast', 'ghfast.top', 'https://ghfast.top/'),
  custom('custom', '自定义', '');

  const GithubMirrorPreset(this.key, this.label, this.prefix);

  final String key;
  final String label;

  /// 预设镜像前缀；GitHub 原始地址会拼在其后（如 `https://gh-proxy.com/https://github.com/...`）。
  final String prefix;

  static GithubMirrorPreset fromKey(String? key) {
    for (final GithubMirrorPreset p in values) {
      if (p.key == key) return p;
    }
    return none;
  }
}

/// 离线资源地址配置：资源服务器地址（存于 [kPrefManifestUrl]）与 GitHub 镜像加速前缀。
@immutable
class ResourceUrlConfig {
  const ResourceUrlConfig({
    this.mirror = GithubMirrorPreset.none,
    this.customPrefix = '',
  });

  final GithubMirrorPreset mirror;
  final String customPrefix;

  String get mirrorPrefix => switch (mirror) {
    GithubMirrorPreset.none => '',
    GithubMirrorPreset.ghProxy => GithubMirrorPreset.ghProxy.prefix,
    GithubMirrorPreset.ghFast => GithubMirrorPreset.ghFast.prefix,
    GithubMirrorPreset.custom => _normalizeCustom(customPrefix),
  };

  bool get hasMirror => mirrorPrefix.isNotEmpty;

  /// 是否对目标 URL 应用镜像重写（仅 GitHub 域名）。
  String rewrite(String url) {
    final String prefix = mirrorPrefix;
    if (prefix.isEmpty) return url;
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || !isGithubHost(uri.host)) return url;
    if (prefix.contains('{url}')) {
      return prefix.replaceAll('{url}', url);
    }
    return prefix.endsWith('/') ? '$prefix$url' : '$prefix/$url';
  }

  static bool isGithubHost(String host) {
    final String h = host.toLowerCase();
    return h == 'github.com' ||
        h == 'codeload.github.com' ||
        h == 'raw.githubusercontent.com' ||
        h.endsWith('.githubusercontent.com');
  }

  static String _normalizeCustom(String raw) {
    String p = raw.trim();
    if (p.isEmpty) return '';
    if (!p.startsWith('http://') && !p.startsWith('https://')) return '';
    if (p.contains('{url}')) return p;
    if (p.endsWith('/')) p = p.substring(0, p.length - 1);
    return '$p/';
  }
}

final resourceUrlConfigProvider =
    NotifierProvider<ResourceUrlConfigController, ResourceUrlConfig>(
      ResourceUrlConfigController.new,
    );

class ResourceUrlConfigController extends Notifier<ResourceUrlConfig> {
  SharedPreferences? _prefs;

  @override
  ResourceUrlConfig build() {
    try {
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      return ResourceUrlConfig(
        mirror: GithubMirrorPreset.fromKey(
          prefs.getString(kPrefGithubMirrorPreset),
        ),
        customPrefix: prefs.getString(kPrefGithubMirrorCustom) ?? '',
      );
    } catch (_) {
      _prefs = null;
      return const ResourceUrlConfig();
    }
  }

  Future<void> setMirror(GithubMirrorPreset preset) async {
    if (state.mirror == preset) return;
    state = ResourceUrlConfig(mirror: preset, customPrefix: state.customPrefix);
    await _write((SharedPreferences p) => p.setString(kPrefGithubMirrorPreset, preset.key));
  }

  Future<void> setCustomPrefix(String raw) async {
    final String value = raw.trim();
    if (state.customPrefix == value) return;
    state = ResourceUrlConfig(mirror: state.mirror, customPrefix: value);
    await _write((SharedPreferences p) => p.setString(kPrefGithubMirrorCustom, value));
  }

  Future<void> _write(Future<bool> Function(SharedPreferences) write) async {
    try {
      final SharedPreferences prefs =
          _prefs ?? ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      await write(prefs);
    } catch (_) {
      // 测试/未初始化偏好存储时仅保留内存状态
    }
  }
}
