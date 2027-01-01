import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'resource_storage.dart';

/// SharedPreferences 实例：`main()` 里预加载后 override；
/// 测试可用 `SharedPreferences.setMockInitialValues` + 实例，或覆盖上层 Store。
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (Ref ref) => throw UnimplementedError(
    'sharedPreferencesProvider 需要在 main() 中 override 为已加载的实例',
  ),
);

/// 资源包本地文件管理（已安装册目录、音频路径解析等）。
final resourceStorageProvider = FutureProvider<ResourceStorage>(
  (Ref ref) => ResourceStorage.forApp(),
);
