// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Book _$BookFromJson(Map<String, dynamic> json) => _Book(
  bookId: (json['book_id'] as num).toInt(),
  name: json['book_name'] as String,
  subtitle: json['book_subtitle'] as String? ?? '',
  totalLessons: (json['book_total_lessons'] as num?)?.toInt() ?? 0,
  coverUrl: json['book_cover'] as String?,
  coverPath: json['book_cover_path'] as String?,
  voices:
      (json['voices'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>['us', 'uk'],
);

Map<String, dynamic> _$BookToJson(_Book instance) => <String, dynamic>{
  'book_id': instance.bookId,
  'book_name': instance.name,
  'book_subtitle': instance.subtitle,
  'book_total_lessons': instance.totalLessons,
  'book_cover': instance.coverUrl,
  'book_cover_path': instance.coverPath,
  'voices': instance.voices,
};
