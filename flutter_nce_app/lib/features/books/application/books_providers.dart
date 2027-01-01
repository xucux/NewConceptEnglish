import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_provider.dart';
import '../data/books_repository.dart';
import '../data/drift_books_repository.dart';
import '../domain/book.dart';
import '../domain/lesson.dart';

/// 数据仓库入口：默认从本地 SQLite 读取（资源包导入的数据）。
/// 测试可通过 `overrideWithValue` 注入假实现。
final booksRepositoryProvider = Provider<BooksRepository>(
  (Ref ref) => DriftBooksRepository(ref.watch(appDatabaseProvider)),
);

final booksProvider = FutureProvider<List<Book>>(
  (Ref ref) => ref.watch(booksRepositoryProvider).getBooks(),
);

final bookProvider = FutureProvider.family<Book?, int>(
  (Ref ref, int bookId) => ref.watch(booksRepositoryProvider).getBook(bookId),
);

final lessonsProvider = FutureProvider.family<List<Lesson>, int>(
  (Ref ref, int bookId) =>
      ref.watch(booksRepositoryProvider).getLessons(bookId),
);
