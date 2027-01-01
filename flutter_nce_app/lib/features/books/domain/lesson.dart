import 'package:freezed_annotation/freezed_annotation.dart';

part 'lesson.freezed.dart';
part 'lesson.g.dart';

/// 课次（对应 lessons 表；JSON 字段兼容 v2 资源结构并逐步收敛到 v3）。
@freezed
abstract class Lesson with _$Lesson {
  const factory Lesson({
    required int id,
    @JsonKey(name: 'book_id') @Default(0) int bookId,
    @Default('') String title,
    @JsonKey(name: 'indexName') @Default('') String indexText,
    String? displayNo,
    @Default(0) int sentenceCount,
    @Default(0) int wordCount,
    @JsonKey(name: 'audioPath') @Default('') String usAudio,
    @JsonKey(name: 'britishAudioPath') String? ukAudio,
    /// 美音音频时长（ms），LRC 时间轴以美音为准。
    @Default(0) int durationMs,
    /// 英音音频时长（ms）：英音为独立录音，节奏与美音不同（M5 单独对齐）。
    int? ukDurationMs,
  }) = _Lesson;

  factory Lesson.fromJson(Map<String, Object?> json) =>
      _$LessonFromJson(json);
}
