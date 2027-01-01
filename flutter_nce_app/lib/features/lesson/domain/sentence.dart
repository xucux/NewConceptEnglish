import 'package:freezed_annotation/freezed_annotation.dart';

part 'sentence.freezed.dart';
part 'sentence.g.dart';

/// 一句话（对应 sentences 表）。时间统一用毫秒整型，避免字符串解析误差。
@freezed
abstract class Sentence with _$Sentence {
  const factory Sentence({
    required int seq,
    @Default('sentence') String kind,
    @Default('') String en,
    @Default('') String cn,
    required int startMs,
    required int endMs,
    int? ukStartMs,
    int? ukEndMs,
    double? alignConf,
  }) = _Sentence;

  factory Sentence.fromJson(Map<String, Object?> json) =>
      _$SentenceFromJson(json);
}
