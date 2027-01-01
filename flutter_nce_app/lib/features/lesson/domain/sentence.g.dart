// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sentence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Sentence _$SentenceFromJson(Map<String, dynamic> json) => _Sentence(
  seq: (json['seq'] as num).toInt(),
  kind: json['kind'] as String? ?? 'sentence',
  en: json['en'] as String? ?? '',
  cn: json['cn'] as String? ?? '',
  startMs: (json['startMs'] as num).toInt(),
  endMs: (json['endMs'] as num).toInt(),
  ukStartMs: (json['ukStartMs'] as num?)?.toInt(),
  ukEndMs: (json['ukEndMs'] as num?)?.toInt(),
  alignConf: (json['alignConf'] as num?)?.toDouble(),
);

Map<String, dynamic> _$SentenceToJson(_Sentence instance) => <String, dynamic>{
  'seq': instance.seq,
  'kind': instance.kind,
  'en': instance.en,
  'cn': instance.cn,
  'startMs': instance.startMs,
  'endMs': instance.endMs,
  'ukStartMs': instance.ukStartMs,
  'ukEndMs': instance.ukEndMs,
  'alignConf': instance.alignConf,
};
