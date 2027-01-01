import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;

import '../../../core/db/database.dart' as db;
import '../domain/book.dart';
import '../domain/lesson.dart';
import 'books_repository.dart';

/// 从本地 SQLite（资源包导入的数据）读取课程；M1 起替换 [MockBooksRepository]。
class DriftBooksRepository implements BooksRepository {
  DriftBooksRepository(this._db);

  final db.AppDatabase _db;

  @override
  Future<List<Book>> getBooks() async {
    final List<db.Book> rows = await (_db.select(_db.books)..orderBy([(t) => OrderingTerm.asc(t.bookId)])).get();
    return rows.map(_mapBook).toList();
  }

  @override
  Future<Book?> getBook(int bookId) async {
    final db.Book? row = await (_db.select(
      _db.books,
    )..where((t) => t.bookId.equals(bookId))).getSingleOrNull();
    return row == null ? null : _mapBook(row);
  }

  @override
  Future<List<Lesson>> getLessons(int bookId) async {
    final List<db.Lesson> rows = await (_db.select(
      _db.lessons,
    )..where((t) => t.bookId.equals(bookId))..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return rows
        .map(
          (db.Lesson row) => Lesson(
            id: row.id,
            bookId: row.bookId,
            title: row.title,
            indexText: row.indexText,
            displayNo: row.displayNo,
            sentenceCount: row.sentenceCount,
            wordCount: row.wordCount,
            usAudio: row.usAudio,
            ukAudio: row.ukAudio,
            durationMs: row.durationMs,
            ukDurationMs: row.ukDurationMs,
          ),
        )
        .toList();
  }

  Book _mapBook(db.Book row) => Book(
    bookId: row.bookId,
    name: row.name,
    subtitle: row.subtitle,
    totalLessons: row.totalLessons,
    coverUrl: row.coverUrl,
    coverPath: row.coverPath,
    voices: _parseVoices(row.voicesJson),
  );

  List<String> _parseVoices(String raw) {
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        final List<String> out = decoded.map((dynamic e) => '$e').toList();
        if (out.isNotEmpty) return out;
      }
    } catch (_) {
      // 忽略脏数据，回退默认
    }
    return const <String>['us', 'uk'];
  }
}
