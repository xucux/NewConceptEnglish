import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/resource_url_config.dart';
import '../../downloads/data/resource_api.dart';
import '../domain/asr_model_info.dart';

class ModelsApi {
  ModelsApi({
    Dio? dio,
    ResourceApi? resourceApi,
    ResourceUrlConfig mirror = const ResourceUrlConfig(),
  }) : _resourceApi =
           resourceApi ?? ResourceApi(dio: dio, mirror: mirror),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 8),
               receiveTimeout: const Duration(seconds: 60),
             ),
           );

  final Dio _dio;
  final ResourceApi _resourceApi;

  /// 由资源 manifest 地址推导模型清单地址：`.../manifest.json` → `.../models/manifest.json`。
  static String modelsManifestUrl(String resourceManifestUrl) {
    final Uri base = Uri.parse(resourceManifestUrl);
    final String path;
    if (base.path.endsWith('manifest.json')) {
      path = base.path.replaceFirst(
        RegExp(r'manifest\.json$'),
        'models/manifest.json',
      );
    } else if (base.path.endsWith('/')) {
      path = '${base.path}models/manifest.json';
    } else {
      path = '${base.path}/models/manifest.json';
    }
    return base.replace(path: path).toString();
  }

  Future<ModelsManifest> fetchModelsManifest(String resourceManifestUrl) async {
    final String url = modelsManifestUrl(resourceManifestUrl);
    final Response<String> res = await _dio.get<String>(
      url,
      options: Options(
        responseType: ResponseType.plain,
        validateStatus: (int? s) => s != null && s >= 200 && s < 300,
      ),
    );
    final dynamic decoded = jsonDecode(res.data ?? '');
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('models/manifest.json 格式不正确');
    }
    return ModelsManifest.fromJson(decoded);
  }

  /// 模型 zip 的绝对地址。
  static Uri modelFileUri(String resourceManifestUrl, AsrModelInfo info) {
    return ResourceApi.resolve(resourceManifestUrl, info.url);
  }

  Future<DownloadResult> downloadModel({
    required String resourceManifestUrl,
    required AsrModelInfo info,
    required File target,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) {
    return _resourceApi.downloadResumable(
      uri: modelFileUri(resourceManifestUrl, info),
      target: target,
      expectedSize: info.sizeBytes > 0 ? info.sizeBytes : null,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }
}
