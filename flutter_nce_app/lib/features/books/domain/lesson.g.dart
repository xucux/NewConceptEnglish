// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Lesson _$LessonFromJson(Map<String, dynamic> json) => _Lesson(
  id: (json['id'] as num).toInt(),
  bookId: (json['book_id'] as num?)?.toInt() ?? 0,
  title: json['title'] as String? ?? '',
  indexText: json['indexName'] as String? ?? '',
  displayNo: json['displayNo'] as String?,
  sentenceCount: (json['sentenceCount'] as num?)?.toInt() ?? 0,
  wordCount: (json['wordCount'] as num?)?.toInt() ?? 0,
  usAudio: json['audioPath'] as String? ?? '',
  ukAudio: json['britishAudioPath'] as String?,
  durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
  ukDurationMs: (json['ukDurationMs'] as num?)?.toInt(),
);

Map<String, dynamic> _$LessonToJson(_Lesson instance) => <String, dynamic>{
  'id': instance.id,
  'book_id': instance.bookId,
  'title': instance.title,
  'indexName': instance.indexText,
  'displayNo': instance.displayNo,
  'sentenceCount': instance.sentenceCount,
  'wordCount': instance.wordCount,
  'audioPath': instance.usAudio,
  'britishAudioPath': instance.ukAudio,
  'durationMs': instance.durationMs,
  'ukDurationMs': instance.ukDurationMs,
};
