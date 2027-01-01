// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Lesson {

 int get id;@JsonKey(name: 'book_id') int get bookId; String get title;@JsonKey(name: 'indexName') String get indexText; String? get displayNo; int get sentenceCount; int get wordCount;@JsonKey(name: 'audioPath') String get usAudio;@JsonKey(name: 'britishAudioPath') String? get ukAudio;/// 美音音频时长（ms），LRC 时间轴以美音为准。
 int get durationMs;/// 英音音频时长（ms）：英音为独立录音，节奏与美音不同（M5 单独对齐）。
 int? get ukDurationMs;
/// Create a copy of Lesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LessonCopyWith<Lesson> get copyWith => _$LessonCopyWithImpl<Lesson>(this as Lesson, _$identity);

  /// Serializes this Lesson to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Lesson&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.indexText, indexText) || other.indexText == indexText)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.sentenceCount, sentenceCount) || other.sentenceCount == sentenceCount)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.usAudio, usAudio) || other.usAudio == usAudio)&&(identical(other.ukAudio, ukAudio) || other.ukAudio == ukAudio)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.ukDurationMs, ukDurationMs) || other.ukDurationMs == ukDurationMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,bookId,title,indexText,displayNo,sentenceCount,wordCount,usAudio,ukAudio,durationMs,ukDurationMs);

@override
String toString() {
  return 'Lesson(id: $id, bookId: $bookId, title: $title, indexText: $indexText, displayNo: $displayNo, sentenceCount: $sentenceCount, wordCount: $wordCount, usAudio: $usAudio, ukAudio: $ukAudio, durationMs: $durationMs, ukDurationMs: $ukDurationMs)';
}


}

/// @nodoc
abstract mixin class $LessonCopyWith<$Res>  {
  factory $LessonCopyWith(Lesson value, $Res Function(Lesson) _then) = _$LessonCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'book_id') int bookId, String title,@JsonKey(name: 'indexName') String indexText, String? displayNo, int sentenceCount, int wordCount,@JsonKey(name: 'audioPath') String usAudio,@JsonKey(name: 'britishAudioPath') String? ukAudio, int durationMs, int? ukDurationMs
});




}
/// @nodoc
class _$LessonCopyWithImpl<$Res>
    implements $LessonCopyWith<$Res> {
  _$LessonCopyWithImpl(this._self, this._then);

  final Lesson _self;
  final $Res Function(Lesson) _then;

/// Create a copy of Lesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? title = null,Object? indexText = null,Object? displayNo = freezed,Object? sentenceCount = null,Object? wordCount = null,Object? usAudio = null,Object? ukAudio = freezed,Object? durationMs = null,Object? ukDurationMs = freezed,}) {
  return _then(Lesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,indexText: null == indexText ? _self.indexText : indexText // ignore: cast_nullable_to_non_nullable
as String,displayNo: freezed == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String?,sentenceCount: null == sentenceCount ? _self.sentenceCount : sentenceCount // ignore: cast_nullable_to_non_nullable
as int,wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,usAudio: null == usAudio ? _self.usAudio : usAudio // ignore: cast_nullable_to_non_nullable
as String,ukAudio: freezed == ukAudio ? _self.ukAudio : ukAudio // ignore: cast_nullable_to_non_nullable
as String?,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,ukDurationMs: freezed == ukDurationMs ? _self.ukDurationMs : ukDurationMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Lesson].
extension LessonPatterns on Lesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Lesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Lesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Lesson value)  $default,){
final _that = this;
switch (_that) {
case _Lesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Lesson value)?  $default,){
final _that = this;
switch (_that) {
case _Lesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'book_id')  int bookId,  String title, @JsonKey(name: 'indexName')  String indexText,  String? displayNo,  int sentenceCount,  int wordCount, @JsonKey(name: 'audioPath')  String usAudio, @JsonKey(name: 'britishAudioPath')  String? ukAudio,  int durationMs,  int? ukDurationMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Lesson() when $default != null:
return $default(_that.id,_that.bookId,_that.title,_that.indexText,_that.displayNo,_that.sentenceCount,_that.wordCount,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'book_id')  int bookId,  String title, @JsonKey(name: 'indexName')  String indexText,  String? displayNo,  int sentenceCount,  int wordCount, @JsonKey(name: 'audioPath')  String usAudio, @JsonKey(name: 'britishAudioPath')  String? ukAudio,  int durationMs,  int? ukDurationMs)  $default,) {final _that = this;
switch (_that) {
case _Lesson():
return $default(_that.id,_that.bookId,_that.title,_that.indexText,_that.displayNo,_that.sentenceCount,_that.wordCount,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'book_id')  int bookId,  String title, @JsonKey(name: 'indexName')  String indexText,  String? displayNo,  int sentenceCount,  int wordCount, @JsonKey(name: 'audioPath')  String usAudio, @JsonKey(name: 'britishAudioPath')  String? ukAudio,  int durationMs,  int? ukDurationMs)?  $default,) {final _that = this;
switch (_that) {
case _Lesson() when $default != null:
return $default(_that.id,_that.bookId,_that.title,_that.indexText,_that.displayNo,_that.sentenceCount,_that.wordCount,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Lesson implements Lesson {
  const _Lesson({required this.id, @JsonKey(name: 'book_id') this.bookId = 0, this.title = '', @JsonKey(name: 'indexName') this.indexText = '', this.displayNo, this.sentenceCount = 0, this.wordCount = 0, @JsonKey(name: 'audioPath') this.usAudio = '', @JsonKey(name: 'britishAudioPath') this.ukAudio, this.durationMs = 0, this.ukDurationMs});
  factory _Lesson.fromJson(Map<String, dynamic> json) => _$LessonFromJson(json);

@override final  int id;
@override@JsonKey(name: 'book_id') final  int bookId;
@override@JsonKey() final  String title;
@override@JsonKey(name: 'indexName') final  String indexText;
@override final  String? displayNo;
@override@JsonKey() final  int sentenceCount;
@override@JsonKey() final  int wordCount;
@override@JsonKey(name: 'audioPath') final  String usAudio;
@override@JsonKey(name: 'britishAudioPath') final  String? ukAudio;
/// 美音音频时长（ms），LRC 时间轴以美音为准。
@override@JsonKey() final  int durationMs;
/// 英音音频时长（ms）：英音为独立录音，节奏与美音不同（M5 单独对齐）。
@override final  int? ukDurationMs;

/// Create a copy of Lesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LessonCopyWith<_Lesson> get copyWith => __$LessonCopyWithImpl<_Lesson>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LessonToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Lesson&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.indexText, indexText) || other.indexText == indexText)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.sentenceCount, sentenceCount) || other.sentenceCount == sentenceCount)&&(identical(other.wordCount, wordCount) || other.wordCount == wordCount)&&(identical(other.usAudio, usAudio) || other.usAudio == usAudio)&&(identical(other.ukAudio, ukAudio) || other.ukAudio == ukAudio)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.ukDurationMs, ukDurationMs) || other.ukDurationMs == ukDurationMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,bookId,title,indexText,displayNo,sentenceCount,wordCount,usAudio,ukAudio,durationMs,ukDurationMs);

@override
String toString() {
  return 'Lesson(id: $id, bookId: $bookId, title: $title, indexText: $indexText, displayNo: $displayNo, sentenceCount: $sentenceCount, wordCount: $wordCount, usAudio: $usAudio, ukAudio: $ukAudio, durationMs: $durationMs, ukDurationMs: $ukDurationMs)';
}


}

/// @nodoc
abstract mixin class _$LessonCopyWith<$Res> implements $LessonCopyWith<$Res> {
  factory _$LessonCopyWith(_Lesson value, $Res Function(_Lesson) _then) = __$LessonCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'book_id') int bookId, String title,@JsonKey(name: 'indexName') String indexText, String? displayNo, int sentenceCount, int wordCount,@JsonKey(name: 'audioPath') String usAudio,@JsonKey(name: 'britishAudioPath') String? ukAudio, int durationMs, int? ukDurationMs
});




}
/// @nodoc
class __$LessonCopyWithImpl<$Res>
    implements _$LessonCopyWith<$Res> {
  __$LessonCopyWithImpl(this._self, this._then);

  final _Lesson _self;
  final $Res Function(_Lesson) _then;

/// Create a copy of Lesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? title = null,Object? indexText = null,Object? displayNo = freezed,Object? sentenceCount = null,Object? wordCount = null,Object? usAudio = null,Object? ukAudio = freezed,Object? durationMs = null,Object? ukDurationMs = freezed,}) {
  return _then(_Lesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,indexText: null == indexText ? _self.indexText : indexText // ignore: cast_nullable_to_non_nullable
as String,displayNo: freezed == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String?,sentenceCount: null == sentenceCount ? _self.sentenceCount : sentenceCount // ignore: cast_nullable_to_non_nullable
as int,wordCount: null == wordCount ? _self.wordCount : wordCount // ignore: cast_nullable_to_non_nullable
as int,usAudio: null == usAudio ? _self.usAudio : usAudio // ignore: cast_nullable_to_non_nullable
as String,ukAudio: freezed == ukAudio ? _self.ukAudio : ukAudio // ignore: cast_nullable_to_non_nullable
as String?,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,ukDurationMs: freezed == ukDurationMs ? _self.ukDurationMs : ukDurationMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
