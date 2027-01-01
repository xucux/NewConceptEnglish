import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/resource_url_config.dart';
import '../../../core/storage/pack_exceptions.dart';
import '../../../core/storage/pack_models.dart';

class DownloadResult {
  const DownloadResult({
    required this.received,
    required this.total,
    required this.resumed,
  });

  final int received;
  final int total;
  final bool resumed;
}

/// 资源服务的网络访问：拉 manifest、断点续传下载资源包。
class ResourceApi {
  ResourceApi({Dio? dio, this.mirror = const ResourceUrlConfig()})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              sendTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 60),
              headers: const <String, dynamic>{'Accept': '*/*'},
            ),
          );

  final Dio _dio;

  /// GitHub 镜像加速配置（仅对 GitHub 域名地址重写）。
  final ResourceUrlConfig mirror;

  /// 把 manifest 里的相对地址（如 `packs/NCE1.zip`）解析成绝对地址。
  static Uri resolve(String manifestUrl, String relativeOrAbsolute) =>
      Uri.parse(manifestUrl).resolve(relativeOrAbsolute);

  /// 拉取 manifest 原始 JSON（不校验版本，供版本检查等轻量读取）。
  Future<Map<String, dynamic>> fetchManifestRaw(String manifestUrl) async {
    final Response<String> res = await _dio.get<String>(
      mirror.rewrite(manifestUrl),
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (int? s) => s != null && s >= 200 && s < 300,
      ),
    );
    final dynamic decoded = jsonDecode(res.data ?? '');
    if (decoded is! Map<String, dynamic>) {
      throw const PackException(PackErrorCode.invalidPack, 'manifest.json 格式不正确');
    }
    return decoded;
  }
  Future<PackManifest> fetchManifest(String manifestUrl) async {
    final Response<String> res = await _dio.get<String>(
      mirror.rewrite(manifestUrl),
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (int? s) => s != null && s >= 200 && s < 300,
      ),
    );
    final dynamic decoded;
    try {
      decoded = jsonDecode(res.data ?? '');
    } catch (_) {
      throw const PackException(PackErrorCode.invalidPack, 'manifest.json 不是有效的 JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const PackException(PackErrorCode.invalidPack, 'manifest.json 格式不正确');
    }
    final PackManifest manifest = PackManifest.fromJson(decoded);
    if (manifest.schemaVersion != 3) {
      throw PackException(
        PackErrorCode.invalidPack,
        '不支持的 manifest 版本 schemaVersion=${manifest.schemaVersion}',
      );
    }
    if (manifest.books.isEmpty) {
      throw const PackException(PackErrorCode.invalidPack, 'manifest 中没有可下载的册');
    }
    return manifest;
  }

  /// 断点续传下载到 [target]（未完成的部分文件保留在 target，下次自动续传）。
  ///
  /// - 已有 `target`（.part）时带 `Range: bytes=<offset>-`；服务端 206 则追加写；
  ///   若服务端忽略 Range 返回 200 则从头覆盖写；
  /// - 取消（[cancelToken]）会抛出 DioException（cancel），已下载内容保留以便续传。
  Future<DownloadResult> downloadResumable({
    required Uri uri,
    required File target,
    int? expectedSize,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    await target.parent.create(recursive: true);
    int offset = await target.exists() ? await target.length() : 0;
    if (expectedSize != null && expectedSize > 0 && offset > expectedSize) {
      await target.delete();
      offset = 0;
    }
    if (expectedSize != null && expectedSize > 0 && offset == expectedSize) {
      return DownloadResult(received: offset, total: expectedSize, resumed: true);
    }

    final Response<ResponseBody> res = await _dio.get<ResponseBody>(
      mirror.rewrite(uri.toString()),
      options: Options(
        responseType: ResponseType.stream,
        followRedirects: true,
        headers: offset > 0
            ? <String, dynamic>{'Range': 'bytes=$offset-'}
            : null,
        validateStatus: (int? s) => s == 200 || s == 206,
      ),
      cancelToken: cancelToken,
    );

    final bool partial = res.statusCode == 206 && offset > 0;
    final int startOffset = partial ? offset : 0;
    final int contentLength =
        int.tryParse(res.headers.value(Headers.contentLengthHeader) ?? '') ?? 0;
    final int total = (expectedSize != null && expectedSize > 0)
        ? expectedSize
        : contentLength + startOffset;

    final IOSink sink = target.openWrite(
      mode: partial ? FileMode.append : FileMode.write,
    );
    int received = startOffset;
    try {
      final Stream<Uint8List> stream = res.data!.stream;
      await for (final Uint8List chunk in stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    return DownloadResult(received: received, total: total, resumed: partial);
  }
}
