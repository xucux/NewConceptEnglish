// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'word.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Word {

 int get id; String get lemma; String get display; String? get phoneticUk; String? get phoneticUs; String? get pos; String get meaningCn; String? get cefr; List<String> get tags;
/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WordCopyWith<Word> get copyWith => _$WordCopyWithImpl<Word>(this as Word, _$identity);

  /// Serializes this Word to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Word&&(identical(other.id, id) || other.id == id)&&(identical(other.lemma, lemma) || other.lemma == lemma)&&(identical(other.display, display) || other.display == display)&&(identical(other.phoneticUk, phoneticUk) || other.phoneticUk == phoneticUk)&&(identical(other.phoneticUs, phoneticUs) || other.phoneticUs == phoneticUs)&&(identical(other.pos, pos) || other.pos == pos)&&(identical(other.meaningCn, meaningCn) || other.meaningCn == meaningCn)&&(identical(other.cefr, cefr) || other.cefr == cefr)&&const DeepCollectionEquality().equals(other.tags, tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lemma,display,phoneticUk,phoneticUs,pos,meaningCn,cefr,const DeepCollectionEquality().hash(tags));

@override
String toString() {
  return 'Word(id: $id, lemma: $lemma, display: $display, phoneticUk: $phoneticUk, phoneticUs: $phoneticUs, pos: $pos, meaningCn: $meaningCn, cefr: $cefr, tags: $tags)';
}


}

/// @nodoc
abstract mixin class $WordCopyWith<$Res>  {
  factory $WordCopyWith(Word value, $Res Function(Word) _then) = _$WordCopyWithImpl;
@useResult
$Res call({
 int id, String lemma, String display, String? phoneticUk, String? phoneticUs, String? pos, String meaningCn, String? cefr, List<String> tags
});




}
/// @nodoc
class _$WordCopyWithImpl<$Res>
    implements $WordCopyWith<$Res> {
  _$WordCopyWithImpl(this._self, this._then);

  final Word _self;
  final $Res Function(Word) _then;

/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? lemma = null,Object? display = null,Object? phoneticUk = freezed,Object? phoneticUs = freezed,Object? pos = freezed,Object? meaningCn = null,Object? cefr = freezed,Object? tags = null,}) {
  return _then(Word(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,lemma: null == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,phoneticUk: freezed == phoneticUk ? _self.phoneticUk : phoneticUk // ignore: cast_nullable_to_non_nullable
as String?,phoneticUs: freezed == phoneticUs ? _self.phoneticUs : phoneticUs // ignore: cast_nullable_to_non_nullable
as String?,pos: freezed == pos ? _self.pos : pos // ignore: cast_nullable_to_non_nullable
as String?,meaningCn: null == meaningCn ? _self.meaningCn : meaningCn // ignore: cast_nullable_to_non_nullable
as String,cefr: freezed == cefr ? _self.cefr : cefr // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Word].
extension WordPatterns on Word {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Word value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Word() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Word value)  $default,){
final _that = this;
switch (_that) {
case _Word():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Word value)?  $default,){
final _that = this;
switch (_that) {
case _Word() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String lemma,  String display,  String? phoneticUk,  String? phoneticUs,  String? pos,  String meaningCn,  String? cefr,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Word() when $default != null:
return $default(_that.id,_that.lemma,_that.display,_that.phoneticUk,_that.phoneticUs,_that.pos,_that.meaningCn,_that.cefr,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String lemma,  String display,  String? phoneticUk,  String? phoneticUs,  String? pos,  String meaningCn,  String? cefr,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _Word():
return $default(_that.id,_that.lemma,_that.display,_that.phoneticUk,_that.phoneticUs,_that.pos,_that.meaningCn,_that.cefr,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String lemma,  String display,  String? phoneticUk,  String? phoneticUs,  String? pos,  String meaningCn,  String? cefr,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _Word() when $default != null:
return $default(_that.id,_that.lemma,_that.display,_that.phoneticUk,_that.phoneticUs,_that.pos,_that.meaningCn,_that.cefr,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Word implements Word {
  const _Word({required this.id, required this.lemma, required this.display, this.phoneticUk, this.phoneticUs, this.pos, required this.meaningCn, this.cefr,  List<String> tags = const <String>[]}): _tags = tags;
  factory _Word.fromJson(Map<String, dynamic> json) => _$WordFromJson(json);

@override final  int id;
@override final  String lemma;
@override final  String display;
@override final  String? phoneticUk;
@override final  String? phoneticUs;
@override final  String? pos;
@override final  String meaningCn;
@override final  String? cefr;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WordCopyWith<_Word> get copyWith => __$WordCopyWithImpl<_Word>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Word&&(identical(other.id, id) || other.id == id)&&(identical(other.lemma, lemma) || other.lemma == lemma)&&(identical(other.display, display) || other.display == display)&&(identical(other.phoneticUk, phoneticUk) || other.phoneticUk == phoneticUk)&&(identical(other.phoneticUs, phoneticUs) || other.phoneticUs == phoneticUs)&&(identical(other.pos, pos) || other.pos == pos)&&(identical(other.meaningCn, meaningCn) || other.meaningCn == meaningCn)&&(identical(other.cefr, cefr) || other.cefr == cefr)&&const DeepCollectionEquality().equals(other._tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,lemma,display,phoneticUk,phoneticUs,pos,meaningCn,cefr,const DeepCollectionEquality().hash(_tags));

@override
String toString() {
  return 'Word(id: $id, lemma: $lemma, display: $display, phoneticUk: $phoneticUk, phoneticUs: $phoneticUs, pos: $pos, meaningCn: $meaningCn, cefr: $cefr, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$WordCopyWith<$Res> implements $WordCopyWith<$Res> {
  factory _$WordCopyWith(_Word value, $Res Function(_Word) _then) = __$WordCopyWithImpl;
@override @useResult
$Res call({
 int id, String lemma, String display, String? phoneticUk, String? phoneticUs, String? pos, String meaningCn, String? cefr, List<String> tags
});




}
/// @nodoc
class __$WordCopyWithImpl<$Res>
    implements _$WordCopyWith<$Res> {
  __$WordCopyWithImpl(this._self, this._then);

  final _Word _self;
  final $Res Function(_Word) _then;

/// Create a copy of Word
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? lemma = null,Object? display = null,Object? phoneticUk = freezed,Object? phoneticUs = freezed,Object? pos = freezed,Object? meaningCn = null,Object? cefr = freezed,Object? tags = null,}) {
  return _then(_Word(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,lemma: null == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,phoneticUk: freezed == phoneticUk ? _self.phoneticUk : phoneticUk // ignore: cast_nullable_to_non_nullable
as String?,phoneticUs: freezed == phoneticUs ? _self.phoneticUs : phoneticUs // ignore: cast_nullable_to_non_nullable
as String?,pos: freezed == pos ? _self.pos : pos // ignore: cast_nullable_to_non_nullable
as String?,meaningCn: null == meaningCn ? _self.meaningCn : meaningCn // ignore: cast_nullable_to_non_nullable
as String,cefr: freezed == cefr ? _self.cefr : cefr // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
