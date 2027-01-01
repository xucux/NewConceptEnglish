import 'package:freezed_annotation/freezed_annotation.dart';

part 'word.freezed.dart';
part 'word.g.dart';

/// 单词（对应 words 表，由 AI 词表清洗流水线产出）。
@freezed
abstract class Word with _$Word {
  const factory Word({
    required int id,
    required String lemma,
    required String display,
    String? phoneticUk,
    String? phoneticUs,
    String? pos,
    required String meaningCn,
    String? cefr,
    @Default(<String>[]) List<String> tags,
  }) = _Word;

  factory Word.fromJson(Map<String, Object?> json) => _$WordFromJson(json);
}
