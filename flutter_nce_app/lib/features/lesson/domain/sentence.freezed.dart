// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sentence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Sentence {

 int get seq; String get kind; String get en; String get cn; int get startMs; int get endMs; int? get ukStartMs; int? get ukEndMs; double? get alignConf;
/// Create a copy of Sentence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SentenceCopyWith<Sentence> get copyWith => _$SentenceCopyWithImpl<Sentence>(this as Sentence, _$identity);

  /// Serializes this Sentence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sentence&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.en, en) || other.en == en)&&(identical(other.cn, cn) || other.cn == cn)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.ukStartMs, ukStartMs) || other.ukStartMs == ukStartMs)&&(identical(other.ukEndMs, ukEndMs) || other.ukEndMs == ukEndMs)&&(identical(other.alignConf, alignConf) || other.alignConf == alignConf));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,kind,en,cn,startMs,endMs,ukStartMs,ukEndMs,alignConf);

@override
String toString() {
  return 'Sentence(seq: $seq, kind: $kind, en: $en, cn: $cn, startMs: $startMs, endMs: $endMs, ukStartMs: $ukStartMs, ukEndMs: $ukEndMs, alignConf: $alignConf)';
}


}

/// @nodoc
abstract mixin class $SentenceCopyWith<$Res>  {
  factory $SentenceCopyWith(Sentence value, $Res Function(Sentence) _then) = _$SentenceCopyWithImpl;
@useResult
$Res call({
 int seq, String kind, String en, String cn, int startMs, int endMs, int? ukStartMs, int? ukEndMs, double? alignConf
});




}
/// @nodoc
class _$SentenceCopyWithImpl<$Res>
    implements $SentenceCopyWith<$Res> {
  _$SentenceCopyWithImpl(this._self, this._then);

  final Sentence _self;
  final $Res Function(Sentence) _then;

/// Create a copy of Sentence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seq = null,Object? kind = null,Object? en = null,Object? cn = null,Object? startMs = null,Object? endMs = null,Object? ukStartMs = freezed,Object? ukEndMs = freezed,Object? alignConf = freezed,}) {
  return _then(Sentence(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,cn: null == cn ? _self.cn : cn // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,ukStartMs: freezed == ukStartMs ? _self.ukStartMs : ukStartMs // ignore: cast_nullable_to_non_nullable
as int?,ukEndMs: freezed == ukEndMs ? _self.ukEndMs : ukEndMs // ignore: cast_nullable_to_non_nullable
as int?,alignConf: freezed == alignConf ? _self.alignConf : alignConf // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [Sentence].
extension SentencePatterns on Sentence {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sentence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sentence() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sentence value)  $default,){
final _that = this;
switch (_that) {
case _Sentence():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sentence value)?  $default,){
final _that = this;
switch (_that) {
case _Sentence() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sentence() when $default != null:
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf)  $default,) {final _that = this;
switch (_that) {
case _Sentence():
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf)?  $default,) {final _that = this;
switch (_that) {
case _Sentence() when $default != null:
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Sentence implements Sentence {
  const _Sentence({required this.seq, this.kind = 'sentence', this.en = '', this.cn = '', required this.startMs, required this.endMs, this.ukStartMs, this.ukEndMs, this.alignConf});
  factory _Sentence.fromJson(Map<String, dynamic> json) => _$SentenceFromJson(json);

@override final  int seq;
@override@JsonKey() final  String kind;
@override@JsonKey() final  String en;
@override@JsonKey() final  String cn;
@override final  int startMs;
@override final  int endMs;
@override final  int? ukStartMs;
@override final  int? ukEndMs;
@override final  double? alignConf;

/// Create a copy of Sentence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SentenceCopyWith<_Sentence> get copyWith => __$SentenceCopyWithImpl<_Sentence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SentenceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sentence&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.en, en) || other.en == en)&&(identical(other.cn, cn) || other.cn == cn)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.ukStartMs, ukStartMs) || other.ukStartMs == ukStartMs)&&(identical(other.ukEndMs, ukEndMs) || other.ukEndMs == ukEndMs)&&(identical(other.alignConf, alignConf) || other.alignConf == alignConf));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,kind,en,cn,startMs,endMs,ukStartMs,ukEndMs,alignConf);

@override
String toString() {
  return 'Sentence(seq: $seq, kind: $kind, en: $en, cn: $cn, startMs: $startMs, endMs: $endMs, ukStartMs: $ukStartMs, ukEndMs: $ukEndMs, alignConf: $alignConf)';
}


}

/// @nodoc
abstract mixin class _$SentenceCopyWith<$Res> implements $SentenceCopyWith<$Res> {
  factory _$SentenceCopyWith(_Sentence value, $Res Function(_Sentence) _then) = __$SentenceCopyWithImpl;
@override @useResult
$Res call({
 int seq, String kind, String en, String cn, int startMs, int endMs, int? ukStartMs, int? ukEndMs, double? alignConf
});




}
/// @nodoc
class __$SentenceCopyWithImpl<$Res>
    implements _$SentenceCopyWith<$Res> {
  __$SentenceCopyWithImpl(this._self, this._then);

  final _Sentence _self;
  final $Res Function(_Sentence) _then;

/// Create a copy of Sentence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seq = null,Object? kind = null,Object? en = null,Object? cn = null,Object? startMs = null,Object? endMs = null,Object? ukStartMs = freezed,Object? ukEndMs = freezed,Object? alignConf = freezed,}) {
  return _then(_Sentence(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,cn: null == cn ? _self.cn : cn // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,ukStartMs: freezed == ukStartMs ? _self.ukStartMs : ukStartMs // ignore: cast_nullable_to_non_nullable
as int?,ukEndMs: freezed == ukEndMs ? _self.ukEndMs : ukEndMs // ignore: cast_nullable_to_non_nullable
as int?,alignConf: freezed == alignConf ? _self.alignConf : alignConf // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
