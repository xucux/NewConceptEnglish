import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// 全局唯一的 SQLite 实例（App 内懒加载；测试可 override 成内存库）。
final appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  final AppDatabase db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
});
