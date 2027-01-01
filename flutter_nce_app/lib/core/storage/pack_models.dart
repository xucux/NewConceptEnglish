import 'package:freezed_annotation/freezed_annotation.dart';

part 'pack_models.freezed.dart';
part 'pack_models.g.dart';

// ---------------------------------------------------------------------------
// manifest.json（资源清单）
// ---------------------------------------------------------------------------

@freezed
abstract class PackManifest with _$PackManifest {
  const factory PackManifest({
    @Default(3) int schemaVersion,
    @Default(3) int dataVersion,
    String? minAppVersion,
    String? generatedAt,
    @Default(<ManifestBook>[]) List<ManifestBook> books,
  }) = _PackManifest;

  factory PackManifest.fromJson(Map<String, Object?> json) =>
      _$PackManifestFromJson(json);
}

@freezed
abstract class ManifestBook with _$ManifestBook {
  const factory ManifestBook({
    required int bookId,
    @Default('') String title,
    @Default('') String subtitle,
    String? coverUrl,
    @Default('') String packUrl,
    @Default(<String>['us', 'uk']) List<String> voices,
    @Default(0) int sizeBytes,
    @Default('') String sha256,
    @Default(0) int lessons,
    @Default(0) int sentences,
    @Default(0) int words,
    @Default(3) int dataVersion,
    ManifestVariants? variants,
  }) = _ManifestBook;

  factory ManifestBook.fromJson(Map<String, Object?> json) =>
      _$ManifestBookFromJson(json);
}

@freezed
abstract class ManifestVariants with _$ManifestVariants {
  const factory ManifestVariants({ManifestVariant? usOnly}) =
      _ManifestVariants;

  factory ManifestVariants.fromJson(Map<String, Object?> json) =>
      _$ManifestVariantsFromJson(json);
}

@freezed
abstract class ManifestVariant with _$ManifestVariant {
  const factory ManifestVariant({
    required String packUrl,
    @Default(<String>['us']) List<String> voices,
    @Default(0) int sizeBytes,
    @Default('') String sha256,
  }) = _ManifestVariant;

  factory ManifestVariant.fromJson(Map<String, Object?> json) =>
      _$ManifestVariantFromJson(json);
}

extension ManifestBookX on ManifestBook {
  /// 完整包（美 + 英音）。
  ManifestVariant get fullVariant => ManifestVariant(
    packUrl: packUrl,
    voices: voices,
    sizeBytes: sizeBytes,
    sha256: sha256,
  );

  /// 仅美音精简包（可能不存在）。
  ManifestVariant? get usOnlyVariant => variants?.usOnly;
}

// ---------------------------------------------------------------------------
// pack.json（单册资源包内容）
// ---------------------------------------------------------------------------

@freezed
abstract class PackData with _$PackData {
  const factory PackData({
    @Default(3) int schemaVersion,
    @Default(3) int dataVersion,
    @Default('') String packKey,
    required int bookId,
    @Default('') String name,
    @Default('') String subtitle,
    @Default(0) int totalLessons,
    String? coverUrl,

    /// 随包封面的相对路径（如 `cover.jpg`，dataVersion ≥ 6）；存在时 App 优先读取包内本地封面。
    String? coverFile,
    @Default(<String>['us', 'uk']) List<String> voices,
    @Default(<PackLesson>[]) List<PackLesson> lessons,
  }) = _PackData;

  factory PackData.fromJson(Map<String, Object?> json) =>
      _$PackDataFromJson(json);
}

@freezed
abstract class PackLesson with _$PackLesson {
  const factory PackLesson({
    required int id,
    @Default('') String title,
    @Default('') String indexText,
    String? displayNo,
    @Default('') String usAudio,
    String? ukAudio,
    @Default(0) int durationMs,
    int? ukDurationMs,
    @Default(<PackSentence>[]) List<PackSentence> sentences,
    @Default(<PackWord>[]) List<PackWord> words,
    PackAlignment? alignment,
    String? alignSource,
    double? alignConfidence,
  }) = _PackLesson;

  factory PackLesson.fromJson(Map<String, Object?> json) =>
      _$PackLessonFromJson(json);
}

@freezed
abstract class PackSentence with _$PackSentence {
  const factory PackSentence({
    required int seq,
    @Default('sentence') String kind,
    @Default('') String en,
    @Default('') String cn,
    required int startMs,
    required int endMs,
    int? ukStartMs,
    int? ukEndMs,
    double? alignConf,
    int? lrcStartMs,
    int? lrcEndMs,
  }) = _PackSentence;

  factory PackSentence.fromJson(Map<String, Object?> json) =>
      _$PackSentenceFromJson(json);
}

/// 词表条目（M3 由 AI 清洗流水线产出；M1 包内为空数组）。
@freezed
abstract class PackWord with _$PackWord {
  const factory PackWord({
    required String word,
    String? lemma,
    String? pos,
    String? phoneticUk,
    String? phoneticUs,
    @Default('') String meaningCn,
    String? cefr,
    @Default(<String>[]) List<String> tags,
    @Default(<String>[]) List<String> forms,
    String? exampleEn,
    String? exampleCn,
    int? exampleRefSeq,
  }) = _PackWord;

  factory PackWord.fromJson(Map<String, Object?> json) =>
      _$PackWordFromJson(json);
}


// ---------------------------------------------------------------------------
// M5：强制对齐产物（pack.json 可选字段；旧包 dataVersion 4 无此字段）
// ---------------------------------------------------------------------------

class PackAlignSentence {
  const PackAlignSentence({
    required this.seq,
    required this.startMs,
    required this.endMs,
    this.conf,
  });

  final int seq;
  final int startMs;
  final int endMs;
  final double? conf;

  factory PackAlignSentence.fromJson(Map<String, dynamic> json) =>
      PackAlignSentence(
        seq: (json['seq'] as num).toInt(),
        startMs: (json['startMs'] as num).toInt(),
        endMs: (json['endMs'] as num).toInt(),
        conf: (json['conf'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'seq': seq,
    'startMs': startMs,
    'endMs': endMs,
    if (conf != null) 'conf': conf,
  };
}

class PackAlignWord {
  const PackAlignWord({
    required this.sentenceSeq,
    required this.seq,
    required this.word,
    required this.startMs,
    required this.endMs,
  });

  final int sentenceSeq;
  final int seq;
  final String word;
  final int startMs;
  final int endMs;

  factory PackAlignWord.fromJson(Map<String, dynamic> json) => PackAlignWord(
    sentenceSeq: (json['sentenceSeq'] as num).toInt(),
    seq: (json['seq'] as num).toInt(),
    word: json['word'] as String? ?? '',
    startMs: (json['startMs'] as num).toInt(),
    endMs: (json['endMs'] as num).toInt(),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'sentenceSeq': sentenceSeq,
    'seq': seq,
    'word': word,
    'startMs': startMs,
    'endMs': endMs,
  };
}

class PackAlignSilence {
  const PackAlignSilence({required this.startMs, required this.endMs});

  final int startMs;
  final int endMs;

  factory PackAlignSilence.fromJson(Map<String, dynamic> json) =>
      PackAlignSilence(
        startMs: (json['startMs'] as num).toInt(),
        endMs: (json['endMs'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'startMs': startMs,
    'endMs': endMs,
  };
}

/// 单口音（美/英）对齐结果。
class PackVoiceAlignment {
  const PackVoiceAlignment({
    this.source = 'asr-v1',
    this.model,
    this.confidence = 0,
    this.sentences = const <PackAlignSentence>[],
    this.words = const <PackAlignWord>[],
    this.silences = const <PackAlignSilence>[],
  });

  final String source;
  final String? model;
  final double confidence;
  final List<PackAlignSentence> sentences;
  final List<PackAlignWord> words;
  final List<PackAlignSilence> silences;

  factory PackVoiceAlignment.fromJson(Map<String, dynamic> json) =>
      PackVoiceAlignment(
        source: json['source'] as String? ?? 'asr-v1',
        model: json['model'] as String?,
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
        sentences:
            (json['sentences'] as List<dynamic>? ?? const <dynamic>[])
                .map(
                  (dynamic e) => PackAlignSentence.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList(),
        words: (json['words'] as List<dynamic>? ?? const <dynamic>[])
            .map(
              (dynamic e) => PackAlignWord.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        silences: (json['silences'] as List<dynamic>? ?? const <dynamic>[])
            .map(
              (dynamic e) => PackAlignSilence.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'source': source,
    if (model != null) 'model': model,
    'confidence': confidence,
    'sentences': sentences.map((PackAlignSentence e) => e.toJson()).toList(),
    'words': words.map((PackAlignWord e) => e.toJson()).toList(),
    'silences': silences.map((PackAlignSilence e) => e.toJson()).toList(),
  };
}

class PackAlignment {
  const PackAlignment({this.us, this.uk});

  final PackVoiceAlignment? us;
  final PackVoiceAlignment? uk;

  factory PackAlignment.fromJson(Map<String, dynamic> json) => PackAlignment(
    us: json['us'] == null
        ? null
        : PackVoiceAlignment.fromJson(
            Map<String, dynamic>.from(json['us'] as Map),
          ),
    uk: json['uk'] == null
        ? null
        : PackVoiceAlignment.fromJson(
            Map<String, dynamic>.from(json['uk'] as Map),
          ),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (us != null) 'us': us!.toJson(),
    if (uk != null) 'uk': uk!.toJson(),
  };
}
