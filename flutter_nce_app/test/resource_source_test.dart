import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/network/resource_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('normalizeServerBaseUrl：补协议、去尾斜杠、拒绝带路径与非法地址', () {
    expect(normalizeServerBaseUrl(' 192.168.1.5:8080/ '), 'http://192.168.1.5:8080');
    expect(normalizeServerBaseUrl('https://nce.example.com///'), 'https://nce.example.com');
    expect(normalizeServerBaseUrl('http://127.0.0.1:8080/manifest.json'), isNull);
    expect(normalizeServerBaseUrl('ftp://bad'), isNull);
    expect(normalizeServerBaseUrl(''), isNull);
  });

  test('manifestUrlOfServer：由服务端 base 推导 manifest.json', () {
    expect(
      manifestUrlOfServer('http://192.168.1.5:8080/'),
      'http://192.168.1.5:8080/manifest.json',
    );
    expect(manifestUrlOfServer(''), kDefaultManifestUrl);
  });

  test('readResourceSource：未设置来源时，存在 sync.serverUrl 即跟随服务端', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kPrefSyncServerUrl: 'http://192.168.1.5:8080',
    });
    final ResourceSource s = readResourceSource(await SharedPreferences.getInstance());
    expect(s.mode, ResourceSourceMode.syncServer);
    expect(s.usingSyncServer, isTrue);
    expect(s.missingSyncServerUrl, isFalse);
    expect(s.effectiveManifestUrl, 'http://192.168.1.5:8080/manifest.json');
  });

  test('readResourceSource：无 sync.serverUrl 时沿用自定义/GitHub 默认地址', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kPrefManifestUrl: 'http://10.0.2.2:8000/manifest.json',
    });
    final ResourceSource s = readResourceSource(await SharedPreferences.getInstance());
    expect(s.mode, ResourceSourceMode.custom);
    expect(s.usingSyncServer, isFalse);
    expect(s.effectiveManifestUrl, 'http://10.0.2.2:8000/manifest.json');
  });

  test('readResourceSource：显式 custom 模式即使有 sync.serverUrl 也不跟随', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kPrefSyncServerUrl: 'http://192.168.1.5:8080',
      kPrefResourceSourceMode: 'custom',
      kPrefManifestUrl: kDefaultManifestUrl,
    });
    final ResourceSource s = readResourceSource(await SharedPreferences.getInstance());
    expect(s.mode, ResourceSourceMode.custom);
    expect(s.effectiveManifestUrl, kDefaultManifestUrl);
    expect(s.syncServerUrl, 'http://192.168.1.5:8080');
  });

  test('readResourceSource：跟随模式但服务端地址被清空时给出缺失标记', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kPrefResourceSourceMode: 'syncServer',
    });
    final ResourceSource s = readResourceSource(await SharedPreferences.getInstance());
    expect(s.mode, ResourceSourceMode.syncServer);
    expect(s.usingSyncServer, isFalse);
    expect(s.missingSyncServerUrl, isTrue);
  });
}
