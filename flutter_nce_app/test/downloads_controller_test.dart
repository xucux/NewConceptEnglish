import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/db/db_provider.dart';
import 'package:english_learn/core/storage/pack_models.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/features/books/data/drift_books_repository.dart';
import 'package:english_learn/features/downloads/application/downloads_controller.dart';
import 'package:english_learn/features/downloads/application/downloads_state.dart';
import 'package:english_learn/features/downloads/data/resource_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _packJson({String sentenceEn = 'Excuse me!'}) {
  return <String, dynamic>{
    'schemaVersion': 3,
    'dataVersion': 3,
    'packKey': 'NCE1',
    'bookId': 1,
    'name': '新概念英语第1册',
    'subtitle': '英语初阶',
    'totalLessons': 1,
    'coverUrl': null,
    'voices': <String>['us', 'uk'],
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Excuse Me!',
        'indexText': '1&2',
        'displayNo': '1-2',
        'usAudio': 'audio/us/l001.mp3',
        'ukAudio': 'audio/uk/l001.mp3',
        'durationMs': 37000,
        'ukDurationMs': 35000,
        'sentences': <Map<String, dynamic>>[
          <String, dynamic>{'seq': 1, 'kind': 'title', 'en': 'Lesson 1', 'cn': '第1课', 'startMs': 610, 'endMs': 2710, 'lrcStartMs': 610, 'lrcEndMs': 2710},
          <String, dynamic>{'seq': 2, 'kind': 'sentence', 'en': sentenceEn, 'cn': '打扰一下！', 'startMs': 2710, 'endMs': 5600, 'lrcStartMs': 2710, 'lrcEndMs': null},
        ],
        'words': <Map<String, dynamic>>[],
      },
    ],
  };
}

List<int> _buildZip() {
  final List<int> packBytes = utf8.encode(jsonEncode(_packJson()));
  final Archive archive = Archive()
    ..addFile(ArchiveFile('NCE1/pack.json', packBytes.length, packBytes));
  for (final String rel in <String>['audio/us/l001.mp3', 'audio/uk/l001.mp3']) {
    final List<int> data = List<int>.filled(15000, 3);
    archive.addFile(ArchiveFile('NCE1/$rel', data.length, data));
  }
  return ZipEncoder().encode(archive);
}

class _FakeApi extends ResourceApi {
  _FakeApi({required this.manifest, required this.packBytes});

  final PackManifest manifest;
  final List<int> packBytes;
  int downloadCalls = 0;

  @override
  Future<PackManifest> fetchManifest(String manifestUrl) async => manifest;

  @override
  Future<DownloadResult> downloadResumable({
    required Uri uri,
    required File target,
    int? expectedSize,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    downloadCalls++;
    await target.parent.create(recursive: true);
    final int half = packBytes.length ~/ 2;
    final IOSink sink = target.openWrite();
    sink.add(packBytes.sublist(0, half));
    await sink.flush();
    onProgress?.call(half, packBytes.length);
    sink.add(packBytes.sublist(half));
    await sink.close();
    onProgress?.call(packBytes.length, packBytes.length);
    return DownloadResult(
      received: packBytes.length,
      total: packBytes.length,
      resumed: false,
    );
  }
}

class _Harness {
  _Harness(this.container, this.db, this.storage, this.dir, this.fakeApi);

  final ProviderContainer container;
  final AppDatabase db;
  final ResourceStorage storage;
  final Directory dir;
  final _FakeApi fakeApi;

  DownloadsState get state => container.read(downloadsControllerProvider).value!;
  DownloadsController get controller =>
      container.read(downloadsControllerProvider.notifier);
}

Future<_Harness> _createHarness({
  required List<int> packBytes,
  String? overrideSha256,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final Directory dir = Directory.systemTemp.createTempSync('nce_ctrl_test_');
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final ResourceStorage storage = ResourceStorage(rootDir: dir);
  final String sha = sha256.convert(packBytes).toString();
  final PackManifest manifest = PackManifest(
    dataVersion: 3,
    books: <ManifestBook>[
      ManifestBook(
        bookId: 1,
        title: '新概念英语第1册',
        subtitle: '英语初阶',
        packUrl: 'packs/NCE1.zip',
        voices: const <String>['us', 'uk'],
        sizeBytes: packBytes.length,
        sha256: overrideSha256 ?? sha,
        lessons: 1,
        sentences: 2,
        dataVersion: 3,
      ),
    ],
  );
  final _FakeApi api = _FakeApi(manifest: manifest, packBytes: packBytes);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      resourceStorageProvider.overrideWith((Ref ref) async => storage),
      resourceApiProvider.overrideWithValue(api),
    ],
  );
  addTearDown(() async {
    container.dispose();
    await db.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  await container.read(downloadsControllerProvider.future);
  return _Harness(container, db, storage, dir, api);
}

void main() {
  test('下载 → sha256 → 解压 → 导入 SQLite → 删除 全流程（假 API + 真实安装器）', () async {
    final List<int> zipBytes = _buildZip();
    final _Harness h = await _createHarness(packBytes: zipBytes);
    expect(h.state.installed, isEmpty);

    // 1. 保存地址并拉取清单
    await h.controller.saveAndFetch('http://127.0.0.1:8000/manifest.json');
    expect(h.state.manifest, isNotNull);
    expect(h.state.manifestError, isNull);
    expect(h.state.manifest!.books.single.packUrl, 'packs/NCE1.zip');
    expect(h.state.manifestUrl, 'http://127.0.0.1:8000/manifest.json');

    // 2. 下载并安装
    await h.controller.downloadAndInstall(1);
    expect(h.fakeApi.downloadCalls, 1);
    expect(h.state.tasks, isEmpty);
    expect(h.state.message, contains('安装完成'));
    expect(h.state.installed, hasLength(1));
    expect(h.state.installed.single.bookId, 1);
    expect(h.state.installed.single.source, 'remote');
    expect(h.state.installed.single.dataVersion, 3);
    // 下载临时 zip 已清理
    expect(
      File(p.join(h.storage.tmpDir.path, 'downloads', 'NCE1.zip')).existsSync(),
      isFalse,
    );

    // 3. 数据库可读（DriftBooksRepository）
    final DriftBooksRepository repo = DriftBooksRepository(h.db);
    final books = await repo.getBooks();
    expect(books, hasLength(1));
    expect(books.single.name, '新概念英语第1册');
    expect(books.single.voices, <String>['us', 'uk']);
    final lessons = await repo.getLessons(1);
    expect(lessons, hasLength(1));
    expect(lessons.single.title, 'Excuse Me!');
    expect(lessons.single.durationMs, 37000);
    expect(
      File(h.storage.resolvePackFile('NCE1', 'audio/us/l001.mp3')).existsSync(),
      isTrue,
    );

    // 4. 删除
    await h.controller.deleteBook(1);
    expect(h.state.installed, isEmpty);
    expect(await repo.getBooks(), isEmpty);
    expect(h.storage.packDir('NCE1').existsSync(), isFalse);
  });

  test('sha256 不匹配：拒绝安装、删除损坏文件、状态记录错误', () async {
    final List<int> zipBytes = _buildZip();
    final _Harness h = await _createHarness(
      packBytes: zipBytes,
      overrideSha256: List<String>.filled(64, '0').join(),
    );
    await h.controller.saveAndFetch('http://127.0.0.1:8000/manifest.json');
    await h.controller.downloadAndInstall(1);

    final DownloadTask task = h.state.tasks[1]!;
    expect(task.active, isFalse);
    expect(task.error, contains('sha256 校验失败'));
    expect(h.state.installed, isEmpty);
    expect(await h.db.select(h.db.books).get(), isEmpty);
    expect(
      File(p.join(h.storage.tmpDir.path, 'downloads', 'NCE1.zip')).existsSync(),
      isFalse,
    );
  });

  test('非法资源地址：提示格式错误且不发起拉取', () async {
    final _Harness h = await _createHarness(packBytes: _buildZip());
    await h.controller.saveAndFetch('这不是一个地址');
    expect(h.state.message, contains('资源地址格式不正确'));
    expect(h.state.manifest, isNull);
    expect(h.state.manifestError, isNull);
    expect(h.state.manifestUrl, kDefaultManifestUrl);
  });

  test('重置默认地址写回默认值', () async {
    final _Harness h = await _createHarness(packBytes: _buildZip());
    await h.controller.saveManifestUrl('http://192.168.1.5:8000/manifest.json');
    expect(h.state.manifestUrl, 'http://192.168.1.5:8000/manifest.json');
    await h.controller.resetManifestUrl();
    expect(h.state.manifestUrl, kDefaultManifestUrl);
  });
}
