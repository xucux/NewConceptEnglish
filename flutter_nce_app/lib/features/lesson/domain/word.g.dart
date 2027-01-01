// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Word _$WordFromJson(Map<String, dynamic> json) => _Word(
  id: (json['id'] as num).toInt(),
  lemma: json['lemma'] as String,
  display: json['display'] as String,
  phoneticUk: json['phoneticUk'] as String?,
  phoneticUs: json['phoneticUs'] as String?,
  pos: json['pos'] as String?,
  meaningCn: json['meaningCn'] as String,
  cefr: json['cefr'] as String?,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$WordToJson(_Word instance) => <String, dynamic>{
  'id': instance.id,
  'lemma': instance.lemma,
  'display': instance.display,
  'phoneticUk': instance.phoneticUk,
  'phoneticUs': instance.phoneticUs,
  'pos': instance.pos,
  'meaningCn': instance.meaningCn,
  'cefr': instance.cefr,
  'tags': instance.tags,
};
