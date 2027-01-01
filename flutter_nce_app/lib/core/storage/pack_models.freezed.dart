// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pack_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PackManifest {

 int get schemaVersion; int get dataVersion; String? get minAppVersion; String? get generatedAt; List<ManifestBook> get books;
/// Create a copy of PackManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackManifestCopyWith<PackManifest> get copyWith => _$PackManifestCopyWithImpl<PackManifest>(this as PackManifest, _$identity);

  /// Serializes this PackManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackManifest&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&const DeepCollectionEquality().equals(other.books, books));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,dataVersion,minAppVersion,generatedAt,const DeepCollectionEquality().hash(books));

@override
String toString() {
  return 'PackManifest(schemaVersion: $schemaVersion, dataVersion: $dataVersion, minAppVersion: $minAppVersion, generatedAt: $generatedAt, books: $books)';
}


}

/// @nodoc
abstract mixin class $PackManifestCopyWith<$Res>  {
  factory $PackManifestCopyWith(PackManifest value, $Res Function(PackManifest) _then) = _$PackManifestCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, int dataVersion, String? minAppVersion, String? generatedAt, List<ManifestBook> books
});




}
/// @nodoc
class _$PackManifestCopyWithImpl<$Res>
    implements $PackManifestCopyWith<$Res> {
  _$PackManifestCopyWithImpl(this._self, this._then);

  final PackManifest _self;
  final $Res Function(PackManifest) _then;

/// Create a copy of PackManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? dataVersion = null,Object? minAppVersion = freezed,Object? generatedAt = freezed,Object? books = null,}) {
  return _then(PackManifest(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,generatedAt: freezed == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String?,books: null == books ? _self.books : books // ignore: cast_nullable_to_non_nullable
as List<ManifestBook>,
  ));
}

}


/// Adds pattern-matching-related methods to [PackManifest].
extension PackManifestPatterns on PackManifest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackManifest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackManifest value)  $default,){
final _that = this;
switch (_that) {
case _PackManifest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackManifest value)?  $default,){
final _that = this;
switch (_that) {
case _PackManifest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  int dataVersion,  String? minAppVersion,  String? generatedAt,  List<ManifestBook> books)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackManifest() when $default != null:
return $default(_that.schemaVersion,_that.dataVersion,_that.minAppVersion,_that.generatedAt,_that.books);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  int dataVersion,  String? minAppVersion,  String? generatedAt,  List<ManifestBook> books)  $default,) {final _that = this;
switch (_that) {
case _PackManifest():
return $default(_that.schemaVersion,_that.dataVersion,_that.minAppVersion,_that.generatedAt,_that.books);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  int dataVersion,  String? minAppVersion,  String? generatedAt,  List<ManifestBook> books)?  $default,) {final _that = this;
switch (_that) {
case _PackManifest() when $default != null:
return $default(_that.schemaVersion,_that.dataVersion,_that.minAppVersion,_that.generatedAt,_that.books);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackManifest implements PackManifest {
  const _PackManifest({this.schemaVersion = 3, this.dataVersion = 3, this.minAppVersion, this.generatedAt,  List<ManifestBook> books = const <ManifestBook>[]}): _books = books;
  factory _PackManifest.fromJson(Map<String, dynamic> json) => _$PackManifestFromJson(json);

@override@JsonKey() final  int schemaVersion;
@override@JsonKey() final  int dataVersion;
@override final  String? minAppVersion;
@override final  String? generatedAt;
 final  List<ManifestBook> _books;
@override@JsonKey() List<ManifestBook> get books {
  if (_books is EqualUnmodifiableListView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_books);
}


/// Create a copy of PackManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackManifestCopyWith<_PackManifest> get copyWith => __$PackManifestCopyWithImpl<_PackManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackManifestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackManifest&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&const DeepCollectionEquality().equals(other._books, _books));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,dataVersion,minAppVersion,generatedAt,const DeepCollectionEquality().hash(_books));

@override
String toString() {
  return 'PackManifest(schemaVersion: $schemaVersion, dataVersion: $dataVersion, minAppVersion: $minAppVersion, generatedAt: $generatedAt, books: $books)';
}


}

/// @nodoc
abstract mixin class _$PackManifestCopyWith<$Res> implements $PackManifestCopyWith<$Res> {
  factory _$PackManifestCopyWith(_PackManifest value, $Res Function(_PackManifest) _then) = __$PackManifestCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, int dataVersion, String? minAppVersion, String? generatedAt, List<ManifestBook> books
});




}
/// @nodoc
class __$PackManifestCopyWithImpl<$Res>
    implements _$PackManifestCopyWith<$Res> {
  __$PackManifestCopyWithImpl(this._self, this._then);

  final _PackManifest _self;
  final $Res Function(_PackManifest) _then;

/// Create a copy of PackManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? dataVersion = null,Object? minAppVersion = freezed,Object? generatedAt = freezed,Object? books = null,}) {
  return _then(_PackManifest(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,generatedAt: freezed == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String?,books: null == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as List<ManifestBook>,
  ));
}


}


/// @nodoc
mixin _$ManifestBook {

 int get bookId; String get title; String get subtitle; String? get coverUrl; String get packUrl; List<String> get voices; int get sizeBytes; String get sha256; int get lessons; int get sentences; int get words; int get dataVersion; ManifestVariants? get variants;
/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestBookCopyWith<ManifestBook> get copyWith => _$ManifestBookCopyWithImpl<ManifestBook>(this as ManifestBook, _$identity);

  /// Serializes this ManifestBook to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestBook&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.packUrl, packUrl) || other.packUrl == packUrl)&&const DeepCollectionEquality().equals(other.voices, voices)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.lessons, lessons) || other.lessons == lessons)&&(identical(other.sentences, sentences) || other.sentences == sentences)&&(identical(other.words, words) || other.words == words)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.variants, variants) || other.variants == variants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookId,title,subtitle,coverUrl,packUrl,const DeepCollectionEquality().hash(voices),sizeBytes,sha256,lessons,sentences,words,dataVersion,variants);

@override
String toString() {
  return 'ManifestBook(bookId: $bookId, title: $title, subtitle: $subtitle, coverUrl: $coverUrl, packUrl: $packUrl, voices: $voices, sizeBytes: $sizeBytes, sha256: $sha256, lessons: $lessons, sentences: $sentences, words: $words, dataVersion: $dataVersion, variants: $variants)';
}


}

/// @nodoc
abstract mixin class $ManifestBookCopyWith<$Res>  {
  factory $ManifestBookCopyWith(ManifestBook value, $Res Function(ManifestBook) _then) = _$ManifestBookCopyWithImpl;
@useResult
$Res call({
 int bookId, String title, String subtitle, String? coverUrl, String packUrl, List<String> voices, int sizeBytes, String sha256, int lessons, int sentences, int words, int dataVersion, ManifestVariants? variants
});


$ManifestVariantsCopyWith<$Res>? get variants;

}
/// @nodoc
class _$ManifestBookCopyWithImpl<$Res>
    implements $ManifestBookCopyWith<$Res> {
  _$ManifestBookCopyWithImpl(this._self, this._then);

  final ManifestBook _self;
  final $Res Function(ManifestBook) _then;

/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? title = null,Object? subtitle = null,Object? coverUrl = freezed,Object? packUrl = null,Object? voices = null,Object? sizeBytes = null,Object? sha256 = null,Object? lessons = null,Object? sentences = null,Object? words = null,Object? dataVersion = null,Object? variants = freezed,}) {
  return _then(ManifestBook(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,packUrl: null == packUrl ? _self.packUrl : packUrl // ignore: cast_nullable_to_non_nullable
as String,voices: null == voices ? _self.voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,lessons: null == lessons ? _self.lessons : lessons // ignore: cast_nullable_to_non_nullable
as int,sentences: null == sentences ? _self.sentences : sentences // ignore: cast_nullable_to_non_nullable
as int,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,variants: freezed == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as ManifestVariants?,
  ));
}
/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ManifestVariantsCopyWith<$Res>? get variants {
    if (_self.variants == null) {
    return null;
  }

  return $ManifestVariantsCopyWith<$Res>(_self.variants!, (value) {
    return _then(_self.copyWith(variants: value));
  });
}
}


/// Adds pattern-matching-related methods to [ManifestBook].
extension ManifestBookPatterns on ManifestBook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManifestBook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManifestBook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManifestBook value)  $default,){
final _that = this;
switch (_that) {
case _ManifestBook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManifestBook value)?  $default,){
final _that = this;
switch (_that) {
case _ManifestBook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bookId,  String title,  String subtitle,  String? coverUrl,  String packUrl,  List<String> voices,  int sizeBytes,  String sha256,  int lessons,  int sentences,  int words,  int dataVersion,  ManifestVariants? variants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManifestBook() when $default != null:
return $default(_that.bookId,_that.title,_that.subtitle,_that.coverUrl,_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256,_that.lessons,_that.sentences,_that.words,_that.dataVersion,_that.variants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bookId,  String title,  String subtitle,  String? coverUrl,  String packUrl,  List<String> voices,  int sizeBytes,  String sha256,  int lessons,  int sentences,  int words,  int dataVersion,  ManifestVariants? variants)  $default,) {final _that = this;
switch (_that) {
case _ManifestBook():
return $default(_that.bookId,_that.title,_that.subtitle,_that.coverUrl,_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256,_that.lessons,_that.sentences,_that.words,_that.dataVersion,_that.variants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bookId,  String title,  String subtitle,  String? coverUrl,  String packUrl,  List<String> voices,  int sizeBytes,  String sha256,  int lessons,  int sentences,  int words,  int dataVersion,  ManifestVariants? variants)?  $default,) {final _that = this;
switch (_that) {
case _ManifestBook() when $default != null:
return $default(_that.bookId,_that.title,_that.subtitle,_that.coverUrl,_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256,_that.lessons,_that.sentences,_that.words,_that.dataVersion,_that.variants);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManifestBook implements ManifestBook {
  const _ManifestBook({required this.bookId, this.title = '', this.subtitle = '', this.coverUrl, this.packUrl = '',  List<String> voices = const <String>['us', 'uk'], this.sizeBytes = 0, this.sha256 = '', this.lessons = 0, this.sentences = 0, this.words = 0, this.dataVersion = 3, this.variants}): _voices = voices;
  factory _ManifestBook.fromJson(Map<String, dynamic> json) => _$ManifestBookFromJson(json);

@override final  int bookId;
@override@JsonKey() final  String title;
@override@JsonKey() final  String subtitle;
@override final  String? coverUrl;
@override@JsonKey() final  String packUrl;
 final  List<String> _voices;
@override@JsonKey() List<String> get voices {
  if (_voices is EqualUnmodifiableListView) return _voices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_voices);
}

@override@JsonKey() final  int sizeBytes;
@override@JsonKey() final  String sha256;
@override@JsonKey() final  int lessons;
@override@JsonKey() final  int sentences;
@override@JsonKey() final  int words;
@override@JsonKey() final  int dataVersion;
@override final  ManifestVariants? variants;

/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManifestBookCopyWith<_ManifestBook> get copyWith => __$ManifestBookCopyWithImpl<_ManifestBook>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManifestBookToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManifestBook&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.packUrl, packUrl) || other.packUrl == packUrl)&&const DeepCollectionEquality().equals(other._voices, _voices)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256)&&(identical(other.lessons, lessons) || other.lessons == lessons)&&(identical(other.sentences, sentences) || other.sentences == sentences)&&(identical(other.words, words) || other.words == words)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.variants, variants) || other.variants == variants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookId,title,subtitle,coverUrl,packUrl,const DeepCollectionEquality().hash(_voices),sizeBytes,sha256,lessons,sentences,words,dataVersion,variants);

@override
String toString() {
  return 'ManifestBook(bookId: $bookId, title: $title, subtitle: $subtitle, coverUrl: $coverUrl, packUrl: $packUrl, voices: $voices, sizeBytes: $sizeBytes, sha256: $sha256, lessons: $lessons, sentences: $sentences, words: $words, dataVersion: $dataVersion, variants: $variants)';
}


}

/// @nodoc
abstract mixin class _$ManifestBookCopyWith<$Res> implements $ManifestBookCopyWith<$Res> {
  factory _$ManifestBookCopyWith(_ManifestBook value, $Res Function(_ManifestBook) _then) = __$ManifestBookCopyWithImpl;
@override @useResult
$Res call({
 int bookId, String title, String subtitle, String? coverUrl, String packUrl, List<String> voices, int sizeBytes, String sha256, int lessons, int sentences, int words, int dataVersion, ManifestVariants? variants
});


@override $ManifestVariantsCopyWith<$Res>? get variants;

}
/// @nodoc
class __$ManifestBookCopyWithImpl<$Res>
    implements _$ManifestBookCopyWith<$Res> {
  __$ManifestBookCopyWithImpl(this._self, this._then);

  final _ManifestBook _self;
  final $Res Function(_ManifestBook) _then;

/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? title = null,Object? subtitle = null,Object? coverUrl = freezed,Object? packUrl = null,Object? voices = null,Object? sizeBytes = null,Object? sha256 = null,Object? lessons = null,Object? sentences = null,Object? words = null,Object? dataVersion = null,Object? variants = freezed,}) {
  return _then(_ManifestBook(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,packUrl: null == packUrl ? _self.packUrl : packUrl // ignore: cast_nullable_to_non_nullable
as String,voices: null == voices ? _self._voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,lessons: null == lessons ? _self.lessons : lessons // ignore: cast_nullable_to_non_nullable
as int,sentences: null == sentences ? _self.sentences : sentences // ignore: cast_nullable_to_non_nullable
as int,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,variants: freezed == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as ManifestVariants?,
  ));
}

/// Create a copy of ManifestBook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ManifestVariantsCopyWith<$Res>? get variants {
    if (_self.variants == null) {
    return null;
  }

  return $ManifestVariantsCopyWith<$Res>(_self.variants!, (value) {
    return _then(_self.copyWith(variants: value));
  });
}
}


/// @nodoc
mixin _$ManifestVariants {

 ManifestVariant? get usOnly;
/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestVariantsCopyWith<ManifestVariants> get copyWith => _$ManifestVariantsCopyWithImpl<ManifestVariants>(this as ManifestVariants, _$identity);

  /// Serializes this ManifestVariants to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestVariants&&(identical(other.usOnly, usOnly) || other.usOnly == usOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,usOnly);

@override
String toString() {
  return 'ManifestVariants(usOnly: $usOnly)';
}


}

/// @nodoc
abstract mixin class $ManifestVariantsCopyWith<$Res>  {
  factory $ManifestVariantsCopyWith(ManifestVariants value, $Res Function(ManifestVariants) _then) = _$ManifestVariantsCopyWithImpl;
@useResult
$Res call({
 ManifestVariant? usOnly
});


$ManifestVariantCopyWith<$Res>? get usOnly;

}
/// @nodoc
class _$ManifestVariantsCopyWithImpl<$Res>
    implements $ManifestVariantsCopyWith<$Res> {
  _$ManifestVariantsCopyWithImpl(this._self, this._then);

  final ManifestVariants _self;
  final $Res Function(ManifestVariants) _then;

/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? usOnly = freezed,}) {
  return _then(ManifestVariants(
usOnly: freezed == usOnly ? _self.usOnly : usOnly // ignore: cast_nullable_to_non_nullable
as ManifestVariant?,
  ));
}
/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ManifestVariantCopyWith<$Res>? get usOnly {
    if (_self.usOnly == null) {
    return null;
  }

  return $ManifestVariantCopyWith<$Res>(_self.usOnly!, (value) {
    return _then(_self.copyWith(usOnly: value));
  });
}
}


/// Adds pattern-matching-related methods to [ManifestVariants].
extension ManifestVariantsPatterns on ManifestVariants {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManifestVariants value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManifestVariants() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManifestVariants value)  $default,){
final _that = this;
switch (_that) {
case _ManifestVariants():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManifestVariants value)?  $default,){
final _that = this;
switch (_that) {
case _ManifestVariants() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ManifestVariant? usOnly)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManifestVariants() when $default != null:
return $default(_that.usOnly);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ManifestVariant? usOnly)  $default,) {final _that = this;
switch (_that) {
case _ManifestVariants():
return $default(_that.usOnly);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ManifestVariant? usOnly)?  $default,) {final _that = this;
switch (_that) {
case _ManifestVariants() when $default != null:
return $default(_that.usOnly);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManifestVariants implements ManifestVariants {
  const _ManifestVariants({this.usOnly});
  factory _ManifestVariants.fromJson(Map<String, dynamic> json) => _$ManifestVariantsFromJson(json);

@override final  ManifestVariant? usOnly;

/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManifestVariantsCopyWith<_ManifestVariants> get copyWith => __$ManifestVariantsCopyWithImpl<_ManifestVariants>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManifestVariantsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManifestVariants&&(identical(other.usOnly, usOnly) || other.usOnly == usOnly));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,usOnly);

@override
String toString() {
  return 'ManifestVariants(usOnly: $usOnly)';
}


}

/// @nodoc
abstract mixin class _$ManifestVariantsCopyWith<$Res> implements $ManifestVariantsCopyWith<$Res> {
  factory _$ManifestVariantsCopyWith(_ManifestVariants value, $Res Function(_ManifestVariants) _then) = __$ManifestVariantsCopyWithImpl;
@override @useResult
$Res call({
 ManifestVariant? usOnly
});


@override $ManifestVariantCopyWith<$Res>? get usOnly;

}
/// @nodoc
class __$ManifestVariantsCopyWithImpl<$Res>
    implements _$ManifestVariantsCopyWith<$Res> {
  __$ManifestVariantsCopyWithImpl(this._self, this._then);

  final _ManifestVariants _self;
  final $Res Function(_ManifestVariants) _then;

/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? usOnly = freezed,}) {
  return _then(_ManifestVariants(
usOnly: freezed == usOnly ? _self.usOnly : usOnly // ignore: cast_nullable_to_non_nullable
as ManifestVariant?,
  ));
}

/// Create a copy of ManifestVariants
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ManifestVariantCopyWith<$Res>? get usOnly {
    if (_self.usOnly == null) {
    return null;
  }

  return $ManifestVariantCopyWith<$Res>(_self.usOnly!, (value) {
    return _then(_self.copyWith(usOnly: value));
  });
}
}


/// @nodoc
mixin _$ManifestVariant {

 String get packUrl; List<String> get voices; int get sizeBytes; String get sha256;
/// Create a copy of ManifestVariant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestVariantCopyWith<ManifestVariant> get copyWith => _$ManifestVariantCopyWithImpl<ManifestVariant>(this as ManifestVariant, _$identity);

  /// Serializes this ManifestVariant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestVariant&&(identical(other.packUrl, packUrl) || other.packUrl == packUrl)&&const DeepCollectionEquality().equals(other.voices, voices)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packUrl,const DeepCollectionEquality().hash(voices),sizeBytes,sha256);

@override
String toString() {
  return 'ManifestVariant(packUrl: $packUrl, voices: $voices, sizeBytes: $sizeBytes, sha256: $sha256)';
}


}

/// @nodoc
abstract mixin class $ManifestVariantCopyWith<$Res>  {
  factory $ManifestVariantCopyWith(ManifestVariant value, $Res Function(ManifestVariant) _then) = _$ManifestVariantCopyWithImpl;
@useResult
$Res call({
 String packUrl, List<String> voices, int sizeBytes, String sha256
});




}
/// @nodoc
class _$ManifestVariantCopyWithImpl<$Res>
    implements $ManifestVariantCopyWith<$Res> {
  _$ManifestVariantCopyWithImpl(this._self, this._then);

  final ManifestVariant _self;
  final $Res Function(ManifestVariant) _then;

/// Create a copy of ManifestVariant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packUrl = null,Object? voices = null,Object? sizeBytes = null,Object? sha256 = null,}) {
  return _then(ManifestVariant(
packUrl: null == packUrl ? _self.packUrl : packUrl // ignore: cast_nullable_to_non_nullable
as String,voices: null == voices ? _self.voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ManifestVariant].
extension ManifestVariantPatterns on ManifestVariant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManifestVariant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManifestVariant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManifestVariant value)  $default,){
final _that = this;
switch (_that) {
case _ManifestVariant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManifestVariant value)?  $default,){
final _that = this;
switch (_that) {
case _ManifestVariant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packUrl,  List<String> voices,  int sizeBytes,  String sha256)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManifestVariant() when $default != null:
return $default(_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packUrl,  List<String> voices,  int sizeBytes,  String sha256)  $default,) {final _that = this;
switch (_that) {
case _ManifestVariant():
return $default(_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packUrl,  List<String> voices,  int sizeBytes,  String sha256)?  $default,) {final _that = this;
switch (_that) {
case _ManifestVariant() when $default != null:
return $default(_that.packUrl,_that.voices,_that.sizeBytes,_that.sha256);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManifestVariant implements ManifestVariant {
  const _ManifestVariant({required this.packUrl,  List<String> voices = const <String>['us'], this.sizeBytes = 0, this.sha256 = ''}): _voices = voices;
  factory _ManifestVariant.fromJson(Map<String, dynamic> json) => _$ManifestVariantFromJson(json);

@override final  String packUrl;
 final  List<String> _voices;
@override@JsonKey() List<String> get voices {
  if (_voices is EqualUnmodifiableListView) return _voices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_voices);
}

@override@JsonKey() final  int sizeBytes;
@override@JsonKey() final  String sha256;

/// Create a copy of ManifestVariant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManifestVariantCopyWith<_ManifestVariant> get copyWith => __$ManifestVariantCopyWithImpl<_ManifestVariant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManifestVariantToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManifestVariant&&(identical(other.packUrl, packUrl) || other.packUrl == packUrl)&&const DeepCollectionEquality().equals(other._voices, _voices)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.sha256, sha256) || other.sha256 == sha256));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packUrl,const DeepCollectionEquality().hash(_voices),sizeBytes,sha256);

@override
String toString() {
  return 'ManifestVariant(packUrl: $packUrl, voices: $voices, sizeBytes: $sizeBytes, sha256: $sha256)';
}


}

/// @nodoc
abstract mixin class _$ManifestVariantCopyWith<$Res> implements $ManifestVariantCopyWith<$Res> {
  factory _$ManifestVariantCopyWith(_ManifestVariant value, $Res Function(_ManifestVariant) _then) = __$ManifestVariantCopyWithImpl;
@override @useResult
$Res call({
 String packUrl, List<String> voices, int sizeBytes, String sha256
});




}
/// @nodoc
class __$ManifestVariantCopyWithImpl<$Res>
    implements _$ManifestVariantCopyWith<$Res> {
  __$ManifestVariantCopyWithImpl(this._self, this._then);

  final _ManifestVariant _self;
  final $Res Function(_ManifestVariant) _then;

/// Create a copy of ManifestVariant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packUrl = null,Object? voices = null,Object? sizeBytes = null,Object? sha256 = null,}) {
  return _then(_ManifestVariant(
packUrl: null == packUrl ? _self.packUrl : packUrl // ignore: cast_nullable_to_non_nullable
as String,voices: null == voices ? _self._voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,sha256: null == sha256 ? _self.sha256 : sha256 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PackData {

 int get schemaVersion; int get dataVersion; String get packKey; int get bookId; String get name; String get subtitle; int get totalLessons; String? get coverUrl;/// 随包封面的相对路径（如 `cover.jpg`，dataVersion ≥ 6）；存在时 App 优先读取包内本地封面。
 String? get coverFile; List<String> get voices; List<PackLesson> get lessons;
/// Create a copy of PackData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackDataCopyWith<PackData> get copyWith => _$PackDataCopyWithImpl<PackData>(this as PackData, _$identity);

  /// Serializes this PackData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackData&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.packKey, packKey) || other.packKey == packKey)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.name, name) || other.name == name)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.coverFile, coverFile) || other.coverFile == coverFile)&&const DeepCollectionEquality().equals(other.voices, voices)&&const DeepCollectionEquality().equals(other.lessons, lessons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,dataVersion,packKey,bookId,name,subtitle,totalLessons,coverUrl,coverFile,const DeepCollectionEquality().hash(voices),const DeepCollectionEquality().hash(lessons));

@override
String toString() {
  return 'PackData(schemaVersion: $schemaVersion, dataVersion: $dataVersion, packKey: $packKey, bookId: $bookId, name: $name, subtitle: $subtitle, totalLessons: $totalLessons, coverUrl: $coverUrl, coverFile: $coverFile, voices: $voices, lessons: $lessons)';
}


}

/// @nodoc
abstract mixin class $PackDataCopyWith<$Res>  {
  factory $PackDataCopyWith(PackData value, $Res Function(PackData) _then) = _$PackDataCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, int dataVersion, String packKey, int bookId, String name, String subtitle, int totalLessons, String? coverUrl, String? coverFile, List<String> voices, List<PackLesson> lessons
});




}
/// @nodoc
class _$PackDataCopyWithImpl<$Res>
    implements $PackDataCopyWith<$Res> {
  _$PackDataCopyWithImpl(this._self, this._then);

  final PackData _self;
  final $Res Function(PackData) _then;

/// Create a copy of PackData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? dataVersion = null,Object? packKey = null,Object? bookId = null,Object? name = null,Object? subtitle = null,Object? totalLessons = null,Object? coverUrl = freezed,Object? coverFile = freezed,Object? voices = null,Object? lessons = null,}) {
  return _then(PackData(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,packKey: null == packKey ? _self.packKey : packKey // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverFile: freezed == coverFile ? _self.coverFile : coverFile // ignore: cast_nullable_to_non_nullable
as String?,voices: null == voices ? _self.voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,lessons: null == lessons ? _self.lessons : lessons // ignore: cast_nullable_to_non_nullable
as List<PackLesson>,
  ));
}

}


/// Adds pattern-matching-related methods to [PackData].
extension PackDataPatterns on PackData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackData value)  $default,){
final _that = this;
switch (_that) {
case _PackData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackData value)?  $default,){
final _that = this;
switch (_that) {
case _PackData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  int dataVersion,  String packKey,  int bookId,  String name,  String subtitle,  int totalLessons,  String? coverUrl,  String? coverFile,  List<String> voices,  List<PackLesson> lessons)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackData() when $default != null:
return $default(_that.schemaVersion,_that.dataVersion,_that.packKey,_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverFile,_that.voices,_that.lessons);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  int dataVersion,  String packKey,  int bookId,  String name,  String subtitle,  int totalLessons,  String? coverUrl,  String? coverFile,  List<String> voices,  List<PackLesson> lessons)  $default,) {final _that = this;
switch (_that) {
case _PackData():
return $default(_that.schemaVersion,_that.dataVersion,_that.packKey,_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverFile,_that.voices,_that.lessons);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  int dataVersion,  String packKey,  int bookId,  String name,  String subtitle,  int totalLessons,  String? coverUrl,  String? coverFile,  List<String> voices,  List<PackLesson> lessons)?  $default,) {final _that = this;
switch (_that) {
case _PackData() when $default != null:
return $default(_that.schemaVersion,_that.dataVersion,_that.packKey,_that.bookId,_that.name,_that.subtitle,_that.totalLessons,_that.coverUrl,_that.coverFile,_that.voices,_that.lessons);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackData implements PackData {
  const _PackData({this.schemaVersion = 3, this.dataVersion = 3, this.packKey = '', required this.bookId, this.name = '', this.subtitle = '', this.totalLessons = 0, this.coverUrl, this.coverFile,  List<String> voices = const <String>['us', 'uk'],  List<PackLesson> lessons = const <PackLesson>[]}): _voices = voices,_lessons = lessons;
  factory _PackData.fromJson(Map<String, dynamic> json) => _$PackDataFromJson(json);

@override@JsonKey() final  int schemaVersion;
@override@JsonKey() final  int dataVersion;
@override@JsonKey() final  String packKey;
@override final  int bookId;
@override@JsonKey() final  String name;
@override@JsonKey() final  String subtitle;
@override@JsonKey() final  int totalLessons;
@override final  String? coverUrl;
/// 随包封面的相对路径（如 `cover.jpg`，dataVersion ≥ 6）；存在时 App 优先读取包内本地封面。
@override final  String? coverFile;
 final  List<String> _voices;
@override@JsonKey() List<String> get voices {
  if (_voices is EqualUnmodifiableListView) return _voices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_voices);
}

 final  List<PackLesson> _lessons;
@override@JsonKey() List<PackLesson> get lessons {
  if (_lessons is EqualUnmodifiableListView) return _lessons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lessons);
}


/// Create a copy of PackData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackDataCopyWith<_PackData> get copyWith => __$PackDataCopyWithImpl<_PackData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackData&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.dataVersion, dataVersion) || other.dataVersion == dataVersion)&&(identical(other.packKey, packKey) || other.packKey == packKey)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.name, name) || other.name == name)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.totalLessons, totalLessons) || other.totalLessons == totalLessons)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.coverFile, coverFile) || other.coverFile == coverFile)&&const DeepCollectionEquality().equals(other._voices, _voices)&&const DeepCollectionEquality().equals(other._lessons, _lessons));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,schemaVersion,dataVersion,packKey,bookId,name,subtitle,totalLessons,coverUrl,coverFile,const DeepCollectionEquality().hash(_voices),const DeepCollectionEquality().hash(_lessons));

@override
String toString() {
  return 'PackData(schemaVersion: $schemaVersion, dataVersion: $dataVersion, packKey: $packKey, bookId: $bookId, name: $name, subtitle: $subtitle, totalLessons: $totalLessons, coverUrl: $coverUrl, coverFile: $coverFile, voices: $voices, lessons: $lessons)';
}


}

/// @nodoc
abstract mixin class _$PackDataCopyWith<$Res> implements $PackDataCopyWith<$Res> {
  factory _$PackDataCopyWith(_PackData value, $Res Function(_PackData) _then) = __$PackDataCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, int dataVersion, String packKey, int bookId, String name, String subtitle, int totalLessons, String? coverUrl, String? coverFile, List<String> voices, List<PackLesson> lessons
});




}
/// @nodoc
class __$PackDataCopyWithImpl<$Res>
    implements _$PackDataCopyWith<$Res> {
  __$PackDataCopyWithImpl(this._self, this._then);

  final _PackData _self;
  final $Res Function(_PackData) _then;

/// Create a copy of PackData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? dataVersion = null,Object? packKey = null,Object? bookId = null,Object? name = null,Object? subtitle = null,Object? totalLessons = null,Object? coverUrl = freezed,Object? coverFile = freezed,Object? voices = null,Object? lessons = null,}) {
  return _then(_PackData(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,dataVersion: null == dataVersion ? _self.dataVersion : dataVersion // ignore: cast_nullable_to_non_nullable
as int,packKey: null == packKey ? _self.packKey : packKey // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,totalLessons: null == totalLessons ? _self.totalLessons : totalLessons // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,coverFile: freezed == coverFile ? _self.coverFile : coverFile // ignore: cast_nullable_to_non_nullable
as String?,voices: null == voices ? _self._voices : voices // ignore: cast_nullable_to_non_nullable
as List<String>,lessons: null == lessons ? _self._lessons : lessons // ignore: cast_nullable_to_non_nullable
as List<PackLesson>,
  ));
}


}


/// @nodoc
mixin _$PackLesson {

 int get id; String get title; String get indexText; String? get displayNo; String get usAudio; String? get ukAudio; int get durationMs; int? get ukDurationMs; List<PackSentence> get sentences; List<PackWord> get words; PackAlignment? get alignment; String? get alignSource; double? get alignConfidence;
/// Create a copy of PackLesson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackLessonCopyWith<PackLesson> get copyWith => _$PackLessonCopyWithImpl<PackLesson>(this as PackLesson, _$identity);

  /// Serializes this PackLesson to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackLesson&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.indexText, indexText) || other.indexText == indexText)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.usAudio, usAudio) || other.usAudio == usAudio)&&(identical(other.ukAudio, ukAudio) || other.ukAudio == ukAudio)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.ukDurationMs, ukDurationMs) || other.ukDurationMs == ukDurationMs)&&const DeepCollectionEquality().equals(other.sentences, sentences)&&const DeepCollectionEquality().equals(other.words, words)&&(identical(other.alignment, alignment) || other.alignment == alignment)&&(identical(other.alignSource, alignSource) || other.alignSource == alignSource)&&(identical(other.alignConfidence, alignConfidence) || other.alignConfidence == alignConfidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,indexText,displayNo,usAudio,ukAudio,durationMs,ukDurationMs,const DeepCollectionEquality().hash(sentences),const DeepCollectionEquality().hash(words),alignment,alignSource,alignConfidence);

@override
String toString() {
  return 'PackLesson(id: $id, title: $title, indexText: $indexText, displayNo: $displayNo, usAudio: $usAudio, ukAudio: $ukAudio, durationMs: $durationMs, ukDurationMs: $ukDurationMs, sentences: $sentences, words: $words, alignment: $alignment, alignSource: $alignSource, alignConfidence: $alignConfidence)';
}


}

/// @nodoc
abstract mixin class $PackLessonCopyWith<$Res>  {
  factory $PackLessonCopyWith(PackLesson value, $Res Function(PackLesson) _then) = _$PackLessonCopyWithImpl;
@useResult
$Res call({
 int id, String title, String indexText, String? displayNo, String usAudio, String? ukAudio, int durationMs, int? ukDurationMs, List<PackSentence> sentences, List<PackWord> words, PackAlignment? alignment, String? alignSource, double? alignConfidence
});




}
/// @nodoc
class _$PackLessonCopyWithImpl<$Res>
    implements $PackLessonCopyWith<$Res> {
  _$PackLessonCopyWithImpl(this._self, this._then);

  final PackLesson _self;
  final $Res Function(PackLesson) _then;

/// Create a copy of PackLesson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? indexText = null,Object? displayNo = freezed,Object? usAudio = null,Object? ukAudio = freezed,Object? durationMs = null,Object? ukDurationMs = freezed,Object? sentences = null,Object? words = null,Object? alignment = freezed,Object? alignSource = freezed,Object? alignConfidence = freezed,}) {
  return _then(PackLesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,indexText: null == indexText ? _self.indexText : indexText // ignore: cast_nullable_to_non_nullable
as String,displayNo: freezed == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String?,usAudio: null == usAudio ? _self.usAudio : usAudio // ignore: cast_nullable_to_non_nullable
as String,ukAudio: freezed == ukAudio ? _self.ukAudio : ukAudio // ignore: cast_nullable_to_non_nullable
as String?,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,ukDurationMs: freezed == ukDurationMs ? _self.ukDurationMs : ukDurationMs // ignore: cast_nullable_to_non_nullable
as int?,sentences: null == sentences ? _self.sentences : sentences // ignore: cast_nullable_to_non_nullable
as List<PackSentence>,words: null == words ? _self.words : words // ignore: cast_nullable_to_non_nullable
as List<PackWord>,alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as PackAlignment?,alignSource: freezed == alignSource ? _self.alignSource : alignSource // ignore: cast_nullable_to_non_nullable
as String?,alignConfidence: freezed == alignConfidence ? _self.alignConfidence : alignConfidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackLesson].
extension PackLessonPatterns on PackLesson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackLesson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackLesson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackLesson value)  $default,){
final _that = this;
switch (_that) {
case _PackLesson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackLesson value)?  $default,){
final _that = this;
switch (_that) {
case _PackLesson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String indexText,  String? displayNo,  String usAudio,  String? ukAudio,  int durationMs,  int? ukDurationMs,  List<PackSentence> sentences,  List<PackWord> words,  PackAlignment? alignment,  String? alignSource,  double? alignConfidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackLesson() when $default != null:
return $default(_that.id,_that.title,_that.indexText,_that.displayNo,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs,_that.sentences,_that.words,_that.alignment,_that.alignSource,_that.alignConfidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String indexText,  String? displayNo,  String usAudio,  String? ukAudio,  int durationMs,  int? ukDurationMs,  List<PackSentence> sentences,  List<PackWord> words,  PackAlignment? alignment,  String? alignSource,  double? alignConfidence)  $default,) {final _that = this;
switch (_that) {
case _PackLesson():
return $default(_that.id,_that.title,_that.indexText,_that.displayNo,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs,_that.sentences,_that.words,_that.alignment,_that.alignSource,_that.alignConfidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String indexText,  String? displayNo,  String usAudio,  String? ukAudio,  int durationMs,  int? ukDurationMs,  List<PackSentence> sentences,  List<PackWord> words,  PackAlignment? alignment,  String? alignSource,  double? alignConfidence)?  $default,) {final _that = this;
switch (_that) {
case _PackLesson() when $default != null:
return $default(_that.id,_that.title,_that.indexText,_that.displayNo,_that.usAudio,_that.ukAudio,_that.durationMs,_that.ukDurationMs,_that.sentences,_that.words,_that.alignment,_that.alignSource,_that.alignConfidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackLesson implements PackLesson {
  const _PackLesson({required this.id, this.title = '', this.indexText = '', this.displayNo, this.usAudio = '', this.ukAudio, this.durationMs = 0, this.ukDurationMs,  List<PackSentence> sentences = const <PackSentence>[],  List<PackWord> words = const <PackWord>[], this.alignment, this.alignSource, this.alignConfidence}): _sentences = sentences,_words = words;
  factory _PackLesson.fromJson(Map<String, dynamic> json) => _$PackLessonFromJson(json);

@override final  int id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String indexText;
@override final  String? displayNo;
@override@JsonKey() final  String usAudio;
@override final  String? ukAudio;
@override@JsonKey() final  int durationMs;
@override final  int? ukDurationMs;
 final  List<PackSentence> _sentences;
@override@JsonKey() List<PackSentence> get sentences {
  if (_sentences is EqualUnmodifiableListView) return _sentences;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sentences);
}

 final  List<PackWord> _words;
@override@JsonKey() List<PackWord> get words {
  if (_words is EqualUnmodifiableListView) return _words;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_words);
}

@override final  PackAlignment? alignment;
@override final  String? alignSource;
@override final  double? alignConfidence;

/// Create a copy of PackLesson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackLessonCopyWith<_PackLesson> get copyWith => __$PackLessonCopyWithImpl<_PackLesson>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackLessonToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackLesson&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.indexText, indexText) || other.indexText == indexText)&&(identical(other.displayNo, displayNo) || other.displayNo == displayNo)&&(identical(other.usAudio, usAudio) || other.usAudio == usAudio)&&(identical(other.ukAudio, ukAudio) || other.ukAudio == ukAudio)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.ukDurationMs, ukDurationMs) || other.ukDurationMs == ukDurationMs)&&const DeepCollectionEquality().equals(other._sentences, _sentences)&&const DeepCollectionEquality().equals(other._words, _words)&&(identical(other.alignment, alignment) || other.alignment == alignment)&&(identical(other.alignSource, alignSource) || other.alignSource == alignSource)&&(identical(other.alignConfidence, alignConfidence) || other.alignConfidence == alignConfidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,indexText,displayNo,usAudio,ukAudio,durationMs,ukDurationMs,const DeepCollectionEquality().hash(_sentences),const DeepCollectionEquality().hash(_words),alignment,alignSource,alignConfidence);

@override
String toString() {
  return 'PackLesson(id: $id, title: $title, indexText: $indexText, displayNo: $displayNo, usAudio: $usAudio, ukAudio: $ukAudio, durationMs: $durationMs, ukDurationMs: $ukDurationMs, sentences: $sentences, words: $words, alignment: $alignment, alignSource: $alignSource, alignConfidence: $alignConfidence)';
}


}

/// @nodoc
abstract mixin class _$PackLessonCopyWith<$Res> implements $PackLessonCopyWith<$Res> {
  factory _$PackLessonCopyWith(_PackLesson value, $Res Function(_PackLesson) _then) = __$PackLessonCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String indexText, String? displayNo, String usAudio, String? ukAudio, int durationMs, int? ukDurationMs, List<PackSentence> sentences, List<PackWord> words, PackAlignment? alignment, String? alignSource, double? alignConfidence
});




}
/// @nodoc
class __$PackLessonCopyWithImpl<$Res>
    implements _$PackLessonCopyWith<$Res> {
  __$PackLessonCopyWithImpl(this._self, this._then);

  final _PackLesson _self;
  final $Res Function(_PackLesson) _then;

/// Create a copy of PackLesson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? indexText = null,Object? displayNo = freezed,Object? usAudio = null,Object? ukAudio = freezed,Object? durationMs = null,Object? ukDurationMs = freezed,Object? sentences = null,Object? words = null,Object? alignment = freezed,Object? alignSource = freezed,Object? alignConfidence = freezed,}) {
  return _then(_PackLesson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,indexText: null == indexText ? _self.indexText : indexText // ignore: cast_nullable_to_non_nullable
as String,displayNo: freezed == displayNo ? _self.displayNo : displayNo // ignore: cast_nullable_to_non_nullable
as String?,usAudio: null == usAudio ? _self.usAudio : usAudio // ignore: cast_nullable_to_non_nullable
as String,ukAudio: freezed == ukAudio ? _self.ukAudio : ukAudio // ignore: cast_nullable_to_non_nullable
as String?,durationMs: null == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int,ukDurationMs: freezed == ukDurationMs ? _self.ukDurationMs : ukDurationMs // ignore: cast_nullable_to_non_nullable
as int?,sentences: null == sentences ? _self._sentences : sentences // ignore: cast_nullable_to_non_nullable
as List<PackSentence>,words: null == words ? _self._words : words // ignore: cast_nullable_to_non_nullable
as List<PackWord>,alignment: freezed == alignment ? _self.alignment : alignment // ignore: cast_nullable_to_non_nullable
as PackAlignment?,alignSource: freezed == alignSource ? _self.alignSource : alignSource // ignore: cast_nullable_to_non_nullable
as String?,alignConfidence: freezed == alignConfidence ? _self.alignConfidence : alignConfidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$PackSentence {

 int get seq; String get kind; String get en; String get cn; int get startMs; int get endMs; int? get ukStartMs; int? get ukEndMs; double? get alignConf; int? get lrcStartMs; int? get lrcEndMs;
/// Create a copy of PackSentence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackSentenceCopyWith<PackSentence> get copyWith => _$PackSentenceCopyWithImpl<PackSentence>(this as PackSentence, _$identity);

  /// Serializes this PackSentence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackSentence&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.en, en) || other.en == en)&&(identical(other.cn, cn) || other.cn == cn)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.ukStartMs, ukStartMs) || other.ukStartMs == ukStartMs)&&(identical(other.ukEndMs, ukEndMs) || other.ukEndMs == ukEndMs)&&(identical(other.alignConf, alignConf) || other.alignConf == alignConf)&&(identical(other.lrcStartMs, lrcStartMs) || other.lrcStartMs == lrcStartMs)&&(identical(other.lrcEndMs, lrcEndMs) || other.lrcEndMs == lrcEndMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,kind,en,cn,startMs,endMs,ukStartMs,ukEndMs,alignConf,lrcStartMs,lrcEndMs);

@override
String toString() {
  return 'PackSentence(seq: $seq, kind: $kind, en: $en, cn: $cn, startMs: $startMs, endMs: $endMs, ukStartMs: $ukStartMs, ukEndMs: $ukEndMs, alignConf: $alignConf, lrcStartMs: $lrcStartMs, lrcEndMs: $lrcEndMs)';
}


}

/// @nodoc
abstract mixin class $PackSentenceCopyWith<$Res>  {
  factory $PackSentenceCopyWith(PackSentence value, $Res Function(PackSentence) _then) = _$PackSentenceCopyWithImpl;
@useResult
$Res call({
 int seq, String kind, String en, String cn, int startMs, int endMs, int? ukStartMs, int? ukEndMs, double? alignConf, int? lrcStartMs, int? lrcEndMs
});




}
/// @nodoc
class _$PackSentenceCopyWithImpl<$Res>
    implements $PackSentenceCopyWith<$Res> {
  _$PackSentenceCopyWithImpl(this._self, this._then);

  final PackSentence _self;
  final $Res Function(PackSentence) _then;

/// Create a copy of PackSentence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seq = null,Object? kind = null,Object? en = null,Object? cn = null,Object? startMs = null,Object? endMs = null,Object? ukStartMs = freezed,Object? ukEndMs = freezed,Object? alignConf = freezed,Object? lrcStartMs = freezed,Object? lrcEndMs = freezed,}) {
  return _then(PackSentence(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,cn: null == cn ? _self.cn : cn // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,ukStartMs: freezed == ukStartMs ? _self.ukStartMs : ukStartMs // ignore: cast_nullable_to_non_nullable
as int?,ukEndMs: freezed == ukEndMs ? _self.ukEndMs : ukEndMs // ignore: cast_nullable_to_non_nullable
as int?,alignConf: freezed == alignConf ? _self.alignConf : alignConf // ignore: cast_nullable_to_non_nullable
as double?,lrcStartMs: freezed == lrcStartMs ? _self.lrcStartMs : lrcStartMs // ignore: cast_nullable_to_non_nullable
as int?,lrcEndMs: freezed == lrcEndMs ? _self.lrcEndMs : lrcEndMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackSentence].
extension PackSentencePatterns on PackSentence {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackSentence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackSentence() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackSentence value)  $default,){
final _that = this;
switch (_that) {
case _PackSentence():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackSentence value)?  $default,){
final _that = this;
switch (_that) {
case _PackSentence() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf,  int? lrcStartMs,  int? lrcEndMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackSentence() when $default != null:
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf,_that.lrcStartMs,_that.lrcEndMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf,  int? lrcStartMs,  int? lrcEndMs)  $default,) {final _that = this;
switch (_that) {
case _PackSentence():
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf,_that.lrcStartMs,_that.lrcEndMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int seq,  String kind,  String en,  String cn,  int startMs,  int endMs,  int? ukStartMs,  int? ukEndMs,  double? alignConf,  int? lrcStartMs,  int? lrcEndMs)?  $default,) {final _that = this;
switch (_that) {
case _PackSentence() when $default != null:
return $default(_that.seq,_that.kind,_that.en,_that.cn,_that.startMs,_that.endMs,_that.ukStartMs,_that.ukEndMs,_that.alignConf,_that.lrcStartMs,_that.lrcEndMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackSentence implements PackSentence {
  const _PackSentence({required this.seq, this.kind = 'sentence', this.en = '', this.cn = '', required this.startMs, required this.endMs, this.ukStartMs, this.ukEndMs, this.alignConf, this.lrcStartMs, this.lrcEndMs});
  factory _PackSentence.fromJson(Map<String, dynamic> json) => _$PackSentenceFromJson(json);

@override final  int seq;
@override@JsonKey() final  String kind;
@override@JsonKey() final  String en;
@override@JsonKey() final  String cn;
@override final  int startMs;
@override final  int endMs;
@override final  int? ukStartMs;
@override final  int? ukEndMs;
@override final  double? alignConf;
@override final  int? lrcStartMs;
@override final  int? lrcEndMs;

/// Create a copy of PackSentence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackSentenceCopyWith<_PackSentence> get copyWith => __$PackSentenceCopyWithImpl<_PackSentence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackSentenceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackSentence&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.en, en) || other.en == en)&&(identical(other.cn, cn) || other.cn == cn)&&(identical(other.startMs, startMs) || other.startMs == startMs)&&(identical(other.endMs, endMs) || other.endMs == endMs)&&(identical(other.ukStartMs, ukStartMs) || other.ukStartMs == ukStartMs)&&(identical(other.ukEndMs, ukEndMs) || other.ukEndMs == ukEndMs)&&(identical(other.alignConf, alignConf) || other.alignConf == alignConf)&&(identical(other.lrcStartMs, lrcStartMs) || other.lrcStartMs == lrcStartMs)&&(identical(other.lrcEndMs, lrcEndMs) || other.lrcEndMs == lrcEndMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,seq,kind,en,cn,startMs,endMs,ukStartMs,ukEndMs,alignConf,lrcStartMs,lrcEndMs);

@override
String toString() {
  return 'PackSentence(seq: $seq, kind: $kind, en: $en, cn: $cn, startMs: $startMs, endMs: $endMs, ukStartMs: $ukStartMs, ukEndMs: $ukEndMs, alignConf: $alignConf, lrcStartMs: $lrcStartMs, lrcEndMs: $lrcEndMs)';
}


}

/// @nodoc
abstract mixin class _$PackSentenceCopyWith<$Res> implements $PackSentenceCopyWith<$Res> {
  factory _$PackSentenceCopyWith(_PackSentence value, $Res Function(_PackSentence) _then) = __$PackSentenceCopyWithImpl;
@override @useResult
$Res call({
 int seq, String kind, String en, String cn, int startMs, int endMs, int? ukStartMs, int? ukEndMs, double? alignConf, int? lrcStartMs, int? lrcEndMs
});




}
/// @nodoc
class __$PackSentenceCopyWithImpl<$Res>
    implements _$PackSentenceCopyWith<$Res> {
  __$PackSentenceCopyWithImpl(this._self, this._then);

  final _PackSentence _self;
  final $Res Function(_PackSentence) _then;

/// Create a copy of PackSentence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seq = null,Object? kind = null,Object? en = null,Object? cn = null,Object? startMs = null,Object? endMs = null,Object? ukStartMs = freezed,Object? ukEndMs = freezed,Object? alignConf = freezed,Object? lrcStartMs = freezed,Object? lrcEndMs = freezed,}) {
  return _then(_PackSentence(
seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,cn: null == cn ? _self.cn : cn // ignore: cast_nullable_to_non_nullable
as String,startMs: null == startMs ? _self.startMs : startMs // ignore: cast_nullable_to_non_nullable
as int,endMs: null == endMs ? _self.endMs : endMs // ignore: cast_nullable_to_non_nullable
as int,ukStartMs: freezed == ukStartMs ? _self.ukStartMs : ukStartMs // ignore: cast_nullable_to_non_nullable
as int?,ukEndMs: freezed == ukEndMs ? _self.ukEndMs : ukEndMs // ignore: cast_nullable_to_non_nullable
as int?,alignConf: freezed == alignConf ? _self.alignConf : alignConf // ignore: cast_nullable_to_non_nullable
as double?,lrcStartMs: freezed == lrcStartMs ? _self.lrcStartMs : lrcStartMs // ignore: cast_nullable_to_non_nullable
as int?,lrcEndMs: freezed == lrcEndMs ? _self.lrcEndMs : lrcEndMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PackWord {

 String get word; String? get lemma; String? get pos; String? get phoneticUk; String? get phoneticUs; String get meaningCn; String? get cefr; List<String> get tags; List<String> get forms; String? get exampleEn; String? get exampleCn; int? get exampleRefSeq;
/// Create a copy of PackWord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackWordCopyWith<PackWord> get copyWith => _$PackWordCopyWithImpl<PackWord>(this as PackWord, _$identity);

  /// Serializes this PackWord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackWord&&(identical(other.word, word) || other.word == word)&&(identical(other.lemma, lemma) || other.lemma == lemma)&&(identical(other.pos, pos) || other.pos == pos)&&(identical(other.phoneticUk, phoneticUk) || other.phoneticUk == phoneticUk)&&(identical(other.phoneticUs, phoneticUs) || other.phoneticUs == phoneticUs)&&(identical(other.meaningCn, meaningCn) || other.meaningCn == meaningCn)&&(identical(other.cefr, cefr) || other.cefr == cefr)&&const DeepCollectionEquality().equals(other.tags, tags)&&const DeepCollectionEquality().equals(other.forms, forms)&&(identical(other.exampleEn, exampleEn) || other.exampleEn == exampleEn)&&(identical(other.exampleCn, exampleCn) || other.exampleCn == exampleCn)&&(identical(other.exampleRefSeq, exampleRefSeq) || other.exampleRefSeq == exampleRefSeq));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,word,lemma,pos,phoneticUk,phoneticUs,meaningCn,cefr,const DeepCollectionEquality().hash(tags),const DeepCollectionEquality().hash(forms),exampleEn,exampleCn,exampleRefSeq);

@override
String toString() {
  return 'PackWord(word: $word, lemma: $lemma, pos: $pos, phoneticUk: $phoneticUk, phoneticUs: $phoneticUs, meaningCn: $meaningCn, cefr: $cefr, tags: $tags, forms: $forms, exampleEn: $exampleEn, exampleCn: $exampleCn, exampleRefSeq: $exampleRefSeq)';
}


}

/// @nodoc
abstract mixin class $PackWordCopyWith<$Res>  {
  factory $PackWordCopyWith(PackWord value, $Res Function(PackWord) _then) = _$PackWordCopyWithImpl;
@useResult
$Res call({
 String word, String? lemma, String? pos, String? phoneticUk, String? phoneticUs, String meaningCn, String? cefr, List<String> tags, List<String> forms, String? exampleEn, String? exampleCn, int? exampleRefSeq
});




}
/// @nodoc
class _$PackWordCopyWithImpl<$Res>
    implements $PackWordCopyWith<$Res> {
  _$PackWordCopyWithImpl(this._self, this._then);

  final PackWord _self;
  final $Res Function(PackWord) _then;

/// Create a copy of PackWord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? word = null,Object? lemma = freezed,Object? pos = freezed,Object? phoneticUk = freezed,Object? phoneticUs = freezed,Object? meaningCn = null,Object? cefr = freezed,Object? tags = null,Object? forms = null,Object? exampleEn = freezed,Object? exampleCn = freezed,Object? exampleRefSeq = freezed,}) {
  return _then(PackWord(
word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,lemma: freezed == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String?,pos: freezed == pos ? _self.pos : pos // ignore: cast_nullable_to_non_nullable
as String?,phoneticUk: freezed == phoneticUk ? _self.phoneticUk : phoneticUk // ignore: cast_nullable_to_non_nullable
as String?,phoneticUs: freezed == phoneticUs ? _self.phoneticUs : phoneticUs // ignore: cast_nullable_to_non_nullable
as String?,meaningCn: null == meaningCn ? _self.meaningCn : meaningCn // ignore: cast_nullable_to_non_nullable
as String,cefr: freezed == cefr ? _self.cefr : cefr // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,forms: null == forms ? _self.forms : forms // ignore: cast_nullable_to_non_nullable
as List<String>,exampleEn: freezed == exampleEn ? _self.exampleEn : exampleEn // ignore: cast_nullable_to_non_nullable
as String?,exampleCn: freezed == exampleCn ? _self.exampleCn : exampleCn // ignore: cast_nullable_to_non_nullable
as String?,exampleRefSeq: freezed == exampleRefSeq ? _self.exampleRefSeq : exampleRefSeq // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackWord].
extension PackWordPatterns on PackWord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackWord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackWord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackWord value)  $default,){
final _that = this;
switch (_that) {
case _PackWord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackWord value)?  $default,){
final _that = this;
switch (_that) {
case _PackWord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String word,  String? lemma,  String? pos,  String? phoneticUk,  String? phoneticUs,  String meaningCn,  String? cefr,  List<String> tags,  List<String> forms,  String? exampleEn,  String? exampleCn,  int? exampleRefSeq)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackWord() when $default != null:
return $default(_that.word,_that.lemma,_that.pos,_that.phoneticUk,_that.phoneticUs,_that.meaningCn,_that.cefr,_that.tags,_that.forms,_that.exampleEn,_that.exampleCn,_that.exampleRefSeq);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String word,  String? lemma,  String? pos,  String? phoneticUk,  String? phoneticUs,  String meaningCn,  String? cefr,  List<String> tags,  List<String> forms,  String? exampleEn,  String? exampleCn,  int? exampleRefSeq)  $default,) {final _that = this;
switch (_that) {
case _PackWord():
return $default(_that.word,_that.lemma,_that.pos,_that.phoneticUk,_that.phoneticUs,_that.meaningCn,_that.cefr,_that.tags,_that.forms,_that.exampleEn,_that.exampleCn,_that.exampleRefSeq);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String word,  String? lemma,  String? pos,  String? phoneticUk,  String? phoneticUs,  String meaningCn,  String? cefr,  List<String> tags,  List<String> forms,  String? exampleEn,  String? exampleCn,  int? exampleRefSeq)?  $default,) {final _that = this;
switch (_that) {
case _PackWord() when $default != null:
return $default(_that.word,_that.lemma,_that.pos,_that.phoneticUk,_that.phoneticUs,_that.meaningCn,_that.cefr,_that.tags,_that.forms,_that.exampleEn,_that.exampleCn,_that.exampleRefSeq);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackWord implements PackWord {
  const _PackWord({required this.word, this.lemma, this.pos, this.phoneticUk, this.phoneticUs, this.meaningCn = '', this.cefr,  List<String> tags = const <String>[],  List<String> forms = const <String>[], this.exampleEn, this.exampleCn, this.exampleRefSeq}): _tags = tags,_forms = forms;
  factory _PackWord.fromJson(Map<String, dynamic> json) => _$PackWordFromJson(json);

@override final  String word;
@override final  String? lemma;
@override final  String? pos;
@override final  String? phoneticUk;
@override final  String? phoneticUs;
@override@JsonKey() final  String meaningCn;
@override final  String? cefr;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<String> _forms;
@override@JsonKey() List<String> get forms {
  if (_forms is EqualUnmodifiableListView) return _forms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_forms);
}

@override final  String? exampleEn;
@override final  String? exampleCn;
@override final  int? exampleRefSeq;

/// Create a copy of PackWord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackWordCopyWith<_PackWord> get copyWith => __$PackWordCopyWithImpl<_PackWord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackWordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackWord&&(identical(other.word, word) || other.word == word)&&(identical(other.lemma, lemma) || other.lemma == lemma)&&(identical(other.pos, pos) || other.pos == pos)&&(identical(other.phoneticUk, phoneticUk) || other.phoneticUk == phoneticUk)&&(identical(other.phoneticUs, phoneticUs) || other.phoneticUs == phoneticUs)&&(identical(other.meaningCn, meaningCn) || other.meaningCn == meaningCn)&&(identical(other.cefr, cefr) || other.cefr == cefr)&&const DeepCollectionEquality().equals(other._tags, _tags)&&const DeepCollectionEquality().equals(other._forms, _forms)&&(identical(other.exampleEn, exampleEn) || other.exampleEn == exampleEn)&&(identical(other.exampleCn, exampleCn) || other.exampleCn == exampleCn)&&(identical(other.exampleRefSeq, exampleRefSeq) || other.exampleRefSeq == exampleRefSeq));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,word,lemma,pos,phoneticUk,phoneticUs,meaningCn,cefr,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_forms),exampleEn,exampleCn,exampleRefSeq);

@override
String toString() {
  return 'PackWord(word: $word, lemma: $lemma, pos: $pos, phoneticUk: $phoneticUk, phoneticUs: $phoneticUs, meaningCn: $meaningCn, cefr: $cefr, tags: $tags, forms: $forms, exampleEn: $exampleEn, exampleCn: $exampleCn, exampleRefSeq: $exampleRefSeq)';
}


}

/// @nodoc
abstract mixin class _$PackWordCopyWith<$Res> implements $PackWordCopyWith<$Res> {
  factory _$PackWordCopyWith(_PackWord value, $Res Function(_PackWord) _then) = __$PackWordCopyWithImpl;
@override @useResult
$Res call({
 String word, String? lemma, String? pos, String? phoneticUk, String? phoneticUs, String meaningCn, String? cefr, List<String> tags, List<String> forms, String? exampleEn, String? exampleCn, int? exampleRefSeq
});




}
/// @nodoc
class __$PackWordCopyWithImpl<$Res>
    implements _$PackWordCopyWith<$Res> {
  __$PackWordCopyWithImpl(this._self, this._then);

  final _PackWord _self;
  final $Res Function(_PackWord) _then;

/// Create a copy of PackWord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? word = null,Object? lemma = freezed,Object? pos = freezed,Object? phoneticUk = freezed,Object? phoneticUs = freezed,Object? meaningCn = null,Object? cefr = freezed,Object? tags = null,Object? forms = null,Object? exampleEn = freezed,Object? exampleCn = freezed,Object? exampleRefSeq = freezed,}) {
  return _then(_PackWord(
word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,lemma: freezed == lemma ? _self.lemma : lemma // ignore: cast_nullable_to_non_nullable
as String?,pos: freezed == pos ? _self.pos : pos // ignore: cast_nullable_to_non_nullable
as String?,phoneticUk: freezed == phoneticUk ? _self.phoneticUk : phoneticUk // ignore: cast_nullable_to_non_nullable
as String?,phoneticUs: freezed == phoneticUs ? _self.phoneticUs : phoneticUs // ignore: cast_nullable_to_non_nullable
as String?,meaningCn: null == meaningCn ? _self.meaningCn : meaningCn // ignore: cast_nullable_to_non_nullable
as String,cefr: freezed == cefr ? _self.cefr : cefr // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,forms: null == forms ? _self._forms : forms // ignore: cast_nullable_to_non_nullable
as List<String>,exampleEn: freezed == exampleEn ? _self.exampleEn : exampleEn // ignore: cast_nullable_to_non_nullable
as String?,exampleCn: freezed == exampleCn ? _self.exampleCn : exampleCn // ignore: cast_nullable_to_non_nullable
as String?,exampleRefSeq: freezed == exampleRefSeq ? _self.exampleRefSeq : exampleRefSeq // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
