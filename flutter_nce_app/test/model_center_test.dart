import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/core/storage/storage_providers.dart';
import 'package:english_learn/features/models/application/models_controller.dart';
import 'package:english_learn/features/models/data/model_installer.dart';
import 'package:english_learn/features/models/data/models_api.dart';
import 'package:english_learn/features/models/domain/asr_model_info.dart';
import 'package:english_learn/features/models/domain/models_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _makeZip(Map<String, List<int>> files) {
  final Archive archive = Archive();
  files.forEach((String name, List<int> data) {
    archive.addFile(ArchiveFile(name, data.length, data));
  });
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

String _sha256(Uint8List bytes) => sha256.convert(bytes).toString();

class _ModelServer {
  _ModelServer(this._server, this.port);

  final HttpServer _server;
  final int port;
  String version = '1.0.0';
  Uint8List? zipBytes;
  String? zipSha;
  String modelId = 'test-model';
  String get manifestUrl => 'http://127.0.0.1:$port/manifest.json';

  void setModel({required Uint8List zip, required String version}) {
    zipBytes = zip;
    zipSha = _sha256(zip);
    this.version = version;
  }

  static Future<_ModelServer> start() async {
    final HttpServer server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final _ModelServer ms = _ModelServer(server, server.port);
    server.listen((HttpRequest req) async {
      final String path = req.uri.path;
      if (path == '/models/manifest.json') {
        final Map<String, dynamic> manifest = <String, dynamic>{
          'schemaVersion': 1,
          'models': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': ms.modelId,
              'role': 'shadowing_score',
              'name': '跟读评分模型（测试）',
              'runtime': 'sherpa-onnx',
              'version': ms.version,
              'sizeBytes': ms.zipBytes?.length ?? 0,
              'sha256': ms.zipSha ?? '',
              'url': 'models/${ms.modelId}.zip',
              'description': '测试模型',
              'files': <String>['model.onnx'],
            },
          ],
        };
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode(manifest));
        await req.response.close();
        return;
      }
      if (path == '/models/${ms.modelId}.zip') {
        final Uint8List bytes = ms.zipBytes ?? Uint8List(0);
        req.response.headers.contentType = ContentType('application', 'zip');
        req.response.headers.contentLength = bytes.length;
        req.response.add(bytes);
        await req.response.close();
        return;
      }
      req.response.statusCode = 404;
      await req.response.close();
    });
    return ms;
  }

  Future<void> close() => _server.close(force: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // 允许本地 HttpServer 真实网络（flutter_test 默认拦截）

  group('ModelsApi / 模型清单 URL', () {
    test('由资源 manifest 地址推导 models/manifest.json', () {
      expect(
        ModelsApi.modelsManifestUrl('http://192.168.1.2:8000/manifest.json'),
        'http://192.168.1.2:8000/models/manifest.json',
      );
      expect(
        ModelsApi.modelsManifestUrl('http://host:8000/'),
        'http://host:8000/models/manifest.json',
      );
    });

    test('ModelsManifest 解析条目与角色', () {
      final ModelsManifest m = ModelsManifest.fromJson(<String, dynamic>{
        'schemaVersion': 1,
        'models': <dynamic>[
          <String, dynamic>{
            'id': 'a',
            'role': 'realtime_align',
            'name': '实时',
            'version': '2.0.0',
            'sizeBytes': 100,
            'sha256': 'abc',
            'url': 'models/a.zip',
          },
        ],
      });
      expect(m.models.single.modelRole, ModelRole.realtimeAlign);
      expect(m.models.single.version, '2.0.0');
    });
  });

  group('word_tts 模型清单与安装', () {
    test('解析 tts 配置与 word_tts 角色', () {
      final ModelsManifest m = ModelsManifest.fromJson(<String, dynamic>{
        'schemaVersion': 1,
        'models': <dynamic>[
          <String, dynamic>{
            'id': 'tts-kokoro-int8-multi-lang-v1_1',
            'role': 'word_tts',
            'name': '单词朗读语音模型',
            'runtime': 'sherpa-onnx',
            'version': '1.0.0',
            'sizeBytes': 123,
            'sha256': 'abc',
            'url': 'models/tts.zip',
            'files': <String>['model.int8.onnx', 'voices.bin'],
            'tts': <String, dynamic>{
              'family': 'kokoro',
              'model': 'model.int8.onnx',
              'voices': 'voices.bin',
              'tokens': 'tokens.txt',
              'lexicons': <String>['lexicon-us-en.txt', 'lexicon-zh.txt'],
              'ruleFsts': <String>['date-zh.fst'],
              'voiceIds': <String, dynamic>{'us': 0, 'uk': 2, 'zh': 3},
            },
          },
        ],
      });
      final AsrModelInfo info = m.models.single;
      expect(info.modelRole, ModelRole.wordTts);
      expect(info.tts, isNotNull);
      expect(info.tts!.family, 'kokoro');
      expect(info.tts!.model, 'model.int8.onnx');
      expect(info.tts!.lexicons, <String>['lexicon-us-en.txt', 'lexicon-zh.txt']);
      expect(info.tts!.ruleFsts, <String>['date-zh.fst']);
      expect(info.tts!.voiceId('us', 9), 0);
      expect(info.tts!.voiceId('uk', 9), 2);
      expect(info.tts!.voiceId('zh', 9), 3);
      expect(info.tts!.voiceId('missing', 9), 9);
      // 往返序列化
      final TtsModelSpec round = TtsModelSpec.fromJson(info.tts!.toJson());
      expect(round.model, info.tts!.model);
      expect(round.voiceIds, info.tts!.voiceIds);
    });

    test('模型安装器支持子目录与 .bin/.fst 等 TTS 文件，拒绝非常规后缀', () async {
      final Directory dir = Directory.systemTemp.createTempSync('nce_tts_model_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final ModelInstaller installer = ModelInstaller(
        modelsDir: Directory('${dir.path}/models'),
      );
      final Uint8List zip = _makeZip(<String, List<int>>{
        'model.int8.onnx': List<int>.generate(64, (int i) => i),
        'voices.bin': List<int>.generate(32, (int i) => i),
        'tokens.txt': utf8.encode('a b c'),
        'date-zh.fst': List<int>.generate(8, (int i) => i),
        'dict/jieba.dict.utf8': utf8.encode('dict'),
      });
      final File zipFile = File('${dir.path}/tts.zip')..writeAsBytesSync(zip);
      final AsrModelInfo info = AsrModelInfo(
        id: 'tts-test',
        role: 'word_tts',
        name: 'tts',
        runtime: 'sherpa-onnx',
        version: '1.0.0',
        sizeBytes: zip.length,
        sha256: _sha256(zip),
        url: 'models/tts.zip',
        files: const <String>[
          'model.int8.onnx',
          'voices.bin',
          'tokens.txt',
          'date-zh.fst',
          'dict/jieba.dict.utf8',
        ],
      );
      await installer.installFromZip(info: info, zipFile: zipFile);
      expect(installer.verifyQuickSync('tts-test'), isTrue);
      expect(await installer.verify('tts-test', deep: true), isTrue);
      expect(
        File('${installer.modelDir('tts-test').path}/dict/jieba.dict.utf8').existsSync(),
        isTrue,
      );

      // 非常规后缀（.sh）被拒绝
      final Uint8List bad = _makeZip(<String, List<int>>{
        'run.sh': utf8.encode('echo hi'),
      });
      final File badFile = File('${dir.path}/bad.zip')..writeAsBytesSync(bad);
      await expectLater(
        installer.installFromZip(
          info: AsrModelInfo(
            id: 'bad-tts',
            role: 'word_tts',
            name: 'bad',
            runtime: 'sherpa-onnx',
            version: '1.0.0',
            sizeBytes: bad.length,
            sha256: _sha256(bad),
            url: 'models/bad.zip',
          ),
          zipFile: badFile,
        ),
        throwsA(isA<ModelInstallException>()),
      );
    });
  });

  group('ModelInstaller 校验与损坏检测', () {
    late Directory dir;
    late ModelInstaller installer;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('nce_model_test_');
      installer = ModelInstaller(modelsDir: Directory('${dir.path}/models'));
    });

    tearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    test('sha256 不匹配拒绝安装；合法 zip 安装后可快速/深度校验；篡改后校验失败', () async {
      final Uint8List zip = _makeZip(<String, List<int>>{
        'model.onnx': List<int>.generate(32, (int i) => i),
        'tokens.txt': utf8.encode('a b c'),
      });
      final File zipFile = File('${dir.path}/m.zip')..writeAsBytesSync(zip);
      final AsrModelInfo info = AsrModelInfo(
        id: 'm1',
        role: 'shadowing_score',
        name: 'm',
        runtime: 'sherpa-onnx',
        version: '1.0.0',
        sizeBytes: zip.length,
        sha256: '0' * 64,
        url: 'models/m1.zip',
        files: const <String>['model.onnx', 'tokens.txt'],
      );
      await expectLater(
        installer.installFromZip(info: info, zipFile: zipFile),
        throwsA(isA<ModelInstallException>()),
      );
      final AsrModelInfo ok = AsrModelInfo(
        id: info.id,
        role: info.role,
        name: info.name,
        runtime: info.runtime,
        version: info.version,
        sizeBytes: info.sizeBytes,
        sha256: _sha256(zip),
        url: info.url,
        files: info.files,
      );
      await installer.installFromZip(info: ok, zipFile: zipFile);
      expect(await installer.verify('m1', deep: true), isTrue);
      // 篡改同长度内容 → 快速校验（仅大小）通过，深度校验失败
      final File target = File('${installer.modelDir('m1').path}/model.onnx');
      final List<int> changed = target.readAsBytesSync();
      changed[0] = changed[0] ^ 0xFF;
      target.writeAsBytesSync(changed);
      expect(await installer.verify('m1', deep: false), isTrue);
      expect(await installer.verify('m1', deep: true), isFalse);
      target.deleteSync();
      expect(await installer.verify('m1', deep: false), isFalse);
    });

    test('非法 zip 条目（路径穿越）被拒绝', () async {
      final Uint8List zip = _makeZip(<String, List<int>>{
        '../evil.onnx': <int>[1, 2, 3],
      });
      final File zipFile = File('${dir.path}/bad.zip')..writeAsBytesSync(zip);
      final AsrModelInfo info = AsrModelInfo(
        id: 'bad',
        role: 'shadowing_score',
        name: 'bad',
        runtime: 'sherpa-onnx',
        version: '1.0.0',
        sizeBytes: zip.length,
        sha256: _sha256(zip),
        url: 'models/bad.zip',
        files: const <String>[],
      );
      await expectLater(
        installer.installFromZip(info: info, zipFile: zipFile),
        throwsA(isA<ModelInstallException>()),
      );
    });
  });

  group('ModelsController：下载→启用→校验→损坏→更新→删除', () {
    late _ModelServer server;
    late Directory dir;
    late AppDatabase db;
    late SharedPreferences sp;
    late ProviderContainer container;

    Future<void> pumpContainer() async {
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          appDatabaseProvider.overrideWithValue(db),
          resourceStorageProvider.overrideWith(
            (Ref ref) async => ResourceStorage(rootDir: dir),
          ),
        ],
      );
    }

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      sp = await SharedPreferences.getInstance();
      server = await _ModelServer.start();
      await sp.setString(kPrefManifestUrl, server.manifestUrl);
      dir = Directory.systemTemp.createTempSync('nce_models_ctrl_');
      db = AppDatabase(NativeDatabase.memory());
      server.setModel(
        zip: _makeZip(<String, List<int>>{
          'model.onnx': List<int>.generate(64, (int i) => i % 251),
        }),
        version: '1.0.0',
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
      await server.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    test('完整生命周期与损坏/更新检测', () async {
      await pumpContainer();
      final ModelsController c = container.read(
        modelsControllerProvider.notifier,
      );
      final ModelsState s0 = await container.read(
        modelsControllerProvider.future,
      );
      expect(s0.models, hasLength(1));
      expect(s0.models.single.status, ModelStatus.notDownloaded);

      await c.download(server.modelId);
      ModelsState s1 = container.read(modelsControllerProvider).value!;
      expect(s1.models.single.status, ModelStatus.installed);
      expect(s1.models.single.enabled, isTrue);
      expect(s1.models.single.installedVersion, '1.0.0');
      expect(
        File('${dir.path}/models/test-model/model.onnx').existsSync(),
        isTrue,
      );
      final List<AsrModel> rows = await db.select(db.asrModels).get();
      expect(rows.single.status, 'downloaded');
      expect(rows.single.enabled, isTrue);

      await c.setEnabled(server.modelId, false);
      s1 = container.read(modelsControllerProvider).value!;
      expect(s1.models.single.enabled, isFalse);
      await c.setEnabled(server.modelId, true);
      expect(
        container.read(modelsControllerProvider).value!.models.single.enabled,
        isTrue,
      );

      expect(await c.verifyDeep(server.modelId), isTrue);

      // 清单版本更新 → 显示「有更新」且不强制升级
      server.setModel(
        zip: _makeZip(<String, List<int>>{
          'model.onnx': <int>[9, 9, 9],
        }),
        version: '1.1.0',
      );
      await c.refresh();
      final ModelsState s2 = container.read(modelsControllerProvider).value!;
      expect(s2.models.single.hasUpdate, isTrue);
      expect(s2.models.single.installedVersion, '1.0.0');
      expect(s2.models.single.enabled, isTrue);

      // 破坏文件 → refresh 检测为损坏并自动关闭启用
      File('${dir.path}/models/test-model/model.onnx').deleteSync();
      await c.refresh();
      final ModelsState s3 = container.read(modelsControllerProvider).value!;
      expect(s3.models.single.status, ModelStatus.corrupt);
      expect(s3.models.single.enabled, isFalse);
      final AsrModel rowCorrupt = (await db.select(db.asrModels).get()).single;
      expect(rowCorrupt.status, 'corrupt');
      expect(rowCorrupt.enabled, isFalse);

      // 重新下载更新版本
      await c.download(server.modelId);
      final ModelsState s4 = container.read(modelsControllerProvider).value!;
      expect(s4.models.single.status, ModelStatus.installed);
      expect(s4.models.single.installedVersion, '1.1.0');
      expect(s4.models.single.hasUpdate, isFalse);

      // 删除
      await c.deleteModel(server.modelId);
      final ModelsState s5 = container.read(modelsControllerProvider).value!;
      expect(s5.models.single.status, ModelStatus.notDownloaded);
      expect(s5.models.single.enabled, isFalse);
      expect(
        Directory('${dir.path}/models/${server.modelId}').existsSync(),
        isFalse,
      );
      expect(await db.select(db.asrModels).get(), isEmpty);
    });

    test('下载失败（sha256 不匹配）回退为未下载并显示错误', () async {
      await pumpContainer();
      final ModelsController c = container.read(
        modelsControllerProvider.notifier,
      );
      await container.read(modelsControllerProvider.future);
      server.zipBytes = _makeZip(<String, List<int>>{
        'model.onnx': <int>[1, 2],
      });
      await c.download(server.modelId);
      final ModelsState s = container.read(modelsControllerProvider).value!;
      expect(s.models.single.status, ModelStatus.notDownloaded);
      expect(s.models.single.error, contains('sha256'));
      expect(Directory('${dir.path}/models/test-model').existsSync(), isFalse);
    });

    test('存在未完成下载时展示断点续传进度', () async {
      await pumpContainer();
      final Directory tmp = Directory('${dir.path}/models/.tmp');
      tmp.createSync(recursive: true);
      File(
        '${tmp.path}/${server.modelId}.zip.part',
      ).writeAsBytesSync(List<int>.generate(1024, (int i) => i % 251));
      final ModelsState s = await container.read(
        modelsControllerProvider.future,
      );
      expect(s.models.single.status, ModelStatus.notDownloaded);
      expect(s.models.single.receivedBytes, 1024);
      expect(s.models.single.error, contains('断点续传'));
    });
  });
}
