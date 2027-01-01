// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pack_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PackManifest _$PackManifestFromJson(Map<String, dynamic> json) =>
    _PackManifest(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 3,
      dataVersion: (json['dataVersion'] as num?)?.toInt() ?? 3,
      minAppVersion: json['minAppVersion'] as String?,
      generatedAt: json['generatedAt'] as String?,
      books:
          (json['books'] as List<dynamic>?)
              ?.map((e) => ManifestBook.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ManifestBook>[],
    );

Map<String, dynamic> _$PackManifestToJson(_PackManifest instance) =>
    <String, dynamic>{
      'schemaVersion': instance.schemaVersion,
      'dataVersion': instance.dataVersion,
      'minAppVersion': instance.minAppVersion,
      'generatedAt': instance.generatedAt,
      'books': instance.books,
    };

_ManifestBook _$ManifestBookFromJson(Map<String, dynamic> json) =>
    _ManifestBook(
      bookId: (json['bookId'] as num).toInt(),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      coverUrl: json['coverUrl'] as String?,
      packUrl: json['packUrl'] as String? ?? '',
      voices:
          (json['voices'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>['us', 'uk'],
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      sha256: json['sha256'] as String? ?? '',
      lessons: (json['lessons'] as num?)?.toInt() ?? 0,
      sentences: (json['sentences'] as num?)?.toInt() ?? 0,
      words: (json['words'] as num?)?.toInt() ?? 0,
      dataVersion: (json['dataVersion'] as num?)?.toInt() ?? 3,
      variants: json['variants'] == null
          ? null
          : ManifestVariants.fromJson(json['variants'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ManifestBookToJson(_ManifestBook instance) =>
    <String, dynamic>{
      'bookId': instance.bookId,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'coverUrl': instance.coverUrl,
      'packUrl': instance.packUrl,
      'voices': instance.voices,
      'sizeBytes': instance.sizeBytes,
      'sha256': instance.sha256,
      'lessons': instance.lessons,
      'sentences': instance.sentences,
      'words': instance.words,
      'dataVersion': instance.dataVersion,
      'variants': instance.variants,
    };

_ManifestVariants _$ManifestVariantsFromJson(Map<String, dynamic> json) =>
    _ManifestVariants(
      usOnly: json['usOnly'] == null
          ? null
          : ManifestVariant.fromJson(json['usOnly'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ManifestVariantsToJson(_ManifestVariants instance) =>
    <String, dynamic>{'usOnly': instance.usOnly};

_ManifestVariant _$ManifestVariantFromJson(Map<String, dynamic> json) =>
    _ManifestVariant(
      packUrl: json['packUrl'] as String,
      voices:
          (json['voices'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>['us'],
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      sha256: json['sha256'] as String? ?? '',
    );

Map<String, dynamic> _$ManifestVariantToJson(_ManifestVariant instance) =>
    <String, dynamic>{
      'packUrl': instance.packUrl,
      'voices': instance.voices,
      'sizeBytes': instance.sizeBytes,
      'sha256': instance.sha256,
    };

_PackData _$PackDataFromJson(Map<String, dynamic> json) => _PackData(
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 3,
  dataVersion: (json['dataVersion'] as num?)?.toInt() ?? 3,
  packKey: json['packKey'] as String? ?? '',
  bookId: (json['bookId'] as num).toInt(),
  name: json['name'] as String? ?? '',
  subtitle: json['subtitle'] as String? ?? '',
  totalLessons: (json['totalLessons'] as num?)?.toInt() ?? 0,
  coverUrl: json['coverUrl'] as String?,
  coverFile: json['coverFile'] as String?,
  voices:
      (json['voices'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>['us', 'uk'],
  lessons:
      (json['lessons'] as List<dynamic>?)
          ?.map((e) => PackLesson.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PackLesson>[],
);

Map<String, dynamic> _$PackDataToJson(_PackData instance) => <String, dynamic>{
  'schemaVersion': instance.schemaVersion,
  'dataVersion': instance.dataVersion,
  'packKey': instance.packKey,
  'bookId': instance.bookId,
  'name': instance.name,
  'subtitle': instance.subtitle,
  'totalLessons': instance.totalLessons,
  'coverUrl': instance.coverUrl,
  'coverFile': instance.coverFile,
  'voices': instance.voices,
  'lessons': instance.lessons,
};

_PackLesson _$PackLessonFromJson(Map<String, dynamic> json) => _PackLesson(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String? ?? '',
  indexText: json['indexText'] as String? ?? '',
  displayNo: json['displayNo'] as String?,
  usAudio: json['usAudio'] as String? ?? '',
  ukAudio: json['ukAudio'] as String?,
  durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
  ukDurationMs: (json['ukDurationMs'] as num?)?.toInt(),
  sentences:
      (json['sentences'] as List<dynamic>?)
          ?.map((e) => PackSentence.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PackSentence>[],
  words:
      (json['words'] as List<dynamic>?)
          ?.map((e) => PackWord.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PackWord>[],
  alignment: json['alignment'] == null
      ? null
      : PackAlignment.fromJson(json['alignment'] as Map<String, dynamic>),
  alignSource: json['alignSource'] as String?,
  alignConfidence: (json['alignConfidence'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PackLessonToJson(_PackLesson instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'indexText': instance.indexText,
      'displayNo': instance.displayNo,
      'usAudio': instance.usAudio,
      'ukAudio': instance.ukAudio,
      'durationMs': instance.durationMs,
      'ukDurationMs': instance.ukDurationMs,
      'sentences': instance.sentences,
      'words': instance.words,
      'alignment': instance.alignment,
      'alignSource': instance.alignSource,
      'alignConfidence': instance.alignConfidence,
    };

_PackSentence _$PackSentenceFromJson(Map<String, dynamic> json) =>
    _PackSentence(
      seq: (json['seq'] as num).toInt(),
      kind: json['kind'] as String? ?? 'sentence',
      en: json['en'] as String? ?? '',
      cn: json['cn'] as String? ?? '',
      startMs: (json['startMs'] as num).toInt(),
      endMs: (json['endMs'] as num).toInt(),
      ukStartMs: (json['ukStartMs'] as num?)?.toInt(),
      ukEndMs: (json['ukEndMs'] as num?)?.toInt(),
      alignConf: (json['alignConf'] as num?)?.toDouble(),
      lrcStartMs: (json['lrcStartMs'] as num?)?.toInt(),
      lrcEndMs: (json['lrcEndMs'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PackSentenceToJson(_PackSentence instance) =>
    <String, dynamic>{
      'seq': instance.seq,
      'kind': instance.kind,
      'en': instance.en,
      'cn': instance.cn,
      'startMs': instance.startMs,
      'endMs': instance.endMs,
      'ukStartMs': instance.ukStartMs,
      'ukEndMs': instance.ukEndMs,
      'alignConf': instance.alignConf,
      'lrcStartMs': instance.lrcStartMs,
      'lrcEndMs': instance.lrcEndMs,
    };

_PackWord _$PackWordFromJson(Map<String, dynamic> json) => _PackWord(
  word: json['word'] as String,
  lemma: json['lemma'] as String?,
  pos: json['pos'] as String?,
  phoneticUk: json['phoneticUk'] as String?,
  phoneticUs: json['phoneticUs'] as String?,
  meaningCn: json['meaningCn'] as String? ?? '',
  cefr: json['cefr'] as String?,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  forms:
      (json['forms'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  exampleEn: json['exampleEn'] as String?,
  exampleCn: json['exampleCn'] as String?,
  exampleRefSeq: (json['exampleRefSeq'] as num?)?.toInt(),
);

Map<String, dynamic> _$PackWordToJson(_PackWord instance) => <String, dynamic>{
  'word': instance.word,
  'lemma': instance.lemma,
  'pos': instance.pos,
  'phoneticUk': instance.phoneticUk,
  'phoneticUs': instance.phoneticUs,
  'meaningCn': instance.meaningCn,
  'cefr': instance.cefr,
  'tags': instance.tags,
  'forms': instance.forms,
  'exampleEn': instance.exampleEn,
  'exampleCn': instance.exampleCn,
  'exampleRefSeq': instance.exampleRefSeq,
};
