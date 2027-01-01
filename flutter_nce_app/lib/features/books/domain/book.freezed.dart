// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Book {

@JsonKey(name: 'book_id') int get bookId;@JsonKey(name: 'book_name') String get name;@JsonKey(name: 'book_subtitle') String get subtitle;@JsonKey(name: 'book_total_lessons') int get totalLessons;@JsonKey(name: 'book_cover') String? get coverUrl;@JsonKey(name: 'book_cover_path') String? get coverPath; List<String> get voices;
/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookCopyWith<Book> get copyWith => _$BookCopyWithImpl<Book>(this as Book, _$identity);

  /// Serializes this Book to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Book&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.name, name) || other.name == name)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.coverPath, coverPath) || other.coverPath == coverPath)&&const DeepCollectionEquality().equals(other.voices, voices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookId,name,subtitle,totalLessons,coverUrl,coverPath,const DeepCollectionEquality().hash(voices));

@override
String toString() {
  return 'Book(bookId: $bookId, name: $name, subtitle: $subtitle, totalLessons: $totalLessons, coverUrl: $coverUrl, coverPath: $coverPath, voices: $voices)';
}


}

/// @nodoc
abstract mixin class $BookCopyWith<$Res>  {
  factory $BookCopyWith(Book value, $Res Function(Book) _then) = _$BookCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'book_id') int bookId,@JsonKey(name: 'book_name') String name,@JsonKey(name: 'book_subtitle') String subtitle,@JsonKey(name: 'book_total_lessons') int totalLessons,@JsonKey(name: 'book_cover') String? coverUrl,@JsonKey(name: 'book_cover_path') String? coverPath, List<String> voices
});




}
/// @nodoc
class _$BookCopyWithImpl<$Res>
    implements $BookCopyWith<$Res> {
  _$BookCopyWithImpl(this._self, this._then);

  final Book _self;
  final $Res Function(Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? name = null,Object? subtitle = null,Object? totalLessons = null,Object? coverUrl = freezed,Object? coverPath = freezed,Object? voices = null,}) {
  return _then(Book(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,voices: null == voices ? _self.voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Book].
extension BookPatterns on Book {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Book value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Book() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Book value)  $default,){
final _that = this;
switch (_that) {
case _Book():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Book value)?  $default,){
final _that = this;
switch (_that) {
case _Book() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'book_id')  int bookId, @JsonKey(name: 'book_name')  String name, @JsonKey(name: 'book_subtitle')  String subtitle, @JsonKey(name: 'book_total_lessons')  int totalLessons, @JsonKey(name: 'book_cover')  String? coverUrl, @JsonKey(name: 'book_cover_path')  String? coverPath,  List<String> voices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverPath,_that.voices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'book_id')  int bookId, @JsonKey(name: 'book_name')  String name, @JsonKey(name: 'book_subtitle')  String subtitle, @JsonKey(name: 'book_total_lessons')  int totalLessons, @JsonKey(name: 'book_cover')  String? coverUrl, @JsonKey(name: 'book_cover_path')  String? coverPath,  List<String> voices)  $default,) {final _that = this;
switch (_that) {
case _Book():
return $default(_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverPath,_that.voices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'book_id')  int bookId, @JsonKey(name: 'book_name')  String name, @JsonKey(name: 'book_subtitle')  String subtitle, @JsonKey(name: 'book_total_lessons')  int totalLessons, @JsonKey(name: 'book_cover')  String? coverUrl, @JsonKey(name: 'book_cover_path')  String? coverPath,  List<String> voices)?  $default,) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverPath,_that.voices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Book implements Book {
  const _Book({@JsonKey(name: 'book_id') required this.bookId, @JsonKey(name: 'book_name') required this.name, @JsonKey(name: 'book_subtitle') this.subtitle = '', @JsonKey(name: 'book_total_lessons') this.totalLessons = 0, @JsonKey(name: 'book_cover') this.coverUrl, @JsonKey(name: 'book_cover_path') this.coverPath,  List<String> voices = const <String>['us', 'uk']}): _voices = voices;
  factory _Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);

@override@JsonKey(name: 'book_id') final  int bookId;
@override@JsonKey(name: 'book_name') final  String name;
@override@JsonKey(name: 'book_subtitle') final  String subtitle;
@override@JsonKey(name: 'book_total_lessons') final  int totalLessons;
@override@JsonKey(name: 'book_cover') final  String? coverUrl;
@override@JsonKey(name: 'book_cover_path') final  String? coverPath;
 final  List<String> _voices;
@override@JsonKey() List<String> get voices {
  if (_voices is EqualUnmodifiableListView) return _voices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_voices);
}


/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookCopyWith<_Book> get copyWith => __$BookCopyWithImpl<_Book>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Book&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.name, name) || other.name == name)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.coverPath, coverPath) || other.coverPath == coverPath)&&const DeepCollectionEquality().equals(other._voices, _voices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookId,name,subtitle,totalLessons,coverUrl,coverPath,const DeepCollectionEquality().hash(_voices));

@override
String toString() {
  return 'Book(bookId: $bookId, name: $name, subtitle: $subtitle, totalLessons: $totalLessons, coverUrl: $coverUrl, coverPath: $coverPath, voices: $voices)';
}


}

/// @nodoc
abstract mixin class _$BookCopyWith<$Res> implements $BookCopyWith<$Res> {
  factory _$BookCopyWith(_Book value, $Res Function(_Book) _then) = __$BookCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'book_id') int bookId,@JsonKey(name: 'book_name') String name,@JsonKey(name: 'book_subtitle') String subtitle,@JsonKey(name: 'book_total_lessons') int totalLessons,@JsonKey(name: 'book_cover') String? coverUrl,@JsonKey(name: 'book_cover_path') String? coverPath, List<String> voices
});




}
/// @nodoc
class __$BookCopyWithImpl<$Res>
    implements _$BookCopyWith<$Res> {
  __$BookCopyWithImpl(this._self, this._then);

  final _Book _self;
  final $Res Function(_Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? name = null,Object? subtitle = null,Object? totalLessons = null,Object? coverUrl = freezed,Object? coverPath = freezed,Object? voices = null,}) {
  return _then(_Book(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,voices: null == voices ? _self._voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
