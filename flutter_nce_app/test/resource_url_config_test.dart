import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/network/resource_url_config.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ResourceUrlConfig.rewrite（GitHub 镜像重写）', () {
    const String gh =
        'https://github.com/your-name/nce-resources/releases/download/v1/model.tar.gz';
    const String ghRaw =
        'https://raw.githubusercontent.com/your-name/nce-resources/main/manifest.json';
    const String lan = 'http://192.168.1.8:8000/packs/NCE1.zip';

    test('默认不重写任何地址', () {
      const ResourceUrlConfig cfg = ResourceUrlConfig();
      expect(cfg.hasMirror, isFalse);
      expect(cfg.rewrite(gh), gh);
      expect(cfg.rewrite(lan), lan);
    });

    test('预设镜像仅重写 GitHub 域名，局域网地址不变', () {
      const ResourceUrlConfig ghProxy = ResourceUrlConfig(
        mirror: GithubMirrorPreset.ghProxy,
      );
      expect(ghProxy.mirrorPrefix, 'https://gh-proxy.com/');
      expect(ghProxy.rewrite(gh), 'https://gh-proxy.com/$gh');
      // 已经不在 GitHub 域名下的地址（即使包含 github.com 字样）不重写
      expect(
        ghProxy.rewrite('https://cdn.example.com/github.com/model.zip'),
        'https://cdn.example.com/github.com/model.zip',
      );
      expect(ghProxy.rewrite(lan), lan);

      const ResourceUrlConfig ghFast = ResourceUrlConfig(
        mirror: GithubMirrorPreset.ghFast,
      );
      expect(ghFast.rewrite(ghRaw), 'https://ghfast.top/$ghRaw');
    });

    test('自定义前缀：自动补全斜杠或使用 {url} 模板', () {
      const ResourceUrlConfig plain = ResourceUrlConfig(
        mirror: GithubMirrorPreset.custom,
        customPrefix: 'https://mirror.example',
      );
      expect(plain.mirrorPrefix, 'https://mirror.example/');
      expect(plain.rewrite(gh), 'https://mirror.example/$gh');

      const ResourceUrlConfig tpl = ResourceUrlConfig(
        mirror: GithubMirrorPreset.custom,
        customPrefix: 'https://mirror.example/?url={url}',
      );
      expect(tpl.mirrorPrefix, 'https://mirror.example/?url={url}');
      expect(tpl.rewrite(gh), 'https://mirror.example/?url=$gh');
      expect(tpl.rewrite(lan), lan);

      // 非 http(s) 前缀视为无效，不重写
      const ResourceUrlConfig invalid = ResourceUrlConfig(
        mirror: GithubMirrorPreset.custom,
        customPrefix: 'mirror.example',
      );
      expect(invalid.hasMirror, isFalse);
      expect(invalid.rewrite(gh), gh);
    });
  });

  group('ResourceUrlConfigController 持久化', () {
    test('默认值、切换预设与保存自定义前缀都写入 SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);

      expect(container.read(resourceUrlConfigProvider).mirror, GithubMirrorPreset.none);
      final ResourceUrlConfigController ctrl = container.read(
        resourceUrlConfigProvider.notifier,
      );

      await ctrl.setMirror(GithubMirrorPreset.ghProxy);
      expect(container.read(resourceUrlConfigProvider).mirror, GithubMirrorPreset.ghProxy);
      expect(sp.getString(kPrefGithubMirrorPreset), 'ghProxy');

      await ctrl.setMirror(GithubMirrorPreset.custom);
      await ctrl.setCustomPrefix('https://mirror.example/?url={url}');
      final ResourceUrlConfig cfg = container.read(resourceUrlConfigProvider);
      expect(cfg.mirror, GithubMirrorPreset.custom);
      expect(cfg.customPrefix, 'https://mirror.example/?url={url}');
      expect(sp.getString(kPrefGithubMirrorPreset), 'custom');
      expect(sp.getString(kPrefGithubMirrorCustom), 'https://mirror.example/?url={url}');
      expect(
        cfg.rewrite('https://github.com/a/b/releases/download/v1/m.bin'),
        'https://mirror.example/?url=https://github.com/a/b/releases/download/v1/m.bin',
      );
    });

    test('启动时从已有偏好读取，未知预设回退 none', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kPrefGithubMirrorPreset: 'ghFast',
        kPrefGithubMirrorCustom: 'https://mirror.example/',
      });
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      );
      addTearDown(container.dispose);
      final ResourceUrlConfig cfg = container.read(resourceUrlConfigProvider);
      expect(cfg.mirror, GithubMirrorPreset.ghFast);
      expect(cfg.customPrefix, 'https://mirror.example/');
      expect(cfg.mirrorPrefix, 'https://ghfast.top/');

      SharedPreferences.setMockInitialValues(<String, Object>{
        kPrefGithubMirrorPreset: 'unknown',
      });
      final SharedPreferences sp2 = await SharedPreferences.getInstance();
      final ProviderContainer c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp2)],
      );
      addTearDown(c2.dispose);
      expect(c2.read(resourceUrlConfigProvider).mirror, GithubMirrorPreset.none);
    });

    test('缺少偏好存储时不抛错，仅内存更新', () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final ResourceUrlConfigController ctrl = container.read(
        resourceUrlConfigProvider.notifier,
      );
      await ctrl.setMirror(GithubMirrorPreset.ghProxy);
      expect(
        container.read(resourceUrlConfigProvider).mirror,
        GithubMirrorPreset.ghProxy,
      );
    });
  });
}
