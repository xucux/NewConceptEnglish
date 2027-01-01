import 'package:freezed_annotation/freezed_annotation.dart';

part 'book.freezed.dart';
part 'book.g.dart';

/// 一册书（对应 books 表 / 资源包 manifest 的 books[]）。
@freezed
abstract class Book with _$Book {
  const factory Book({
    @JsonKey(name: 'book_id') required int bookId,
    @JsonKey(name: 'book_name') required String name,
    @JsonKey(name: 'book_subtitle') @Default('') String subtitle,
    @JsonKey(name: 'book_total_lessons') @Default(0) int totalLessons,
    @JsonKey(name: 'book_cover') String? coverUrl,
    @JsonKey(name: 'book_cover_path') String? coverPath,
    @Default(<String>['us', 'uk']) List<String> voices,
  }) = _Book;

  factory Book.fromJson(Map<String, Object?> json) => _$BookFromJson(json);
}
