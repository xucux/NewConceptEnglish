import 'dart:convert';
import 'dart:io';

import 'package:english_learn/core/storage/pack_models.dart';
import 'package:english_learn/features/downloads/data/resource_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late String baseUrl;
  final List<int> payload = List<int>.generate(50000, (int i) => i % 251);
  bool honorRange = true;
  int requestCount = 0;
  String? lastRangeHeader;

  setUp(() async {
    honorRange = true;
    requestCount = 0;
    lastRangeHeader = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((HttpRequest req) async {
      requestCount++;
      final String path = req.uri.path;
      if (path == '/manifest.json') {
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode(<String, dynamic>{
            'schemaVersion': 3,
            'dataVersion': 3,
            'minAppVersion': '0.1.0',
            'books': <Map<String, dynamic>>[
              <String, dynamic>{
                'bookId': 1,
                'title': '新概念英语第1册',
                'subtitle': '英语初阶',
                'packUrl': 'packs/NCE1.zip',
                'voices': <String>['us', 'uk'],
                'sizeBytes': payload.length,
                'sha256': 'abc',
                'lessons': 72,
                'sentences': 1500,
                'words': 0,
                'dataVersion': 3,
                'variants': <String, dynamic>{
                  'usOnly': <String, dynamic>{
                    'packUrl': 'packs/NCE1_us.zip',
                    'voices': <String>['us'],
                    'sizeBytes': 100,
                    'sha256': 'def',
                  },
                },
              },
            ],
          }),
        );
        await req.response.close();
        return;
      }
      if (path == '/packs/NCE1.zip') {
        final String? range = req.headers.value('range');
        lastRangeHeader = range;
        req.response.headers.set('Accept-Ranges', 'bytes');
        if (honorRange && range != null && range.startsWith('bytes=')) {
          final int start = int.parse(range.substring(6).split('-').first);
          final List<int> slice = payload.sublist(start);
          req.response.statusCode = 206;
          req.response.headers.set(
            'Content-Range',
            'bytes $start-${payload.length - 1}/${payload.length}',
          );
          req.response.headers.contentLength = slice.length;
          req.response.add(slice);
        } else {
          req.response.statusCode = 200;
          req.response.headers.contentLength = payload.length;
          req.response.add(payload);
        }
        await req.response.close();
        return;
      }
      req.response.statusCode = 404;
      await req.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  File newTarget() {
    final Directory dir = Directory.systemTemp.createTempSync('nce_api_test_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    return File('${dir.path}${Platform.pathSeparator}NCE1.zip');
  }

  test('fetchManifest 解析清单并解析相对 packUrl', () async {
    final PackManifest manifest = await ResourceApi().fetchManifest(
      '$baseUrl/manifest.json',
    );
    expect(manifest.schemaVersion, 3);
    expect(manifest.books, hasLength(1));
    final ManifestBook book = manifest.books.single;
    expect(book.title, '新概念英语第1册');
    expect(book.lessons, 72);
    expect(book.usOnlyVariant, isNotNull);
    expect(
      ResourceApi.resolve('$baseUrl/manifest.json', book.packUrl).toString(),
      '$baseUrl/packs/NCE1.zip',
    );
    expect(
      ResourceApi.resolve('$baseUrl/manifest.json', book.usOnlyVariant!.packUrl).toString(),
      '$baseUrl/packs/NCE1_us.zip',
    );
  });

  test('downloadResumable：已下载部分字节时带 Range 续传（206 追加）', () async {
    final File target = newTarget();
    target.writeAsBytesSync(payload.sublist(0, 1000));
    final List<double> progress = <double>[];

    final DownloadResult res = await ResourceApi().downloadResumable(
      uri: Uri.parse('$baseUrl/packs/NCE1.zip'),
      target: target,
      expectedSize: payload.length,
      onProgress: (int received, int total) => progress.add(received / total),
    );

    expect(lastRangeHeader, 'bytes=1000-');
    expect(res.resumed, isTrue);
    expect(res.received, payload.length);
    expect(res.total, payload.length);
    expect(target.readAsBytesSync(), payload);
    expect(progress.last, 1.0);
  });

  test('downloadResumable：服务端忽略 Range 返回 200 时从头覆盖写', () async {
    honorRange = false;
    final File target = newTarget();
    target.writeAsBytesSync(List<int>.filled(1000, 0));

    final DownloadResult res = await ResourceApi().downloadResumable(
      uri: Uri.parse('$baseUrl/packs/NCE1.zip'),
      target: target,
      expectedSize: payload.length,
    );

    expect(lastRangeHeader, 'bytes=1000-');
    expect(res.resumed, isFalse);
    expect(res.received, payload.length);
    expect(target.readAsBytesSync(), payload);
  });

  test('downloadResumable：本地已完整（大小=expectedSize）时不发起请求', () async {
    final File target = newTarget();
    target.writeAsBytesSync(payload);
    final int before = requestCount;

    final DownloadResult res = await ResourceApi().downloadResumable(
      uri: Uri.parse('$baseUrl/packs/NCE1.zip'),
      target: target,
      expectedSize: payload.length,
    );

    expect(res.resumed, isTrue);
    expect(res.received, payload.length);
    expect(requestCount, before);
  });
}
