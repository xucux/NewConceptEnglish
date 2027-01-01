// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalLessonsMeta = const VerificationMeta(
    'totalLessons',
  );
  @override
  late final GeneratedColumn<int> totalLessons = GeneratedColumn<int>(
    'total_lessons',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packVersionMeta = const VerificationMeta(
    'packVersion',
  );
  @override
  late final GeneratedColumn<String> packVersion = GeneratedColumn<String>(
    'pack_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voicesJsonMeta = const VerificationMeta(
    'voicesJson',
  );
  @override
  late final GeneratedColumn<String> voicesJson = GeneratedColumn<String>(
    'voices_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('["us","uk"]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    name,
    subtitle,
    totalLessons,
    coverUrl,
    coverPath,
    packVersion,
    voicesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitleMeta);
    }
    if (data.containsKey('total_lessons')) {
      context.handle(
        _totalLessonsMeta,
        totalLessons.isAcceptableOrUnknown(
          data['total_lessons']!,
          _totalLessonsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalLessonsMeta);
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('pack_version')) {
      context.handle(
        _packVersionMeta,
        packVersion.isAcceptableOrUnknown(
          data['pack_version']!,
          _packVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packVersionMeta);
    }
    if (data.containsKey('voices_json')) {
      context.handle(
        _voicesJsonMeta,
        voicesJson.isAcceptableOrUnknown(data['voices_json']!, _voicesJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      totalLessons: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_lessons'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      packVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_version'],
      )!,
      voicesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voices_json'],
      )!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final int bookId;
  final String name;
  final String subtitle;
  final int totalLessons;
  final String? coverUrl;

  /// 随资源包导入的本地封面绝对路径（dataVersion ≥ 6；为空时回退 coverUrl / 渐变占位）。
  final String? coverPath;
  final String packVersion;
  final String voicesJson;
  const Book({
    required this.bookId,
    required this.name,
    required this.subtitle,
    required this.totalLessons,
    this.coverUrl,
    this.coverPath,
    required this.packVersion,
    required this.voicesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['name'] = Variable<String>(name);
    map['subtitle'] = Variable<String>(subtitle);
    map['total_lessons'] = Variable<int>(totalLessons);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    map['pack_version'] = Variable<String>(packVersion);
    map['voices_json'] = Variable<String>(voicesJson);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      bookId: Value(bookId),
      name: Value(name),
      subtitle: Value(subtitle),
      totalLessons: Value(totalLessons),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      packVersion: Value(packVersion),
      voicesJson: Value(voicesJson),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      bookId: serializer.fromJson<int>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      totalLessons: serializer.fromJson<int>(json['totalLessons']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      packVersion: serializer.fromJson<String>(json['packVersion']),
      voicesJson: serializer.fromJson<String>(json['voicesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'name': serializer.toJson<String>(name),
      'subtitle': serializer.toJson<String>(subtitle),
      'totalLessons': serializer.toJson<int>(totalLessons),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'coverPath': serializer.toJson<String?>(coverPath),
      'packVersion': serializer.toJson<String>(packVersion),
      'voicesJson': serializer.toJson<String>(voicesJson),
    };
  }

  Book copyWith({
    int? bookId,
    String? name,
    String? subtitle,
    int? totalLessons,
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    String? packVersion,
    String? voicesJson,
  }) => Book(
    bookId: bookId ?? this.bookId,
    name: name ?? this.name,
    subtitle: subtitle ?? this.subtitle,
    totalLessons: totalLessons ?? this.totalLessons,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    packVersion: packVersion ?? this.packVersion,
    voicesJson: voicesJson ?? this.voicesJson,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      totalLessons: data.totalLessons.present
          ? data.totalLessons.value
          : this.totalLessons,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      packVersion: data.packVersion.present
          ? data.packVersion.value
          : this.packVersion,
      voicesJson: data.voicesJson.present
          ? data.voicesJson.value
          : this.voicesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('subtitle: $subtitle, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('coverPath: $coverPath, ')
          ..write('packVersion: $packVersion, ')
          ..write('voicesJson: $voicesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    name,
    subtitle,
    totalLessons,
    coverUrl,
    coverPath,
    packVersion,
    voicesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.subtitle == this.subtitle &&
          other.totalLessons == this.totalLessons &&
          other.coverUrl == this.coverUrl &&
          other.coverPath == this.coverPath &&
          other.packVersion == this.packVersion &&
          other.voicesJson == this.voicesJson);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> bookId;
  final Value<String> name;
  final Value<String> subtitle;
  final Value<int> totalLessons;
  final Value<String?> coverUrl;
  final Value<String?> coverPath;
  final Value<String> packVersion;
  final Value<String> voicesJson;
  const BooksCompanion({
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.totalLessons = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.voicesJson = const Value.absent(),
  });
  BooksCompanion.insert({
    this.bookId = const Value.absent(),
    required String name,
    required String subtitle,
    required int totalLessons,
    this.coverUrl = const Value.absent(),
    this.coverPath = const Value.absent(),
    required String packVersion,
    this.voicesJson = const Value.absent(),
  }) : name = Value(name),
       subtitle = Value(subtitle),
       totalLessons = Value(totalLessons),
       packVersion = Value(packVersion);
  static Insertable<Book> custom({
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? subtitle,
    Expression<int>? totalLessons,
    Expression<String>? coverUrl,
    Expression<String>? coverPath,
    Expression<String>? packVersion,
    Expression<String>? voicesJson,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (subtitle != null) 'subtitle': subtitle,
      if (totalLessons != null) 'total_lessons': totalLessons,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (coverPath != null) 'cover_path': coverPath,
      if (packVersion != null) 'pack_version': packVersion,
      if (voicesJson != null) 'voices_json': voicesJson,
    });
  }

  BooksCompanion copyWith({
    Value<int>? bookId,
    Value<String>? name,
    Value<String>? subtitle,
    Value<int>? totalLessons,
    Value<String?>? coverUrl,
    Value<String?>? coverPath,
    Value<String>? packVersion,
    Value<String>? voicesJson,
  }) {
    return BooksCompanion(
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      totalLessons: totalLessons ?? this.totalLessons,
      coverUrl: coverUrl ?? this.coverUrl,
      coverPath: coverPath ?? this.coverPath,
      packVersion: packVersion ?? this.packVersion,
      voicesJson: voicesJson ?? this.voicesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (totalLessons.present) {
      map['total_lessons'] = Variable<int>(totalLessons.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (packVersion.present) {
      map['pack_version'] = Variable<String>(packVersion.value);
    }
    if (voicesJson.present) {
      map['voices_json'] = Variable<String>(voicesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('subtitle: $subtitle, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('coverPath: $coverPath, ')
          ..write('packVersion: $packVersion, ')
          ..write('voicesJson: $voicesJson')
          ..write(')'))
        .toString();
  }
}

class $LessonsTable extends Lessons with TableInfo<$LessonsTable, Lesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _indexTextMeta = const VerificationMeta(
    'indexText',
  );
  @override
  late final GeneratedColumn<String> indexText = GeneratedColumn<String>(
    'index_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNoMeta = const VerificationMeta(
    'displayNo',
  );
  @override
  late final GeneratedColumn<String> displayNo = GeneratedColumn<String>(
    'display_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usAudioMeta = const VerificationMeta(
    'usAudio',
  );
  @override
  late final GeneratedColumn<String> usAudio = GeneratedColumn<String>(
    'us_audio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ukAudioMeta = const VerificationMeta(
    'ukAudio',
  );
  @override
  late final GeneratedColumn<String> ukAudio = GeneratedColumn<String>(
    'uk_audio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentenceCountMeta = const VerificationMeta(
    'sentenceCount',
  );
  @override
  late final GeneratedColumn<int> sentenceCount = GeneratedColumn<int>(
    'sentence_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _alignSourceMeta = const VerificationMeta(
    'alignSource',
  );
  @override
  late final GeneratedColumn<String> alignSource = GeneratedColumn<String>(
    'align_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alignConfidenceMeta = const VerificationMeta(
    'alignConfidence',
  );
  @override
  late final GeneratedColumn<double> alignConfidence = GeneratedColumn<double>(
    'align_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ukDurationMsMeta = const VerificationMeta(
    'ukDurationMs',
  );
  @override
  late final GeneratedColumn<int> ukDurationMs = GeneratedColumn<int>(
    'uk_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    id,
    title,
    indexText,
    displayNo,
    usAudio,
    ukAudio,
    sentenceCount,
    wordCount,
    alignSource,
    alignConfidence,
    durationMs,
    ukDurationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lesson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('index_text')) {
      context.handle(
        _indexTextMeta,
        indexText.isAcceptableOrUnknown(data['index_text']!, _indexTextMeta),
      );
    } else if (isInserting) {
      context.missing(_indexTextMeta);
    }
    if (data.containsKey('display_no')) {
      context.handle(
        _displayNoMeta,
        displayNo.isAcceptableOrUnknown(data['display_no']!, _displayNoMeta),
      );
    }
    if (data.containsKey('us_audio')) {
      context.handle(
        _usAudioMeta,
        usAudio.isAcceptableOrUnknown(data['us_audio']!, _usAudioMeta),
      );
    } else if (isInserting) {
      context.missing(_usAudioMeta);
    }
    if (data.containsKey('uk_audio')) {
      context.handle(
        _ukAudioMeta,
        ukAudio.isAcceptableOrUnknown(data['uk_audio']!, _ukAudioMeta),
      );
    }
    if (data.containsKey('sentence_count')) {
      context.handle(
        _sentenceCountMeta,
        sentenceCount.isAcceptableOrUnknown(
          data['sentence_count']!,
          _sentenceCountMeta,
        ),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('align_source')) {
      context.handle(
        _alignSourceMeta,
        alignSource.isAcceptableOrUnknown(
          data['align_source']!,
          _alignSourceMeta,
        ),
      );
    }
    if (data.containsKey('align_confidence')) {
      context.handle(
        _alignConfidenceMeta,
        alignConfidence.isAcceptableOrUnknown(
          data['align_confidence']!,
          _alignConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('uk_duration_ms')) {
      context.handle(
        _ukDurationMsMeta,
        ukDurationMs.isAcceptableOrUnknown(
          data['uk_duration_ms']!,
          _ukDurationMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, id};
  @override
  Lesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lesson(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      indexText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}index_text'],
      )!,
      displayNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_no'],
      ),
      usAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}us_audio'],
      )!,
      ukAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uk_audio'],
      ),
      sentenceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sentence_count'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      alignSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}align_source'],
      ),
      alignConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}align_confidence'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      ukDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uk_duration_ms'],
      ),
    );
  }

  @override
  $LessonsTable createAlias(String alias) {
    return $LessonsTable(attachedDatabase, alias);
  }
}

class Lesson extends DataClass implements Insertable<Lesson> {
  final int bookId;
  final int id;
  final String title;
  final String indexText;
  final String? displayNo;
  final String usAudio;
  final String? ukAudio;
  final int sentenceCount;
  final int wordCount;
  final String? alignSource;
  final double? alignConfidence;
  final int durationMs;
  final int? ukDurationMs;
  const Lesson({
    required this.bookId,
    required this.id,
    required this.title,
    required this.indexText,
    this.displayNo,
    required this.usAudio,
    this.ukAudio,
    required this.sentenceCount,
    required this.wordCount,
    this.alignSource,
    this.alignConfidence,
    required this.durationMs,
    this.ukDurationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['index_text'] = Variable<String>(indexText);
    if (!nullToAbsent || displayNo != null) {
      map['display_no'] = Variable<String>(displayNo);
    }
    map['us_audio'] = Variable<String>(usAudio);
    if (!nullToAbsent || ukAudio != null) {
      map['uk_audio'] = Variable<String>(ukAudio);
    }
    map['sentence_count'] = Variable<int>(sentenceCount);
    map['word_count'] = Variable<int>(wordCount);
    if (!nullToAbsent || alignSource != null) {
      map['align_source'] = Variable<String>(alignSource);
    }
    if (!nullToAbsent || alignConfidence != null) {
      map['align_confidence'] = Variable<double>(alignConfidence);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || ukDurationMs != null) {
      map['uk_duration_ms'] = Variable<int>(ukDurationMs);
    }
    return map;
  }

  LessonsCompanion toCompanion(bool nullToAbsent) {
    return LessonsCompanion(
      bookId: Value(bookId),
      id: Value(id),
      title: Value(title),
      indexText: Value(indexText),
      displayNo: displayNo == null && nullToAbsent
          ? const Value.absent()
          : Value(displayNo),
      usAudio: Value(usAudio),
      ukAudio: ukAudio == null && nullToAbsent
          ? const Value.absent()
          : Value(ukAudio),
      sentenceCount: Value(sentenceCount),
      wordCount: Value(wordCount),
      alignSource: alignSource == null && nullToAbsent
          ? const Value.absent()
          : Value(alignSource),
      alignConfidence: alignConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(alignConfidence),
      durationMs: Value(durationMs),
      ukDurationMs: ukDurationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(ukDurationMs),
    );
  }

  factory Lesson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lesson(
      bookId: serializer.fromJson<int>(json['bookId']),
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      indexText: serializer.fromJson<String>(json['indexText']),
      displayNo: serializer.fromJson<String?>(json['displayNo']),
      usAudio: serializer.fromJson<String>(json['usAudio']),
      ukAudio: serializer.fromJson<String?>(json['ukAudio']),
      sentenceCount: serializer.fromJson<int>(json['sentenceCount']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      alignSource: serializer.fromJson<String?>(json['alignSource']),
      alignConfidence: serializer.fromJson<double?>(json['alignConfidence']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      ukDurationMs: serializer.fromJson<int?>(json['ukDurationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'indexText': serializer.toJson<String>(indexText),
      'displayNo': serializer.toJson<String?>(displayNo),
      'usAudio': serializer.toJson<String>(usAudio),
      'ukAudio': serializer.toJson<String?>(ukAudio),
      'sentenceCount': serializer.toJson<int>(sentenceCount),
      'wordCount': serializer.toJson<int>(wordCount),
      'alignSource': serializer.toJson<String?>(alignSource),
      'alignConfidence': serializer.toJson<double?>(alignConfidence),
      'durationMs': serializer.toJson<int>(durationMs),
      'ukDurationMs': serializer.toJson<int?>(ukDurationMs),
    };
  }

  Lesson copyWith({
    int? bookId,
    int? id,
    String? title,
    String? indexText,
    Value<String?> displayNo = const Value.absent(),
    String? usAudio,
    Value<String?> ukAudio = const Value.absent(),
    int? sentenceCount,
    int? wordCount,
    Value<String?> alignSource = const Value.absent(),
    Value<double?> alignConfidence = const Value.absent(),
    int? durationMs,
    Value<int?> ukDurationMs = const Value.absent(),
  }) => Lesson(
    bookId: bookId ?? this.bookId,
    id: id ?? this.id,
    title: title ?? this.title,
    indexText: indexText ?? this.indexText,
    displayNo: displayNo.present ? displayNo.value : this.displayNo,
    usAudio: usAudio ?? this.usAudio,
    ukAudio: ukAudio.present ? ukAudio.value : this.ukAudio,
    sentenceCount: sentenceCount ?? this.sentenceCount,
    wordCount: wordCount ?? this.wordCount,
    alignSource: alignSource.present ? alignSource.value : this.alignSource,
    alignConfidence: alignConfidence.present
        ? alignConfidence.value
        : this.alignConfidence,
    durationMs: durationMs ?? this.durationMs,
    ukDurationMs: ukDurationMs.present ? ukDurationMs.value : this.ukDurationMs,
  );
  Lesson copyWithCompanion(LessonsCompanion data) {
    return Lesson(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      indexText: data.indexText.present ? data.indexText.value : this.indexText,
      displayNo: data.displayNo.present ? data.displayNo.value : this.displayNo,
      usAudio: data.usAudio.present ? data.usAudio.value : this.usAudio,
      ukAudio: data.ukAudio.present ? data.ukAudio.value : this.ukAudio,
      sentenceCount: data.sentenceCount.present
          ? data.sentenceCount.value
          : this.sentenceCount,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      alignSource: data.alignSource.present
          ? data.alignSource.value
          : this.alignSource,
      alignConfidence: data.alignConfidence.present
          ? data.alignConfidence.value
          : this.alignConfidence,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      ukDurationMs: data.ukDurationMs.present
          ? data.ukDurationMs.value
          : this.ukDurationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lesson(')
          ..write('bookId: $bookId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('indexText: $indexText, ')
          ..write('displayNo: $displayNo, ')
          ..write('usAudio: $usAudio, ')
          ..write('ukAudio: $ukAudio, ')
          ..write('sentenceCount: $sentenceCount, ')
          ..write('wordCount: $wordCount, ')
          ..write('alignSource: $alignSource, ')
          ..write('alignConfidence: $alignConfidence, ')
          ..write('durationMs: $durationMs, ')
          ..write('ukDurationMs: $ukDurationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    id,
    title,
    indexText,
    displayNo,
    usAudio,
    ukAudio,
    sentenceCount,
    wordCount,
    alignSource,
    alignConfidence,
    durationMs,
    ukDurationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lesson &&
          other.bookId == this.bookId &&
          other.id == this.id &&
          other.title == this.title &&
          other.indexText == this.indexText &&
          other.displayNo == this.displayNo &&
          other.usAudio == this.usAudio &&
          other.ukAudio == this.ukAudio &&
          other.sentenceCount == this.sentenceCount &&
          other.wordCount == this.wordCount &&
          other.alignSource == this.alignSource &&
          other.alignConfidence == this.alignConfidence &&
          other.durationMs == this.durationMs &&
          other.ukDurationMs == this.ukDurationMs);
}

class LessonsCompanion extends UpdateCompanion<Lesson> {
  final Value<int> bookId;
  final Value<int> id;
  final Value<String> title;
  final Value<String> indexText;
  final Value<String?> displayNo;
  final Value<String> usAudio;
  final Value<String?> ukAudio;
  final Value<int> sentenceCount;
  final Value<int> wordCount;
  final Value<String?> alignSource;
  final Value<double?> alignConfidence;
  final Value<int> durationMs;
  final Value<int?> ukDurationMs;
  final Value<int> rowid;
  const LessonsCompanion({
    this.bookId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.indexText = const Value.absent(),
    this.displayNo = const Value.absent(),
    this.usAudio = const Value.absent(),
    this.ukAudio = const Value.absent(),
    this.sentenceCount = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.alignSource = const Value.absent(),
    this.alignConfidence = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.ukDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonsCompanion.insert({
    required int bookId,
    required int id,
    required String title,
    required String indexText,
    this.displayNo = const Value.absent(),
    required String usAudio,
    this.ukAudio = const Value.absent(),
    this.sentenceCount = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.alignSource = const Value.absent(),
    this.alignConfidence = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.ukDurationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       id = Value(id),
       title = Value(title),
       indexText = Value(indexText),
       usAudio = Value(usAudio);
  static Insertable<Lesson> custom({
    Expression<int>? bookId,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? indexText,
    Expression<String>? displayNo,
    Expression<String>? usAudio,
    Expression<String>? ukAudio,
    Expression<int>? sentenceCount,
    Expression<int>? wordCount,
    Expression<String>? alignSource,
    Expression<double>? alignConfidence,
    Expression<int>? durationMs,
    Expression<int>? ukDurationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (indexText != null) 'index_text': indexText,
      if (displayNo != null) 'display_no': displayNo,
      if (usAudio != null) 'us_audio': usAudio,
      if (ukAudio != null) 'uk_audio': ukAudio,
      if (sentenceCount != null) 'sentence_count': sentenceCount,
      if (wordCount != null) 'word_count': wordCount,
      if (alignSource != null) 'align_source': alignSource,
      if (alignConfidence != null) 'align_confidence': alignConfidence,
      if (durationMs != null) 'duration_ms': durationMs,
      if (ukDurationMs != null) 'uk_duration_ms': ukDurationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonsCompanion copyWith({
    Value<int>? bookId,
    Value<int>? id,
    Value<String>? title,
    Value<String>? indexText,
    Value<String?>? displayNo,
    Value<String>? usAudio,
    Value<String?>? ukAudio,
    Value<int>? sentenceCount,
    Value<int>? wordCount,
    Value<String?>? alignSource,
    Value<double?>? alignConfidence,
    Value<int>? durationMs,
    Value<int?>? ukDurationMs,
    Value<int>? rowid,
  }) {
    return LessonsCompanion(
      bookId: bookId ?? this.bookId,
      id: id ?? this.id,
      title: title ?? this.title,
      indexText: indexText ?? this.indexText,
      displayNo: displayNo ?? this.displayNo,
      usAudio: usAudio ?? this.usAudio,
      ukAudio: ukAudio ?? this.ukAudio,
      sentenceCount: sentenceCount ?? this.sentenceCount,
      wordCount: wordCount ?? this.wordCount,
      alignSource: alignSource ?? this.alignSource,
      alignConfidence: alignConfidence ?? this.alignConfidence,
      durationMs: durationMs ?? this.durationMs,
      ukDurationMs: ukDurationMs ?? this.ukDurationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (indexText.present) {
      map['index_text'] = Variable<String>(indexText.value);
    }
    if (displayNo.present) {
      map['display_no'] = Variable<String>(displayNo.value);
    }
    if (usAudio.present) {
      map['us_audio'] = Variable<String>(usAudio.value);
    }
    if (ukAudio.present) {
      map['uk_audio'] = Variable<String>(ukAudio.value);
    }
    if (sentenceCount.present) {
      map['sentence_count'] = Variable<int>(sentenceCount.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (alignSource.present) {
      map['align_source'] = Variable<String>(alignSource.value);
    }
    if (alignConfidence.present) {
      map['align_confidence'] = Variable<double>(alignConfidence.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (ukDurationMs.present) {
      map['uk_duration_ms'] = Variable<int>(ukDurationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('indexText: $indexText, ')
          ..write('displayNo: $displayNo, ')
          ..write('usAudio: $usAudio, ')
          ..write('ukAudio: $ukAudio, ')
          ..write('sentenceCount: $sentenceCount, ')
          ..write('wordCount: $wordCount, ')
          ..write('alignSource: $alignSource, ')
          ..write('alignConfidence: $alignConfidence, ')
          ..write('durationMs: $durationMs, ')
          ..write('ukDurationMs: $ukDurationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SentencesTable extends Sentences
    with TableInfo<$SentencesTable, Sentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sentence'),
  );
  static const VerificationMeta _enMeta = const VerificationMeta('en');
  @override
  late final GeneratedColumn<String> en = GeneratedColumn<String>(
    'en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cnMeta = const VerificationMeta('cn');
  @override
  late final GeneratedColumn<String> cn = GeneratedColumn<String>(
    'cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ukStartMsMeta = const VerificationMeta(
    'ukStartMs',
  );
  @override
  late final GeneratedColumn<int> ukStartMs = GeneratedColumn<int>(
    'uk_start_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ukEndMsMeta = const VerificationMeta(
    'ukEndMs',
  );
  @override
  late final GeneratedColumn<int> ukEndMs = GeneratedColumn<int>(
    'uk_end_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alignConfMeta = const VerificationMeta(
    'alignConf',
  );
  @override
  late final GeneratedColumn<double> alignConf = GeneratedColumn<double>(
    'align_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lrcStartMsMeta = const VerificationMeta(
    'lrcStartMs',
  );
  @override
  late final GeneratedColumn<int> lrcStartMs = GeneratedColumn<int>(
    'lrc_start_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lrcEndMsMeta = const VerificationMeta(
    'lrcEndMs',
  );
  @override
  late final GeneratedColumn<int> lrcEndMs = GeneratedColumn<int>(
    'lrc_end_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    lessonId,
    seq,
    kind,
    en,
    cn,
    startMs,
    endMs,
    ukStartMs,
    ukEndMs,
    alignConf,
    lrcStartMs,
    lrcEndMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sentences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sentence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('en')) {
      context.handle(_enMeta, en.isAcceptableOrUnknown(data['en']!, _enMeta));
    } else if (isInserting) {
      context.missing(_enMeta);
    }
    if (data.containsKey('cn')) {
      context.handle(_cnMeta, cn.isAcceptableOrUnknown(data['cn']!, _cnMeta));
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    if (data.containsKey('uk_start_ms')) {
      context.handle(
        _ukStartMsMeta,
        ukStartMs.isAcceptableOrUnknown(data['uk_start_ms']!, _ukStartMsMeta),
      );
    }
    if (data.containsKey('uk_end_ms')) {
      context.handle(
        _ukEndMsMeta,
        ukEndMs.isAcceptableOrUnknown(data['uk_end_ms']!, _ukEndMsMeta),
      );
    }
    if (data.containsKey('align_conf')) {
      context.handle(
        _alignConfMeta,
        alignConf.isAcceptableOrUnknown(data['align_conf']!, _alignConfMeta),
      );
    }
    if (data.containsKey('lrc_start_ms')) {
      context.handle(
        _lrcStartMsMeta,
        lrcStartMs.isAcceptableOrUnknown(
          data['lrc_start_ms']!,
          _lrcStartMsMeta,
        ),
      );
    }
    if (data.containsKey('lrc_end_ms')) {
      context.handle(
        _lrcEndMsMeta,
        lrcEndMs.isAcceptableOrUnknown(data['lrc_end_ms']!, _lrcEndMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, lessonId, seq};
  @override
  Sentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sentence(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      en: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}en'],
      )!,
      cn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cn'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
      ukStartMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uk_start_ms'],
      ),
      ukEndMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uk_end_ms'],
      ),
      alignConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}align_conf'],
      ),
      lrcStartMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lrc_start_ms'],
      ),
      lrcEndMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lrc_end_ms'],
      ),
    );
  }

  @override
  $SentencesTable createAlias(String alias) {
    return $SentencesTable(attachedDatabase, alias);
  }
}

class Sentence extends DataClass implements Insertable<Sentence> {
  final int bookId;
  final int lessonId;
  final int seq;
  final String kind;
  final String en;
  final String cn;
  final int startMs;
  final int endMs;
  final int? ukStartMs;
  final int? ukEndMs;
  final double? alignConf;
  final int? lrcStartMs;
  final int? lrcEndMs;
  const Sentence({
    required this.bookId,
    required this.lessonId,
    required this.seq,
    required this.kind,
    required this.en,
    required this.cn,
    required this.startMs,
    required this.endMs,
    this.ukStartMs,
    this.ukEndMs,
    this.alignConf,
    this.lrcStartMs,
    this.lrcEndMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['seq'] = Variable<int>(seq);
    map['kind'] = Variable<String>(kind);
    map['en'] = Variable<String>(en);
    map['cn'] = Variable<String>(cn);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    if (!nullToAbsent || ukStartMs != null) {
      map['uk_start_ms'] = Variable<int>(ukStartMs);
    }
    if (!nullToAbsent || ukEndMs != null) {
      map['uk_end_ms'] = Variable<int>(ukEndMs);
    }
    if (!nullToAbsent || alignConf != null) {
      map['align_conf'] = Variable<double>(alignConf);
    }
    if (!nullToAbsent || lrcStartMs != null) {
      map['lrc_start_ms'] = Variable<int>(lrcStartMs);
    }
    if (!nullToAbsent || lrcEndMs != null) {
      map['lrc_end_ms'] = Variable<int>(lrcEndMs);
    }
    return map;
  }

  SentencesCompanion toCompanion(bool nullToAbsent) {
    return SentencesCompanion(
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      seq: Value(seq),
      kind: Value(kind),
      en: Value(en),
      cn: Value(cn),
      startMs: Value(startMs),
      endMs: Value(endMs),
      ukStartMs: ukStartMs == null && nullToAbsent
          ? const Value.absent()
          : Value(ukStartMs),
      ukEndMs: ukEndMs == null && nullToAbsent
          ? const Value.absent()
          : Value(ukEndMs),
      alignConf: alignConf == null && nullToAbsent
          ? const Value.absent()
          : Value(alignConf),
      lrcStartMs: lrcStartMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lrcStartMs),
      lrcEndMs: lrcEndMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lrcEndMs),
    );
  }

  factory Sentence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sentence(
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      seq: serializer.fromJson<int>(json['seq']),
      kind: serializer.fromJson<String>(json['kind']),
      en: serializer.fromJson<String>(json['en']),
      cn: serializer.fromJson<String>(json['cn']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
      ukStartMs: serializer.fromJson<int?>(json['ukStartMs']),
      ukEndMs: serializer.fromJson<int?>(json['ukEndMs']),
      alignConf: serializer.fromJson<double?>(json['alignConf']),
      lrcStartMs: serializer.fromJson<int?>(json['lrcStartMs']),
      lrcEndMs: serializer.fromJson<int?>(json['lrcEndMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'seq': serializer.toJson<int>(seq),
      'kind': serializer.toJson<String>(kind),
      'en': serializer.toJson<String>(en),
      'cn': serializer.toJson<String>(cn),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
      'ukStartMs': serializer.toJson<int?>(ukStartMs),
      'ukEndMs': serializer.toJson<int?>(ukEndMs),
      'alignConf': serializer.toJson<double?>(alignConf),
      'lrcStartMs': serializer.toJson<int?>(lrcStartMs),
      'lrcEndMs': serializer.toJson<int?>(lrcEndMs),
    };
  }

  Sentence copyWith({
    int? bookId,
    int? lessonId,
    int? seq,
    String? kind,
    String? en,
    String? cn,
    int? startMs,
    int? endMs,
    Value<int?> ukStartMs = const Value.absent(),
    Value<int?> ukEndMs = const Value.absent(),
    Value<double?> alignConf = const Value.absent(),
    Value<int?> lrcStartMs = const Value.absent(),
    Value<int?> lrcEndMs = const Value.absent(),
  }) => Sentence(
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    en: en ?? this.en,
    cn: cn ?? this.cn,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
    ukStartMs: ukStartMs.present ? ukStartMs.value : this.ukStartMs,
    ukEndMs: ukEndMs.present ? ukEndMs.value : this.ukEndMs,
    alignConf: alignConf.present ? alignConf.value : this.alignConf,
    lrcStartMs: lrcStartMs.present ? lrcStartMs.value : this.lrcStartMs,
    lrcEndMs: lrcEndMs.present ? lrcEndMs.value : this.lrcEndMs,
  );
  Sentence copyWithCompanion(SentencesCompanion data) {
    return Sentence(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      seq: data.seq.present ? data.seq.value : this.seq,
      kind: data.kind.present ? data.kind.value : this.kind,
      en: data.en.present ? data.en.value : this.en,
      cn: data.cn.present ? data.cn.value : this.cn,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
      ukStartMs: data.ukStartMs.present ? data.ukStartMs.value : this.ukStartMs,
      ukEndMs: data.ukEndMs.present ? data.ukEndMs.value : this.ukEndMs,
      alignConf: data.alignConf.present ? data.alignConf.value : this.alignConf,
      lrcStartMs: data.lrcStartMs.present
          ? data.lrcStartMs.value
          : this.lrcStartMs,
      lrcEndMs: data.lrcEndMs.present ? data.lrcEndMs.value : this.lrcEndMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sentence(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('en: $en, ')
          ..write('cn: $cn, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('ukStartMs: $ukStartMs, ')
          ..write('ukEndMs: $ukEndMs, ')
          ..write('alignConf: $alignConf, ')
          ..write('lrcStartMs: $lrcStartMs, ')
          ..write('lrcEndMs: $lrcEndMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    lessonId,
    seq,
    kind,
    en,
    cn,
    startMs,
    endMs,
    ukStartMs,
    ukEndMs,
    alignConf,
    lrcStartMs,
    lrcEndMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sentence &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.seq == this.seq &&
          other.kind == this.kind &&
          other.en == this.en &&
          other.cn == this.cn &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs &&
          other.ukStartMs == this.ukStartMs &&
          other.ukEndMs == this.ukEndMs &&
          other.alignConf == this.alignConf &&
          other.lrcStartMs == this.lrcStartMs &&
          other.lrcEndMs == this.lrcEndMs);
}

class SentencesCompanion extends UpdateCompanion<Sentence> {
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<int> seq;
  final Value<String> kind;
  final Value<String> en;
  final Value<String> cn;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<int?> ukStartMs;
  final Value<int?> ukEndMs;
  final Value<double?> alignConf;
  final Value<int?> lrcStartMs;
  final Value<int?> lrcEndMs;
  final Value<int> rowid;
  const SentencesCompanion({
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.en = const Value.absent(),
    this.cn = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.ukStartMs = const Value.absent(),
    this.ukEndMs = const Value.absent(),
    this.alignConf = const Value.absent(),
    this.lrcStartMs = const Value.absent(),
    this.lrcEndMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SentencesCompanion.insert({
    required int bookId,
    required int lessonId,
    required int seq,
    this.kind = const Value.absent(),
    required String en,
    this.cn = const Value.absent(),
    required int startMs,
    required int endMs,
    this.ukStartMs = const Value.absent(),
    this.ukEndMs = const Value.absent(),
    this.alignConf = const Value.absent(),
    this.lrcStartMs = const Value.absent(),
    this.lrcEndMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       seq = Value(seq),
       en = Value(en),
       startMs = Value(startMs),
       endMs = Value(endMs);
  static Insertable<Sentence> custom({
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<int>? seq,
    Expression<String>? kind,
    Expression<String>? en,
    Expression<String>? cn,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<int>? ukStartMs,
    Expression<int>? ukEndMs,
    Expression<double>? alignConf,
    Expression<int>? lrcStartMs,
    Expression<int>? lrcEndMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (seq != null) 'seq': seq,
      if (kind != null) 'kind': kind,
      if (en != null) 'en': en,
      if (cn != null) 'cn': cn,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (ukStartMs != null) 'uk_start_ms': ukStartMs,
      if (ukEndMs != null) 'uk_end_ms': ukEndMs,
      if (alignConf != null) 'align_conf': alignConf,
      if (lrcStartMs != null) 'lrc_start_ms': lrcStartMs,
      if (lrcEndMs != null) 'lrc_end_ms': lrcEndMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SentencesCompanion copyWith({
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<int>? seq,
    Value<String>? kind,
    Value<String>? en,
    Value<String>? cn,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<int?>? ukStartMs,
    Value<int?>? ukEndMs,
    Value<double?>? alignConf,
    Value<int?>? lrcStartMs,
    Value<int?>? lrcEndMs,
    Value<int>? rowid,
  }) {
    return SentencesCompanion(
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      en: en ?? this.en,
      cn: cn ?? this.cn,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      ukStartMs: ukStartMs ?? this.ukStartMs,
      ukEndMs: ukEndMs ?? this.ukEndMs,
      alignConf: alignConf ?? this.alignConf,
      lrcStartMs: lrcStartMs ?? this.lrcStartMs,
      lrcEndMs: lrcEndMs ?? this.lrcEndMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (en.present) {
      map['en'] = Variable<String>(en.value);
    }
    if (cn.present) {
      map['cn'] = Variable<String>(cn.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (ukStartMs.present) {
      map['uk_start_ms'] = Variable<int>(ukStartMs.value);
    }
    if (ukEndMs.present) {
      map['uk_end_ms'] = Variable<int>(ukEndMs.value);
    }
    if (alignConf.present) {
      map['align_conf'] = Variable<double>(alignConf.value);
    }
    if (lrcStartMs.present) {
      map['lrc_start_ms'] = Variable<int>(lrcStartMs.value);
    }
    if (lrcEndMs.present) {
      map['lrc_end_ms'] = Variable<int>(lrcEndMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentencesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('en: $en, ')
          ..write('cn: $cn, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('ukStartMs: $ukStartMs, ')
          ..write('ukEndMs: $ukEndMs, ')
          ..write('alignConf: $alignConf, ')
          ..write('lrcStartMs: $lrcStartMs, ')
          ..write('lrcEndMs: $lrcEndMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayMeta = const VerificationMeta(
    'display',
  );
  @override
  late final GeneratedColumn<String> display = GeneratedColumn<String>(
    'display',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneticUkMeta = const VerificationMeta(
    'phoneticUk',
  );
  @override
  late final GeneratedColumn<String> phoneticUk = GeneratedColumn<String>(
    'phonetic_uk',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneticUsMeta = const VerificationMeta(
    'phoneticUs',
  );
  @override
  late final GeneratedColumn<String> phoneticUs = GeneratedColumn<String>(
    'phonetic_us',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posMeta = const VerificationMeta('pos');
  @override
  late final GeneratedColumn<String> pos = GeneratedColumn<String>(
    'pos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meaningCnMeta = const VerificationMeta(
    'meaningCn',
  );
  @override
  late final GeneratedColumn<String> meaningCn = GeneratedColumn<String>(
    'meaning_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cefrMeta = const VerificationMeta('cefr');
  @override
  late final GeneratedColumn<String> cefr = GeneratedColumn<String>(
    'cefr',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _otherMeaningsJsonMeta = const VerificationMeta(
    'otherMeaningsJson',
  );
  @override
  late final GeneratedColumn<String> otherMeaningsJson =
      GeneratedColumn<String>(
        'other_meanings_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    lemma,
    display,
    phoneticUk,
    phoneticUs,
    pos,
    meaningCn,
    cefr,
    tagsJson,
    otherMeaningsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('display')) {
      context.handle(
        _displayMeta,
        display.isAcceptableOrUnknown(data['display']!, _displayMeta),
      );
    } else if (isInserting) {
      context.missing(_displayMeta);
    }
    if (data.containsKey('phonetic_uk')) {
      context.handle(
        _phoneticUkMeta,
        phoneticUk.isAcceptableOrUnknown(data['phonetic_uk']!, _phoneticUkMeta),
      );
    }
    if (data.containsKey('phonetic_us')) {
      context.handle(
        _phoneticUsMeta,
        phoneticUs.isAcceptableOrUnknown(data['phonetic_us']!, _phoneticUsMeta),
      );
    }
    if (data.containsKey('pos')) {
      context.handle(
        _posMeta,
        pos.isAcceptableOrUnknown(data['pos']!, _posMeta),
      );
    }
    if (data.containsKey('meaning_cn')) {
      context.handle(
        _meaningCnMeta,
        meaningCn.isAcceptableOrUnknown(data['meaning_cn']!, _meaningCnMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningCnMeta);
    }
    if (data.containsKey('cefr')) {
      context.handle(
        _cefrMeta,
        cefr.isAcceptableOrUnknown(data['cefr']!, _cefrMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('other_meanings_json')) {
      context.handle(
        _otherMeaningsJsonMeta,
        otherMeaningsJson.isAcceptableOrUnknown(
          data['other_meanings_json']!,
          _otherMeaningsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      display: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display'],
      )!,
      phoneticUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_uk'],
      ),
      phoneticUs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_us'],
      ),
      pos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos'],
      ),
      meaningCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_cn'],
      )!,
      cefr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      otherMeaningsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_meanings_json'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final int wordId;
  final String lemma;
  final String display;
  final String? phoneticUk;
  final String? phoneticUs;
  final String? pos;
  final String meaningCn;
  final String? cefr;
  final String tagsJson;
  final String otherMeaningsJson;
  const Word({
    required this.wordId,
    required this.lemma,
    required this.display,
    this.phoneticUk,
    this.phoneticUs,
    this.pos,
    required this.meaningCn,
    this.cefr,
    required this.tagsJson,
    required this.otherMeaningsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<int>(wordId);
    map['lemma'] = Variable<String>(lemma);
    map['display'] = Variable<String>(display);
    if (!nullToAbsent || phoneticUk != null) {
      map['phonetic_uk'] = Variable<String>(phoneticUk);
    }
    if (!nullToAbsent || phoneticUs != null) {
      map['phonetic_us'] = Variable<String>(phoneticUs);
    }
    if (!nullToAbsent || pos != null) {
      map['pos'] = Variable<String>(pos);
    }
    map['meaning_cn'] = Variable<String>(meaningCn);
    if (!nullToAbsent || cefr != null) {
      map['cefr'] = Variable<String>(cefr);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    map['other_meanings_json'] = Variable<String>(otherMeaningsJson);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      wordId: Value(wordId),
      lemma: Value(lemma),
      display: Value(display),
      phoneticUk: phoneticUk == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneticUk),
      phoneticUs: phoneticUs == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneticUs),
      pos: pos == null && nullToAbsent ? const Value.absent() : Value(pos),
      meaningCn: Value(meaningCn),
      cefr: cefr == null && nullToAbsent ? const Value.absent() : Value(cefr),
      tagsJson: Value(tagsJson),
      otherMeaningsJson: Value(otherMeaningsJson),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      wordId: serializer.fromJson<int>(json['wordId']),
      lemma: serializer.fromJson<String>(json['lemma']),
      display: serializer.fromJson<String>(json['display']),
      phoneticUk: serializer.fromJson<String?>(json['phoneticUk']),
      phoneticUs: serializer.fromJson<String?>(json['phoneticUs']),
      pos: serializer.fromJson<String?>(json['pos']),
      meaningCn: serializer.fromJson<String>(json['meaningCn']),
      cefr: serializer.fromJson<String?>(json['cefr']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      otherMeaningsJson: serializer.fromJson<String>(json['otherMeaningsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<int>(wordId),
      'lemma': serializer.toJson<String>(lemma),
      'display': serializer.toJson<String>(display),
      'phoneticUk': serializer.toJson<String?>(phoneticUk),
      'phoneticUs': serializer.toJson<String?>(phoneticUs),
      'pos': serializer.toJson<String?>(pos),
      'meaningCn': serializer.toJson<String>(meaningCn),
      'cefr': serializer.toJson<String?>(cefr),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'otherMeaningsJson': serializer.toJson<String>(otherMeaningsJson),
    };
  }

  Word copyWith({
    int? wordId,
    String? lemma,
    String? display,
    Value<String?> phoneticUk = const Value.absent(),
    Value<String?> phoneticUs = const Value.absent(),
    Value<String?> pos = const Value.absent(),
    String? meaningCn,
    Value<String?> cefr = const Value.absent(),
    String? tagsJson,
    String? otherMeaningsJson,
  }) => Word(
    wordId: wordId ?? this.wordId,
    lemma: lemma ?? this.lemma,
    display: display ?? this.display,
    phoneticUk: phoneticUk.present ? phoneticUk.value : this.phoneticUk,
    phoneticUs: phoneticUs.present ? phoneticUs.value : this.phoneticUs,
    pos: pos.present ? pos.value : this.pos,
    meaningCn: meaningCn ?? this.meaningCn,
    cefr: cefr.present ? cefr.value : this.cefr,
    tagsJson: tagsJson ?? this.tagsJson,
    otherMeaningsJson: otherMeaningsJson ?? this.otherMeaningsJson,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      display: data.display.present ? data.display.value : this.display,
      phoneticUk: data.phoneticUk.present
          ? data.phoneticUk.value
          : this.phoneticUk,
      phoneticUs: data.phoneticUs.present
          ? data.phoneticUs.value
          : this.phoneticUs,
      pos: data.pos.present ? data.pos.value : this.pos,
      meaningCn: data.meaningCn.present ? data.meaningCn.value : this.meaningCn,
      cefr: data.cefr.present ? data.cefr.value : this.cefr,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      otherMeaningsJson: data.otherMeaningsJson.present
          ? data.otherMeaningsJson.value
          : this.otherMeaningsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('wordId: $wordId, ')
          ..write('lemma: $lemma, ')
          ..write('display: $display, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('pos: $pos, ')
          ..write('meaningCn: $meaningCn, ')
          ..write('cefr: $cefr, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('otherMeaningsJson: $otherMeaningsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    lemma,
    display,
    phoneticUk,
    phoneticUs,
    pos,
    meaningCn,
    cefr,
    tagsJson,
    otherMeaningsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.wordId == this.wordId &&
          other.lemma == this.lemma &&
          other.display == this.display &&
          other.phoneticUk == this.phoneticUk &&
          other.phoneticUs == this.phoneticUs &&
          other.pos == this.pos &&
          other.meaningCn == this.meaningCn &&
          other.cefr == this.cefr &&
          other.tagsJson == this.tagsJson &&
          other.otherMeaningsJson == this.otherMeaningsJson);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<int> wordId;
  final Value<String> lemma;
  final Value<String> display;
  final Value<String?> phoneticUk;
  final Value<String?> phoneticUs;
  final Value<String?> pos;
  final Value<String> meaningCn;
  final Value<String?> cefr;
  final Value<String> tagsJson;
  final Value<String> otherMeaningsJson;
  const WordsCompanion({
    this.wordId = const Value.absent(),
    this.lemma = const Value.absent(),
    this.display = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.pos = const Value.absent(),
    this.meaningCn = const Value.absent(),
    this.cefr = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.otherMeaningsJson = const Value.absent(),
  });
  WordsCompanion.insert({
    this.wordId = const Value.absent(),
    required String lemma,
    required String display,
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.pos = const Value.absent(),
    required String meaningCn,
    this.cefr = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.otherMeaningsJson = const Value.absent(),
  }) : lemma = Value(lemma),
       display = Value(display),
       meaningCn = Value(meaningCn);
  static Insertable<Word> custom({
    Expression<int>? wordId,
    Expression<String>? lemma,
    Expression<String>? display,
    Expression<String>? phoneticUk,
    Expression<String>? phoneticUs,
    Expression<String>? pos,
    Expression<String>? meaningCn,
    Expression<String>? cefr,
    Expression<String>? tagsJson,
    Expression<String>? otherMeaningsJson,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (lemma != null) 'lemma': lemma,
      if (display != null) 'display': display,
      if (phoneticUk != null) 'phonetic_uk': phoneticUk,
      if (phoneticUs != null) 'phonetic_us': phoneticUs,
      if (pos != null) 'pos': pos,
      if (meaningCn != null) 'meaning_cn': meaningCn,
      if (cefr != null) 'cefr': cefr,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (otherMeaningsJson != null) 'other_meanings_json': otherMeaningsJson,
    });
  }

  WordsCompanion copyWith({
    Value<int>? wordId,
    Value<String>? lemma,
    Value<String>? display,
    Value<String?>? phoneticUk,
    Value<String?>? phoneticUs,
    Value<String?>? pos,
    Value<String>? meaningCn,
    Value<String?>? cefr,
    Value<String>? tagsJson,
    Value<String>? otherMeaningsJson,
  }) {
    return WordsCompanion(
      wordId: wordId ?? this.wordId,
      lemma: lemma ?? this.lemma,
      display: display ?? this.display,
      phoneticUk: phoneticUk ?? this.phoneticUk,
      phoneticUs: phoneticUs ?? this.phoneticUs,
      pos: pos ?? this.pos,
      meaningCn: meaningCn ?? this.meaningCn,
      cefr: cefr ?? this.cefr,
      tagsJson: tagsJson ?? this.tagsJson,
      otherMeaningsJson: otherMeaningsJson ?? this.otherMeaningsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (display.present) {
      map['display'] = Variable<String>(display.value);
    }
    if (phoneticUk.present) {
      map['phonetic_uk'] = Variable<String>(phoneticUk.value);
    }
    if (phoneticUs.present) {
      map['phonetic_us'] = Variable<String>(phoneticUs.value);
    }
    if (pos.present) {
      map['pos'] = Variable<String>(pos.value);
    }
    if (meaningCn.present) {
      map['meaning_cn'] = Variable<String>(meaningCn.value);
    }
    if (cefr.present) {
      map['cefr'] = Variable<String>(cefr.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (otherMeaningsJson.present) {
      map['other_meanings_json'] = Variable<String>(otherMeaningsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('wordId: $wordId, ')
          ..write('lemma: $lemma, ')
          ..write('display: $display, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('pos: $pos, ')
          ..write('meaningCn: $meaningCn, ')
          ..write('cefr: $cefr, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('otherMeaningsJson: $otherMeaningsJson')
          ..write(')'))
        .toString();
  }
}

class $LessonWordsTable extends LessonWords
    with TableInfo<$LessonWordsTable, LessonWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningInLessonMeta = const VerificationMeta(
    'meaningInLesson',
  );
  @override
  late final GeneratedColumn<String> meaningInLesson = GeneratedColumn<String>(
    'meaning_in_lesson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleCnMeta = const VerificationMeta(
    'exampleCn',
  );
  @override
  late final GeneratedColumn<String> exampleCn = GeneratedColumn<String>(
    'example_cn',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleRefSentenceSeqMeta =
      const VerificationMeta('exampleRefSentenceSeq');
  @override
  late final GeneratedColumn<int> exampleRefSentenceSeq = GeneratedColumn<int>(
    'example_ref_sentence_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    lessonId,
    wordId,
    seq,
    meaningInLesson,
    exampleEn,
    exampleCn,
    exampleRefSentenceSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('meaning_in_lesson')) {
      context.handle(
        _meaningInLessonMeta,
        meaningInLesson.isAcceptableOrUnknown(
          data['meaning_in_lesson']!,
          _meaningInLessonMeta,
        ),
      );
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    if (data.containsKey('example_cn')) {
      context.handle(
        _exampleCnMeta,
        exampleCn.isAcceptableOrUnknown(data['example_cn']!, _exampleCnMeta),
      );
    }
    if (data.containsKey('example_ref_sentence_seq')) {
      context.handle(
        _exampleRefSentenceSeqMeta,
        exampleRefSentenceSeq.isAcceptableOrUnknown(
          data['example_ref_sentence_seq']!,
          _exampleRefSentenceSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, lessonId, wordId};
  @override
  LessonWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonWord(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      meaningInLesson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_in_lesson'],
      ),
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      ),
      exampleCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_cn'],
      ),
      exampleRefSentenceSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}example_ref_sentence_seq'],
      ),
    );
  }

  @override
  $LessonWordsTable createAlias(String alias) {
    return $LessonWordsTable(attachedDatabase, alias);
  }
}

class LessonWord extends DataClass implements Insertable<LessonWord> {
  final int bookId;
  final int lessonId;
  final int wordId;
  final int seq;
  final String? meaningInLesson;
  final String? exampleEn;
  final String? exampleCn;
  final int? exampleRefSentenceSeq;
  const LessonWord({
    required this.bookId,
    required this.lessonId,
    required this.wordId,
    required this.seq,
    this.meaningInLesson,
    this.exampleEn,
    this.exampleCn,
    this.exampleRefSentenceSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['word_id'] = Variable<int>(wordId);
    map['seq'] = Variable<int>(seq);
    if (!nullToAbsent || meaningInLesson != null) {
      map['meaning_in_lesson'] = Variable<String>(meaningInLesson);
    }
    if (!nullToAbsent || exampleEn != null) {
      map['example_en'] = Variable<String>(exampleEn);
    }
    if (!nullToAbsent || exampleCn != null) {
      map['example_cn'] = Variable<String>(exampleCn);
    }
    if (!nullToAbsent || exampleRefSentenceSeq != null) {
      map['example_ref_sentence_seq'] = Variable<int>(exampleRefSentenceSeq);
    }
    return map;
  }

  LessonWordsCompanion toCompanion(bool nullToAbsent) {
    return LessonWordsCompanion(
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      wordId: Value(wordId),
      seq: Value(seq),
      meaningInLesson: meaningInLesson == null && nullToAbsent
          ? const Value.absent()
          : Value(meaningInLesson),
      exampleEn: exampleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleEn),
      exampleCn: exampleCn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleCn),
      exampleRefSentenceSeq: exampleRefSentenceSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleRefSentenceSeq),
    );
  }

  factory LessonWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonWord(
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      wordId: serializer.fromJson<int>(json['wordId']),
      seq: serializer.fromJson<int>(json['seq']),
      meaningInLesson: serializer.fromJson<String?>(json['meaningInLesson']),
      exampleEn: serializer.fromJson<String?>(json['exampleEn']),
      exampleCn: serializer.fromJson<String?>(json['exampleCn']),
      exampleRefSentenceSeq: serializer.fromJson<int?>(
        json['exampleRefSentenceSeq'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'wordId': serializer.toJson<int>(wordId),
      'seq': serializer.toJson<int>(seq),
      'meaningInLesson': serializer.toJson<String?>(meaningInLesson),
      'exampleEn': serializer.toJson<String?>(exampleEn),
      'exampleCn': serializer.toJson<String?>(exampleCn),
      'exampleRefSentenceSeq': serializer.toJson<int?>(exampleRefSentenceSeq),
    };
  }

  LessonWord copyWith({
    int? bookId,
    int? lessonId,
    int? wordId,
    int? seq,
    Value<String?> meaningInLesson = const Value.absent(),
    Value<String?> exampleEn = const Value.absent(),
    Value<String?> exampleCn = const Value.absent(),
    Value<int?> exampleRefSentenceSeq = const Value.absent(),
  }) => LessonWord(
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    wordId: wordId ?? this.wordId,
    seq: seq ?? this.seq,
    meaningInLesson: meaningInLesson.present
        ? meaningInLesson.value
        : this.meaningInLesson,
    exampleEn: exampleEn.present ? exampleEn.value : this.exampleEn,
    exampleCn: exampleCn.present ? exampleCn.value : this.exampleCn,
    exampleRefSentenceSeq: exampleRefSentenceSeq.present
        ? exampleRefSentenceSeq.value
        : this.exampleRefSentenceSeq,
  );
  LessonWord copyWithCompanion(LessonWordsCompanion data) {
    return LessonWord(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      seq: data.seq.present ? data.seq.value : this.seq,
      meaningInLesson: data.meaningInLesson.present
          ? data.meaningInLesson.value
          : this.meaningInLesson,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
      exampleCn: data.exampleCn.present ? data.exampleCn.value : this.exampleCn,
      exampleRefSentenceSeq: data.exampleRefSentenceSeq.present
          ? data.exampleRefSentenceSeq.value
          : this.exampleRefSentenceSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonWord(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('wordId: $wordId, ')
          ..write('seq: $seq, ')
          ..write('meaningInLesson: $meaningInLesson, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleCn: $exampleCn, ')
          ..write('exampleRefSentenceSeq: $exampleRefSentenceSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    lessonId,
    wordId,
    seq,
    meaningInLesson,
    exampleEn,
    exampleCn,
    exampleRefSentenceSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonWord &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.wordId == this.wordId &&
          other.seq == this.seq &&
          other.meaningInLesson == this.meaningInLesson &&
          other.exampleEn == this.exampleEn &&
          other.exampleCn == this.exampleCn &&
          other.exampleRefSentenceSeq == this.exampleRefSentenceSeq);
}

class LessonWordsCompanion extends UpdateCompanion<LessonWord> {
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<int> wordId;
  final Value<int> seq;
  final Value<String?> meaningInLesson;
  final Value<String?> exampleEn;
  final Value<String?> exampleCn;
  final Value<int?> exampleRefSentenceSeq;
  final Value<int> rowid;
  const LessonWordsCompanion({
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.seq = const Value.absent(),
    this.meaningInLesson = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleCn = const Value.absent(),
    this.exampleRefSentenceSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonWordsCompanion.insert({
    required int bookId,
    required int lessonId,
    required int wordId,
    required int seq,
    this.meaningInLesson = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleCn = const Value.absent(),
    this.exampleRefSentenceSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       wordId = Value(wordId),
       seq = Value(seq);
  static Insertable<LessonWord> custom({
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<int>? wordId,
    Expression<int>? seq,
    Expression<String>? meaningInLesson,
    Expression<String>? exampleEn,
    Expression<String>? exampleCn,
    Expression<int>? exampleRefSentenceSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (wordId != null) 'word_id': wordId,
      if (seq != null) 'seq': seq,
      if (meaningInLesson != null) 'meaning_in_lesson': meaningInLesson,
      if (exampleEn != null) 'example_en': exampleEn,
      if (exampleCn != null) 'example_cn': exampleCn,
      if (exampleRefSentenceSeq != null)
        'example_ref_sentence_seq': exampleRefSentenceSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonWordsCompanion copyWith({
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<int>? wordId,
    Value<int>? seq,
    Value<String?>? meaningInLesson,
    Value<String?>? exampleEn,
    Value<String?>? exampleCn,
    Value<int?>? exampleRefSentenceSeq,
    Value<int>? rowid,
  }) {
    return LessonWordsCompanion(
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      wordId: wordId ?? this.wordId,
      seq: seq ?? this.seq,
      meaningInLesson: meaningInLesson ?? this.meaningInLesson,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleCn: exampleCn ?? this.exampleCn,
      exampleRefSentenceSeq:
          exampleRefSentenceSeq ?? this.exampleRefSentenceSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (meaningInLesson.present) {
      map['meaning_in_lesson'] = Variable<String>(meaningInLesson.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (exampleCn.present) {
      map['example_cn'] = Variable<String>(exampleCn.value);
    }
    if (exampleRefSentenceSeq.present) {
      map['example_ref_sentence_seq'] = Variable<int>(
        exampleRefSentenceSeq.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonWordsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('wordId: $wordId, ')
          ..write('seq: $seq, ')
          ..write('meaningInLesson: $meaningInLesson, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleCn: $exampleCn, ')
          ..write('exampleRefSentenceSeq: $exampleRefSentenceSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordFormsTable extends WordForms
    with TableInfo<$WordFormsTable, WordForm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordFormsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surfaceMeta = const VerificationMeta(
    'surface',
  );
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
    'surface',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [wordId, surface];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordForm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('surface')) {
      context.handle(
        _surfaceMeta,
        surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta),
      );
    } else if (isInserting) {
      context.missing(_surfaceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, surface};
  @override
  WordForm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordForm(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      surface: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surface'],
      )!,
    );
  }

  @override
  $WordFormsTable createAlias(String alias) {
    return $WordFormsTable(attachedDatabase, alias);
  }
}

class WordForm extends DataClass implements Insertable<WordForm> {
  final int wordId;
  final String surface;
  const WordForm({required this.wordId, required this.surface});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<int>(wordId);
    map['surface'] = Variable<String>(surface);
    return map;
  }

  WordFormsCompanion toCompanion(bool nullToAbsent) {
    return WordFormsCompanion(wordId: Value(wordId), surface: Value(surface));
  }

  factory WordForm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordForm(
      wordId: serializer.fromJson<int>(json['wordId']),
      surface: serializer.fromJson<String>(json['surface']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<int>(wordId),
      'surface': serializer.toJson<String>(surface),
    };
  }

  WordForm copyWith({int? wordId, String? surface}) =>
      WordForm(wordId: wordId ?? this.wordId, surface: surface ?? this.surface);
  WordForm copyWithCompanion(WordFormsCompanion data) {
    return WordForm(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      surface: data.surface.present ? data.surface.value : this.surface,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordForm(')
          ..write('wordId: $wordId, ')
          ..write('surface: $surface')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, surface);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordForm &&
          other.wordId == this.wordId &&
          other.surface == this.surface);
}

class WordFormsCompanion extends UpdateCompanion<WordForm> {
  final Value<int> wordId;
  final Value<String> surface;
  final Value<int> rowid;
  const WordFormsCompanion({
    this.wordId = const Value.absent(),
    this.surface = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordFormsCompanion.insert({
    required int wordId,
    required String surface,
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       surface = Value(surface);
  static Insertable<WordForm> custom({
    Expression<int>? wordId,
    Expression<String>? surface,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (surface != null) 'surface': surface,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordFormsCompanion copyWith({
    Value<int>? wordId,
    Value<String>? surface,
    Value<int>? rowid,
  }) {
    return WordFormsCompanion(
      wordId: wordId ?? this.wordId,
      surface: surface ?? this.surface,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordFormsCompanion(')
          ..write('wordId: $wordId, ')
          ..write('surface: $surface, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlignmentSilencesTable extends AlignmentSilences
    with TableInfo<$AlignmentSilencesTable, AlignmentSilence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlignmentSilencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceMeta = const VerificationMeta('voice');
  @override
  late final GeneratedColumn<String> voice = GeneratedColumn<String>(
    'voice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('us'),
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    lessonId,
    voice,
    startMs,
    endMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alignment_silences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlignmentSilence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('voice')) {
      context.handle(
        _voiceMeta,
        voice.isAcceptableOrUnknown(data['voice']!, _voiceMeta),
      );
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, lessonId, voice, startMs};
  @override
  AlignmentSilence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlignmentSilence(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      voice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
    );
  }

  @override
  $AlignmentSilencesTable createAlias(String alias) {
    return $AlignmentSilencesTable(attachedDatabase, alias);
  }
}

class AlignmentSilence extends DataClass
    implements Insertable<AlignmentSilence> {
  final int bookId;
  final int lessonId;
  final String voice;
  final int startMs;
  final int endMs;
  const AlignmentSilence({
    required this.bookId,
    required this.lessonId,
    required this.voice,
    required this.startMs,
    required this.endMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['voice'] = Variable<String>(voice);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    return map;
  }

  AlignmentSilencesCompanion toCompanion(bool nullToAbsent) {
    return AlignmentSilencesCompanion(
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      voice: Value(voice),
      startMs: Value(startMs),
      endMs: Value(endMs),
    );
  }

  factory AlignmentSilence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlignmentSilence(
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      voice: serializer.fromJson<String>(json['voice']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'voice': serializer.toJson<String>(voice),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
    };
  }

  AlignmentSilence copyWith({
    int? bookId,
    int? lessonId,
    String? voice,
    int? startMs,
    int? endMs,
  }) => AlignmentSilence(
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    voice: voice ?? this.voice,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
  );
  AlignmentSilence copyWithCompanion(AlignmentSilencesCompanion data) {
    return AlignmentSilence(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      voice: data.voice.present ? data.voice.value : this.voice,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentSilence(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('voice: $voice, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, lessonId, voice, startMs, endMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlignmentSilence &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.voice == this.voice &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs);
}

class AlignmentSilencesCompanion extends UpdateCompanion<AlignmentSilence> {
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<String> voice;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<int> rowid;
  const AlignmentSilencesCompanion({
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.voice = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlignmentSilencesCompanion.insert({
    required int bookId,
    required int lessonId,
    this.voice = const Value.absent(),
    required int startMs,
    required int endMs,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       startMs = Value(startMs),
       endMs = Value(endMs);
  static Insertable<AlignmentSilence> custom({
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<String>? voice,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (voice != null) 'voice': voice,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlignmentSilencesCompanion copyWith({
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<String>? voice,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<int>? rowid,
  }) {
    return AlignmentSilencesCompanion(
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      voice: voice ?? this.voice,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (voice.present) {
      map['voice'] = Variable<String>(voice.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentSilencesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('voice: $voice, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlignmentWordsTable extends AlignmentWords
    with TableInfo<$AlignmentWordsTable, AlignmentWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlignmentWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voiceMeta = const VerificationMeta('voice');
  @override
  late final GeneratedColumn<String> voice = GeneratedColumn<String>(
    'voice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('us'),
  );
  static const VerificationMeta _sentenceSeqMeta = const VerificationMeta(
    'sentenceSeq',
  );
  @override
  late final GeneratedColumn<int> sentenceSeq = GeneratedColumn<int>(
    'sentence_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMsMeta = const VerificationMeta(
    'startMs',
  );
  @override
  late final GeneratedColumn<int> startMs = GeneratedColumn<int>(
    'start_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMsMeta = const VerificationMeta('endMs');
  @override
  late final GeneratedColumn<int> endMs = GeneratedColumn<int>(
    'end_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    lessonId,
    voice,
    sentenceSeq,
    seq,
    word,
    startMs,
    endMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alignment_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlignmentWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('voice')) {
      context.handle(
        _voiceMeta,
        voice.isAcceptableOrUnknown(data['voice']!, _voiceMeta),
      );
    }
    if (data.containsKey('sentence_seq')) {
      context.handle(
        _sentenceSeqMeta,
        sentenceSeq.isAcceptableOrUnknown(
          data['sentence_seq']!,
          _sentenceSeqMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sentenceSeqMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('start_ms')) {
      context.handle(
        _startMsMeta,
        startMs.isAcceptableOrUnknown(data['start_ms']!, _startMsMeta),
      );
    } else if (isInserting) {
      context.missing(_startMsMeta);
    }
    if (data.containsKey('end_ms')) {
      context.handle(
        _endMsMeta,
        endMs.isAcceptableOrUnknown(data['end_ms']!, _endMsMeta),
      );
    } else if (isInserting) {
      context.missing(_endMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    bookId,
    lessonId,
    voice,
    sentenceSeq,
    seq,
  };
  @override
  AlignmentWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlignmentWord(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      voice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice'],
      )!,
      sentenceSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sentence_seq'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      startMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ms'],
      )!,
      endMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ms'],
      )!,
    );
  }

  @override
  $AlignmentWordsTable createAlias(String alias) {
    return $AlignmentWordsTable(attachedDatabase, alias);
  }
}

class AlignmentWord extends DataClass implements Insertable<AlignmentWord> {
  final int bookId;
  final int lessonId;
  final String voice;
  final int sentenceSeq;
  final int seq;
  final String word;
  final int startMs;
  final int endMs;
  const AlignmentWord({
    required this.bookId,
    required this.lessonId,
    required this.voice,
    required this.sentenceSeq,
    required this.seq,
    required this.word,
    required this.startMs,
    required this.endMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['voice'] = Variable<String>(voice);
    map['sentence_seq'] = Variable<int>(sentenceSeq);
    map['seq'] = Variable<int>(seq);
    map['word'] = Variable<String>(word);
    map['start_ms'] = Variable<int>(startMs);
    map['end_ms'] = Variable<int>(endMs);
    return map;
  }

  AlignmentWordsCompanion toCompanion(bool nullToAbsent) {
    return AlignmentWordsCompanion(
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      voice: Value(voice),
      sentenceSeq: Value(sentenceSeq),
      seq: Value(seq),
      word: Value(word),
      startMs: Value(startMs),
      endMs: Value(endMs),
    );
  }

  factory AlignmentWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlignmentWord(
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      voice: serializer.fromJson<String>(json['voice']),
      sentenceSeq: serializer.fromJson<int>(json['sentenceSeq']),
      seq: serializer.fromJson<int>(json['seq']),
      word: serializer.fromJson<String>(json['word']),
      startMs: serializer.fromJson<int>(json['startMs']),
      endMs: serializer.fromJson<int>(json['endMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'voice': serializer.toJson<String>(voice),
      'sentenceSeq': serializer.toJson<int>(sentenceSeq),
      'seq': serializer.toJson<int>(seq),
      'word': serializer.toJson<String>(word),
      'startMs': serializer.toJson<int>(startMs),
      'endMs': serializer.toJson<int>(endMs),
    };
  }

  AlignmentWord copyWith({
    int? bookId,
    int? lessonId,
    String? voice,
    int? sentenceSeq,
    int? seq,
    String? word,
    int? startMs,
    int? endMs,
  }) => AlignmentWord(
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    voice: voice ?? this.voice,
    sentenceSeq: sentenceSeq ?? this.sentenceSeq,
    seq: seq ?? this.seq,
    word: word ?? this.word,
    startMs: startMs ?? this.startMs,
    endMs: endMs ?? this.endMs,
  );
  AlignmentWord copyWithCompanion(AlignmentWordsCompanion data) {
    return AlignmentWord(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      voice: data.voice.present ? data.voice.value : this.voice,
      sentenceSeq: data.sentenceSeq.present
          ? data.sentenceSeq.value
          : this.sentenceSeq,
      seq: data.seq.present ? data.seq.value : this.seq,
      word: data.word.present ? data.word.value : this.word,
      startMs: data.startMs.present ? data.startMs.value : this.startMs,
      endMs: data.endMs.present ? data.endMs.value : this.endMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentWord(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('voice: $voice, ')
          ..write('sentenceSeq: $sentenceSeq, ')
          ..write('seq: $seq, ')
          ..write('word: $word, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    lessonId,
    voice,
    sentenceSeq,
    seq,
    word,
    startMs,
    endMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlignmentWord &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.voice == this.voice &&
          other.sentenceSeq == this.sentenceSeq &&
          other.seq == this.seq &&
          other.word == this.word &&
          other.startMs == this.startMs &&
          other.endMs == this.endMs);
}

class AlignmentWordsCompanion extends UpdateCompanion<AlignmentWord> {
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<String> voice;
  final Value<int> sentenceSeq;
  final Value<int> seq;
  final Value<String> word;
  final Value<int> startMs;
  final Value<int> endMs;
  final Value<int> rowid;
  const AlignmentWordsCompanion({
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.voice = const Value.absent(),
    this.sentenceSeq = const Value.absent(),
    this.seq = const Value.absent(),
    this.word = const Value.absent(),
    this.startMs = const Value.absent(),
    this.endMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlignmentWordsCompanion.insert({
    required int bookId,
    required int lessonId,
    this.voice = const Value.absent(),
    required int sentenceSeq,
    required int seq,
    required String word,
    required int startMs,
    required int endMs,
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       sentenceSeq = Value(sentenceSeq),
       seq = Value(seq),
       word = Value(word),
       startMs = Value(startMs),
       endMs = Value(endMs);
  static Insertable<AlignmentWord> custom({
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<String>? voice,
    Expression<int>? sentenceSeq,
    Expression<int>? seq,
    Expression<String>? word,
    Expression<int>? startMs,
    Expression<int>? endMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (voice != null) 'voice': voice,
      if (sentenceSeq != null) 'sentence_seq': sentenceSeq,
      if (seq != null) 'seq': seq,
      if (word != null) 'word': word,
      if (startMs != null) 'start_ms': startMs,
      if (endMs != null) 'end_ms': endMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlignmentWordsCompanion copyWith({
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<String>? voice,
    Value<int>? sentenceSeq,
    Value<int>? seq,
    Value<String>? word,
    Value<int>? startMs,
    Value<int>? endMs,
    Value<int>? rowid,
  }) {
    return AlignmentWordsCompanion(
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      voice: voice ?? this.voice,
      sentenceSeq: sentenceSeq ?? this.sentenceSeq,
      seq: seq ?? this.seq,
      word: word ?? this.word,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (voice.present) {
      map['voice'] = Variable<String>(voice.value);
    }
    if (sentenceSeq.present) {
      map['sentence_seq'] = Variable<int>(sentenceSeq.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (startMs.present) {
      map['start_ms'] = Variable<int>(startMs.value);
    }
    if (endMs.present) {
      map['end_ms'] = Variable<int>(endMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentWordsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('voice: $voice, ')
          ..write('sentenceSeq: $sentenceSeq, ')
          ..write('seq: $seq, ')
          ..write('word: $word, ')
          ..write('startMs: $startMs, ')
          ..write('endMs: $endMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyProgressTable extends StudyProgress
    with TableInfo<$StudyProgressTable, StudyProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSentenceSeqMeta = const VerificationMeta(
    'lastSentenceSeq',
  );
  @override
  late final GeneratedColumn<int> lastSentenceSeq = GeneratedColumn<int>(
    'last_sentence_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPositionMsMeta = const VerificationMeta(
    'lastPositionMs',
  );
  @override
  late final GeneratedColumn<int> lastPositionMs = GeneratedColumn<int>(
    'last_position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastStudiedAtMeta = const VerificationMeta(
    'lastStudiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastStudiedAt =
      GeneratedColumn<DateTime>(
        'last_studied_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    lessonId,
    lastSentenceSeq,
    lastPositionMs,
    lastStudiedAt,
    completed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('last_sentence_seq')) {
      context.handle(
        _lastSentenceSeqMeta,
        lastSentenceSeq.isAcceptableOrUnknown(
          data['last_sentence_seq']!,
          _lastSentenceSeqMeta,
        ),
      );
    }
    if (data.containsKey('last_position_ms')) {
      context.handle(
        _lastPositionMsMeta,
        lastPositionMs.isAcceptableOrUnknown(
          data['last_position_ms']!,
          _lastPositionMsMeta,
        ),
      );
    }
    if (data.containsKey('last_studied_at')) {
      context.handle(
        _lastStudiedAtMeta,
        lastStudiedAt.isAcceptableOrUnknown(
          data['last_studied_at']!,
          _lastStudiedAtMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, lessonId};
  @override
  StudyProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyProgressData(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      lastSentenceSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sentence_seq'],
      )!,
      lastPositionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_position_ms'],
      )!,
      lastStudiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_studied_at'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
    );
  }

  @override
  $StudyProgressTable createAlias(String alias) {
    return $StudyProgressTable(attachedDatabase, alias);
  }
}

class StudyProgressData extends DataClass
    implements Insertable<StudyProgressData> {
  final int bookId;
  final int lessonId;
  final int lastSentenceSeq;
  final int lastPositionMs;
  final DateTime? lastStudiedAt;
  final bool completed;
  const StudyProgressData({
    required this.bookId,
    required this.lessonId,
    required this.lastSentenceSeq,
    required this.lastPositionMs,
    this.lastStudiedAt,
    required this.completed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['last_sentence_seq'] = Variable<int>(lastSentenceSeq);
    map['last_position_ms'] = Variable<int>(lastPositionMs);
    if (!nullToAbsent || lastStudiedAt != null) {
      map['last_studied_at'] = Variable<DateTime>(lastStudiedAt);
    }
    map['completed'] = Variable<bool>(completed);
    return map;
  }

  StudyProgressCompanion toCompanion(bool nullToAbsent) {
    return StudyProgressCompanion(
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      lastSentenceSeq: Value(lastSentenceSeq),
      lastPositionMs: Value(lastPositionMs),
      lastStudiedAt: lastStudiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastStudiedAt),
      completed: Value(completed),
    );
  }

  factory StudyProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyProgressData(
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      lastSentenceSeq: serializer.fromJson<int>(json['lastSentenceSeq']),
      lastPositionMs: serializer.fromJson<int>(json['lastPositionMs']),
      lastStudiedAt: serializer.fromJson<DateTime?>(json['lastStudiedAt']),
      completed: serializer.fromJson<bool>(json['completed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'lastSentenceSeq': serializer.toJson<int>(lastSentenceSeq),
      'lastPositionMs': serializer.toJson<int>(lastPositionMs),
      'lastStudiedAt': serializer.toJson<DateTime?>(lastStudiedAt),
      'completed': serializer.toJson<bool>(completed),
    };
  }

  StudyProgressData copyWith({
    int? bookId,
    int? lessonId,
    int? lastSentenceSeq,
    int? lastPositionMs,
    Value<DateTime?> lastStudiedAt = const Value.absent(),
    bool? completed,
  }) => StudyProgressData(
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    lastSentenceSeq: lastSentenceSeq ?? this.lastSentenceSeq,
    lastPositionMs: lastPositionMs ?? this.lastPositionMs,
    lastStudiedAt: lastStudiedAt.present
        ? lastStudiedAt.value
        : this.lastStudiedAt,
    completed: completed ?? this.completed,
  );
  StudyProgressData copyWithCompanion(StudyProgressCompanion data) {
    return StudyProgressData(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      lastSentenceSeq: data.lastSentenceSeq.present
          ? data.lastSentenceSeq.value
          : this.lastSentenceSeq,
      lastPositionMs: data.lastPositionMs.present
          ? data.lastPositionMs.value
          : this.lastPositionMs,
      lastStudiedAt: data.lastStudiedAt.present
          ? data.lastStudiedAt.value
          : this.lastStudiedAt,
      completed: data.completed.present ? data.completed.value : this.completed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgressData(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('lastSentenceSeq: $lastSentenceSeq, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastStudiedAt: $lastStudiedAt, ')
          ..write('completed: $completed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    lessonId,
    lastSentenceSeq,
    lastPositionMs,
    lastStudiedAt,
    completed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyProgressData &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.lastSentenceSeq == this.lastSentenceSeq &&
          other.lastPositionMs == this.lastPositionMs &&
          other.lastStudiedAt == this.lastStudiedAt &&
          other.completed == this.completed);
}

class StudyProgressCompanion extends UpdateCompanion<StudyProgressData> {
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<int> lastSentenceSeq;
  final Value<int> lastPositionMs;
  final Value<DateTime?> lastStudiedAt;
  final Value<bool> completed;
  final Value<int> rowid;
  const StudyProgressCompanion({
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.lastSentenceSeq = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.lastStudiedAt = const Value.absent(),
    this.completed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyProgressCompanion.insert({
    required int bookId,
    required int lessonId,
    this.lastSentenceSeq = const Value.absent(),
    this.lastPositionMs = const Value.absent(),
    this.lastStudiedAt = const Value.absent(),
    this.completed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId);
  static Insertable<StudyProgressData> custom({
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<int>? lastSentenceSeq,
    Expression<int>? lastPositionMs,
    Expression<DateTime>? lastStudiedAt,
    Expression<bool>? completed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (lastSentenceSeq != null) 'last_sentence_seq': lastSentenceSeq,
      if (lastPositionMs != null) 'last_position_ms': lastPositionMs,
      if (lastStudiedAt != null) 'last_studied_at': lastStudiedAt,
      if (completed != null) 'completed': completed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyProgressCompanion copyWith({
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<int>? lastSentenceSeq,
    Value<int>? lastPositionMs,
    Value<DateTime?>? lastStudiedAt,
    Value<bool>? completed,
    Value<int>? rowid,
  }) {
    return StudyProgressCompanion(
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      lastSentenceSeq: lastSentenceSeq ?? this.lastSentenceSeq,
      lastPositionMs: lastPositionMs ?? this.lastPositionMs,
      lastStudiedAt: lastStudiedAt ?? this.lastStudiedAt,
      completed: completed ?? this.completed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (lastSentenceSeq.present) {
      map['last_sentence_seq'] = Variable<int>(lastSentenceSeq.value);
    }
    if (lastPositionMs.present) {
      map['last_position_ms'] = Variable<int>(lastPositionMs.value);
    }
    if (lastStudiedAt.present) {
      map['last_studied_at'] = Variable<DateTime>(lastStudiedAt.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgressCompanion(')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('lastSentenceSeq: $lastSentenceSeq, ')
          ..write('lastPositionMs: $lastPositionMs, ')
          ..write('lastStudiedAt: $lastStudiedAt, ')
          ..write('completed: $completed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudySessionsTable extends StudySessions
    with TableInfo<$StudySessionsTable, StudySession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudySessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentencesPlayedMeta = const VerificationMeta(
    'sentencesPlayed',
  );
  @override
  late final GeneratedColumn<int> sentencesPlayed = GeneratedColumn<int>(
    'sentences_played',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    lessonId,
    startedAt,
    endedAt,
    mode,
    sentencesPlayed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudySession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('sentences_played')) {
      context.handle(
        _sentencesPlayedMeta,
        sentencesPlayed.isAcceptableOrUnknown(
          data['sentences_played']!,
          _sentencesPlayedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudySession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudySession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      sentencesPlayed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sentences_played'],
      )!,
    );
  }

  @override
  $StudySessionsTable createAlias(String alias) {
    return $StudySessionsTable(attachedDatabase, alias);
  }
}

class StudySession extends DataClass implements Insertable<StudySession> {
  final int id;
  final int bookId;
  final int lessonId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String mode;
  final int sentencesPlayed;
  const StudySession({
    required this.id,
    required this.bookId,
    required this.lessonId,
    required this.startedAt,
    this.endedAt,
    required this.mode,
    required this.sentencesPlayed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['mode'] = Variable<String>(mode);
    map['sentences_played'] = Variable<int>(sentencesPlayed);
    return map;
  }

  StudySessionsCompanion toCompanion(bool nullToAbsent) {
    return StudySessionsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      mode: Value(mode),
      sentencesPlayed: Value(sentencesPlayed),
    );
  }

  factory StudySession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudySession(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      mode: serializer.fromJson<String>(json['mode']),
      sentencesPlayed: serializer.fromJson<int>(json['sentencesPlayed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'mode': serializer.toJson<String>(mode),
      'sentencesPlayed': serializer.toJson<int>(sentencesPlayed),
    };
  }

  StudySession copyWith({
    int? id,
    int? bookId,
    int? lessonId,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    String? mode,
    int? sentencesPlayed,
  }) => StudySession(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    mode: mode ?? this.mode,
    sentencesPlayed: sentencesPlayed ?? this.sentencesPlayed,
  );
  StudySession copyWithCompanion(StudySessionsCompanion data) {
    return StudySession(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      sentencesPlayed: data.sentencesPlayed.present
          ? data.sentencesPlayed.value
          : this.sentencesPlayed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudySession(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('sentencesPlayed: $sentencesPlayed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    lessonId,
    startedAt,
    endedAt,
    mode,
    sentencesPlayed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudySession &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.mode == this.mode &&
          other.sentencesPlayed == this.sentencesPlayed);
}

class StudySessionsCompanion extends UpdateCompanion<StudySession> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<String> mode;
  final Value<int> sentencesPlayed;
  const StudySessionsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.sentencesPlayed = const Value.absent(),
  });
  StudySessionsCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int lessonId,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required String mode,
    this.sentencesPlayed = const Value.absent(),
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       startedAt = Value(startedAt),
       mode = Value(mode);
  static Insertable<StudySession> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<String>? mode,
    Expression<int>? sentencesPlayed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (mode != null) 'mode': mode,
      if (sentencesPlayed != null) 'sentences_played': sentencesPlayed,
    });
  }

  StudySessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<String>? mode,
    Value<int>? sentencesPlayed,
  }) {
    return StudySessionsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      mode: mode ?? this.mode,
      sentencesPlayed: sentencesPlayed ?? this.sentencesPlayed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (sentencesPlayed.present) {
      map['sentences_played'] = Variable<int>(sentencesPlayed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudySessionsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('sentencesPlayed: $sentencesPlayed')
          ..write(')'))
        .toString();
  }
}

class $WordReviewTable extends WordReview
    with TableInfo<$WordReviewTable, WordReviewData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordReviewTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easeMeta = const VerificationMeta('ease');
  @override
  late final GeneratedColumn<double> ease = GeneratedColumn<double>(
    'ease',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<double> intervalDays = GeneratedColumn<double>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastGradeMeta = const VerificationMeta(
    'lastGrade',
  );
  @override
  late final GeneratedColumn<int> lastGrade = GeneratedColumn<int>(
    'last_grade',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    ease,
    intervalDays,
    dueAt,
    reps,
    lapses,
    lastGrade,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_review';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordReviewData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('ease')) {
      context.handle(
        _easeMeta,
        ease.isAcceptableOrUnknown(data['ease']!, _easeMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_grade')) {
      context.handle(
        _lastGradeMeta,
        lastGrade.isAcceptableOrUnknown(data['last_grade']!, _lastGradeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  WordReviewData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordReviewData(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      ease: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_days'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_grade'],
      ),
    );
  }

  @override
  $WordReviewTable createAlias(String alias) {
    return $WordReviewTable(attachedDatabase, alias);
  }
}

class WordReviewData extends DataClass implements Insertable<WordReviewData> {
  final int wordId;
  final double ease;
  final double intervalDays;
  final DateTime? dueAt;
  final int reps;
  final int lapses;
  final int? lastGrade;
  const WordReviewData({
    required this.wordId,
    required this.ease,
    required this.intervalDays,
    this.dueAt,
    required this.reps,
    required this.lapses,
    this.lastGrade,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<int>(wordId);
    map['ease'] = Variable<double>(ease);
    map['interval_days'] = Variable<double>(intervalDays);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastGrade != null) {
      map['last_grade'] = Variable<int>(lastGrade);
    }
    return map;
  }

  WordReviewCompanion toCompanion(bool nullToAbsent) {
    return WordReviewCompanion(
      wordId: Value(wordId),
      ease: Value(ease),
      intervalDays: Value(intervalDays),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      reps: Value(reps),
      lapses: Value(lapses),
      lastGrade: lastGrade == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGrade),
    );
  }

  factory WordReviewData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordReviewData(
      wordId: serializer.fromJson<int>(json['wordId']),
      ease: serializer.fromJson<double>(json['ease']),
      intervalDays: serializer.fromJson<double>(json['intervalDays']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastGrade: serializer.fromJson<int?>(json['lastGrade']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<int>(wordId),
      'ease': serializer.toJson<double>(ease),
      'intervalDays': serializer.toJson<double>(intervalDays),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'lastGrade': serializer.toJson<int?>(lastGrade),
    };
  }

  WordReviewData copyWith({
    int? wordId,
    double? ease,
    double? intervalDays,
    Value<DateTime?> dueAt = const Value.absent(),
    int? reps,
    int? lapses,
    Value<int?> lastGrade = const Value.absent(),
  }) => WordReviewData(
    wordId: wordId ?? this.wordId,
    ease: ease ?? this.ease,
    intervalDays: intervalDays ?? this.intervalDays,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    lastGrade: lastGrade.present ? lastGrade.value : this.lastGrade,
  );
  WordReviewData copyWithCompanion(WordReviewCompanion data) {
    return WordReviewData(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      ease: data.ease.present ? data.ease.value : this.ease,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastGrade: data.lastGrade.present ? data.lastGrade.value : this.lastGrade,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordReviewData(')
          ..write('wordId: $wordId, ')
          ..write('ease: $ease, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('dueAt: $dueAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastGrade: $lastGrade')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(wordId, ease, intervalDays, dueAt, reps, lapses, lastGrade);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordReviewData &&
          other.wordId == this.wordId &&
          other.ease == this.ease &&
          other.intervalDays == this.intervalDays &&
          other.dueAt == this.dueAt &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.lastGrade == this.lastGrade);
}

class WordReviewCompanion extends UpdateCompanion<WordReviewData> {
  final Value<int> wordId;
  final Value<double> ease;
  final Value<double> intervalDays;
  final Value<DateTime?> dueAt;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int?> lastGrade;
  const WordReviewCompanion({
    this.wordId = const Value.absent(),
    this.ease = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastGrade = const Value.absent(),
  });
  WordReviewCompanion.insert({
    this.wordId = const Value.absent(),
    this.ease = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastGrade = const Value.absent(),
  });
  static Insertable<WordReviewData> custom({
    Expression<int>? wordId,
    Expression<double>? ease,
    Expression<double>? intervalDays,
    Expression<DateTime>? dueAt,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? lastGrade,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (ease != null) 'ease': ease,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (dueAt != null) 'due_at': dueAt,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (lastGrade != null) 'last_grade': lastGrade,
    });
  }

  WordReviewCompanion copyWith({
    Value<int>? wordId,
    Value<double>? ease,
    Value<double>? intervalDays,
    Value<DateTime?>? dueAt,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int?>? lastGrade,
  }) {
    return WordReviewCompanion(
      wordId: wordId ?? this.wordId,
      ease: ease ?? this.ease,
      intervalDays: intervalDays ?? this.intervalDays,
      dueAt: dueAt ?? this.dueAt,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      lastGrade: lastGrade ?? this.lastGrade,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (ease.present) {
      map['ease'] = Variable<double>(ease.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<double>(intervalDays.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastGrade.present) {
      map['last_grade'] = Variable<int>(lastGrade.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordReviewCompanion(')
          ..write('wordId: $wordId, ')
          ..write('ease: $ease, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('dueAt: $dueAt, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastGrade: $lastGrade')
          ..write(')'))
        .toString();
  }
}

class $PracticeAttemptsTable extends PracticeAttempts
    with TableInfo<$PracticeAttemptsTable, PracticeAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refTypeMeta = const VerificationMeta(
    'refType',
  );
  @override
  late final GeneratedColumn<String> refType = GeneratedColumn<String>(
    'ref_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refKeyMeta = const VerificationMeta('refKey');
  @override
  late final GeneratedColumn<String> refKey = GeneratedColumn<String>(
    'ref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
    'user_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    refType,
    refKey,
    isCorrect,
    score,
    userAnswer,
    createdAt,
    durationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PracticeAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref_type')) {
      context.handle(
        _refTypeMeta,
        refType.isAcceptableOrUnknown(data['ref_type']!, _refTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_refTypeMeta);
    }
    if (data.containsKey('ref_key')) {
      context.handle(
        _refKeyMeta,
        refKey.isAcceptableOrUnknown(data['ref_key']!, _refKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_refKeyMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PracticeAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      refType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_type'],
      )!,
      refKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_key'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
    );
  }

  @override
  $PracticeAttemptsTable createAlias(String alias) {
    return $PracticeAttemptsTable(attachedDatabase, alias);
  }
}

class PracticeAttempt extends DataClass implements Insertable<PracticeAttempt> {
  final int id;
  final String kind;
  final String refType;
  final String refKey;
  final bool? isCorrect;
  final double? score;
  final String? userAnswer;
  final DateTime createdAt;
  final int? durationMs;
  const PracticeAttempt({
    required this.id,
    required this.kind,
    required this.refType,
    required this.refKey,
    this.isCorrect,
    this.score,
    this.userAnswer,
    required this.createdAt,
    this.durationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['ref_type'] = Variable<String>(refType);
    map['ref_key'] = Variable<String>(refKey);
    if (!nullToAbsent || isCorrect != null) {
      map['is_correct'] = Variable<bool>(isCorrect);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    if (!nullToAbsent || userAnswer != null) {
      map['user_answer'] = Variable<String>(userAnswer);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    return map;
  }

  PracticeAttemptsCompanion toCompanion(bool nullToAbsent) {
    return PracticeAttemptsCompanion(
      id: Value(id),
      kind: Value(kind),
      refType: Value(refType),
      refKey: Value(refKey),
      isCorrect: isCorrect == null && nullToAbsent
          ? const Value.absent()
          : Value(isCorrect),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      userAnswer: userAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswer),
      createdAt: Value(createdAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
    );
  }

  factory PracticeAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeAttempt(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      refType: serializer.fromJson<String>(json['refType']),
      refKey: serializer.fromJson<String>(json['refKey']),
      isCorrect: serializer.fromJson<bool?>(json['isCorrect']),
      score: serializer.fromJson<double?>(json['score']),
      userAnswer: serializer.fromJson<String?>(json['userAnswer']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'refType': serializer.toJson<String>(refType),
      'refKey': serializer.toJson<String>(refKey),
      'isCorrect': serializer.toJson<bool?>(isCorrect),
      'score': serializer.toJson<double?>(score),
      'userAnswer': serializer.toJson<String?>(userAnswer),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'durationMs': serializer.toJson<int?>(durationMs),
    };
  }

  PracticeAttempt copyWith({
    int? id,
    String? kind,
    String? refType,
    String? refKey,
    Value<bool?> isCorrect = const Value.absent(),
    Value<double?> score = const Value.absent(),
    Value<String?> userAnswer = const Value.absent(),
    DateTime? createdAt,
    Value<int?> durationMs = const Value.absent(),
  }) => PracticeAttempt(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    refType: refType ?? this.refType,
    refKey: refKey ?? this.refKey,
    isCorrect: isCorrect.present ? isCorrect.value : this.isCorrect,
    score: score.present ? score.value : this.score,
    userAnswer: userAnswer.present ? userAnswer.value : this.userAnswer,
    createdAt: createdAt ?? this.createdAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
  );
  PracticeAttempt copyWithCompanion(PracticeAttemptsCompanion data) {
    return PracticeAttempt(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      refType: data.refType.present ? data.refType.value : this.refType,
      refKey: data.refKey.present ? data.refKey.value : this.refKey,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      score: data.score.present ? data.score.value : this.score,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeAttempt(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refType: $refType, ')
          ..write('refKey: $refKey, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    refType,
    refKey,
    isCorrect,
    score,
    userAnswer,
    createdAt,
    durationMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeAttempt &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.refType == this.refType &&
          other.refKey == this.refKey &&
          other.isCorrect == this.isCorrect &&
          other.score == this.score &&
          other.userAnswer == this.userAnswer &&
          other.createdAt == this.createdAt &&
          other.durationMs == this.durationMs);
}

class PracticeAttemptsCompanion extends UpdateCompanion<PracticeAttempt> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> refType;
  final Value<String> refKey;
  final Value<bool?> isCorrect;
  final Value<double?> score;
  final Value<String?> userAnswer;
  final Value<DateTime> createdAt;
  final Value<int?> durationMs;
  const PracticeAttemptsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.refType = const Value.absent(),
    this.refKey = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.score = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.durationMs = const Value.absent(),
  });
  PracticeAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String refType,
    required String refKey,
    this.isCorrect = const Value.absent(),
    this.score = const Value.absent(),
    this.userAnswer = const Value.absent(),
    required DateTime createdAt,
    this.durationMs = const Value.absent(),
  }) : kind = Value(kind),
       refType = Value(refType),
       refKey = Value(refKey),
       createdAt = Value(createdAt);
  static Insertable<PracticeAttempt> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? refType,
    Expression<String>? refKey,
    Expression<bool>? isCorrect,
    Expression<double>? score,
    Expression<String>? userAnswer,
    Expression<DateTime>? createdAt,
    Expression<int>? durationMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (refType != null) 'ref_type': refType,
      if (refKey != null) 'ref_key': refKey,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (score != null) 'score': score,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (createdAt != null) 'created_at': createdAt,
      if (durationMs != null) 'duration_ms': durationMs,
    });
  }

  PracticeAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? refType,
    Value<String>? refKey,
    Value<bool?>? isCorrect,
    Value<double?>? score,
    Value<String?>? userAnswer,
    Value<DateTime>? createdAt,
    Value<int?>? durationMs,
  }) {
    return PracticeAttemptsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      refType: refType ?? this.refType,
      refKey: refKey ?? this.refKey,
      isCorrect: isCorrect ?? this.isCorrect,
      score: score ?? this.score,
      userAnswer: userAnswer ?? this.userAnswer,
      createdAt: createdAt ?? this.createdAt,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (refType.present) {
      map['ref_type'] = Variable<String>(refType.value);
    }
    if (refKey.present) {
      map['ref_key'] = Variable<String>(refKey.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refType: $refType, ')
          ..write('refKey: $refKey, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }
}

class $WrongQuestionsTable extends WrongQuestions
    with TableInfo<$WrongQuestionsTable, WrongQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WrongQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refTypeMeta = const VerificationMeta(
    'refType',
  );
  @override
  late final GeneratedColumn<String> refType = GeneratedColumn<String>(
    'ref_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refKeyMeta = const VerificationMeta('refKey');
  @override
  late final GeneratedColumn<String> refKey = GeneratedColumn<String>(
    'ref_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastWrongAtMeta = const VerificationMeta(
    'lastWrongAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWrongAt = GeneratedColumn<DateTime>(
    'last_wrong_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    refType,
    refKey,
    payloadJson,
    wrongCount,
    lastWrongAt,
    resolvedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wrong_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WrongQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref_type')) {
      context.handle(
        _refTypeMeta,
        refType.isAcceptableOrUnknown(data['ref_type']!, _refTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_refTypeMeta);
    }
    if (data.containsKey('ref_key')) {
      context.handle(
        _refKeyMeta,
        refKey.isAcceptableOrUnknown(data['ref_key']!, _refKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_refKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    }
    if (data.containsKey('last_wrong_at')) {
      context.handle(
        _lastWrongAtMeta,
        lastWrongAt.isAcceptableOrUnknown(
          data['last_wrong_at']!,
          _lastWrongAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastWrongAtMeta);
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WrongQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WrongQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      refType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_type'],
      )!,
      refKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
      lastWrongAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_wrong_at'],
      )!,
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
    );
  }

  @override
  $WrongQuestionsTable createAlias(String alias) {
    return $WrongQuestionsTable(attachedDatabase, alias);
  }
}

class WrongQuestion extends DataClass implements Insertable<WrongQuestion> {
  final int id;
  final String kind;
  final String refType;
  final String refKey;
  final String payloadJson;
  final int wrongCount;
  final DateTime lastWrongAt;
  final DateTime? resolvedAt;
  const WrongQuestion({
    required this.id,
    required this.kind,
    required this.refType,
    required this.refKey,
    required this.payloadJson,
    required this.wrongCount,
    required this.lastWrongAt,
    this.resolvedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['ref_type'] = Variable<String>(refType);
    map['ref_key'] = Variable<String>(refKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['last_wrong_at'] = Variable<DateTime>(lastWrongAt);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  WrongQuestionsCompanion toCompanion(bool nullToAbsent) {
    return WrongQuestionsCompanion(
      id: Value(id),
      kind: Value(kind),
      refType: Value(refType),
      refKey: Value(refKey),
      payloadJson: Value(payloadJson),
      wrongCount: Value(wrongCount),
      lastWrongAt: Value(lastWrongAt),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory WrongQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WrongQuestion(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      refType: serializer.fromJson<String>(json['refType']),
      refKey: serializer.fromJson<String>(json['refKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      lastWrongAt: serializer.fromJson<DateTime>(json['lastWrongAt']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'refType': serializer.toJson<String>(refType),
      'refKey': serializer.toJson<String>(refKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'lastWrongAt': serializer.toJson<DateTime>(lastWrongAt),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  WrongQuestion copyWith({
    int? id,
    String? kind,
    String? refType,
    String? refKey,
    String? payloadJson,
    int? wrongCount,
    DateTime? lastWrongAt,
    Value<DateTime?> resolvedAt = const Value.absent(),
  }) => WrongQuestion(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    refType: refType ?? this.refType,
    refKey: refKey ?? this.refKey,
    payloadJson: payloadJson ?? this.payloadJson,
    wrongCount: wrongCount ?? this.wrongCount,
    lastWrongAt: lastWrongAt ?? this.lastWrongAt,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
  );
  WrongQuestion copyWithCompanion(WrongQuestionsCompanion data) {
    return WrongQuestion(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      refType: data.refType.present ? data.refType.value : this.refType,
      refKey: data.refKey.present ? data.refKey.value : this.refKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
      lastWrongAt: data.lastWrongAt.present
          ? data.lastWrongAt.value
          : this.lastWrongAt,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WrongQuestion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refType: $refType, ')
          ..write('refKey: $refKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lastWrongAt: $lastWrongAt, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    refType,
    refKey,
    payloadJson,
    wrongCount,
    lastWrongAt,
    resolvedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WrongQuestion &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.refType == this.refType &&
          other.refKey == this.refKey &&
          other.payloadJson == this.payloadJson &&
          other.wrongCount == this.wrongCount &&
          other.lastWrongAt == this.lastWrongAt &&
          other.resolvedAt == this.resolvedAt);
}

class WrongQuestionsCompanion extends UpdateCompanion<WrongQuestion> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> refType;
  final Value<String> refKey;
  final Value<String> payloadJson;
  final Value<int> wrongCount;
  final Value<DateTime> lastWrongAt;
  final Value<DateTime?> resolvedAt;
  const WrongQuestionsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.refType = const Value.absent(),
    this.refKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.lastWrongAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
  });
  WrongQuestionsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String refType,
    required String refKey,
    required String payloadJson,
    this.wrongCount = const Value.absent(),
    required DateTime lastWrongAt,
    this.resolvedAt = const Value.absent(),
  }) : kind = Value(kind),
       refType = Value(refType),
       refKey = Value(refKey),
       payloadJson = Value(payloadJson),
       lastWrongAt = Value(lastWrongAt);
  static Insertable<WrongQuestion> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? refType,
    Expression<String>? refKey,
    Expression<String>? payloadJson,
    Expression<int>? wrongCount,
    Expression<DateTime>? lastWrongAt,
    Expression<DateTime>? resolvedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (refType != null) 'ref_type': refType,
      if (refKey != null) 'ref_key': refKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (lastWrongAt != null) 'last_wrong_at': lastWrongAt,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
    });
  }

  WrongQuestionsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? refType,
    Value<String>? refKey,
    Value<String>? payloadJson,
    Value<int>? wrongCount,
    Value<DateTime>? lastWrongAt,
    Value<DateTime?>? resolvedAt,
  }) {
    return WrongQuestionsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      refType: refType ?? this.refType,
      refKey: refKey ?? this.refKey,
      payloadJson: payloadJson ?? this.payloadJson,
      wrongCount: wrongCount ?? this.wrongCount,
      lastWrongAt: lastWrongAt ?? this.lastWrongAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (refType.present) {
      map['ref_type'] = Variable<String>(refType.value);
    }
    if (refKey.present) {
      map['ref_key'] = Variable<String>(refKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (lastWrongAt.present) {
      map['last_wrong_at'] = Variable<DateTime>(lastWrongAt.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WrongQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('refType: $refType, ')
          ..write('refKey: $refKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lastWrongAt: $lastWrongAt, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }
}

class $PracticeSessionsTable extends PracticeSessions
    with TableInfo<$PracticeSessionsTable, PracticeSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    startedAt,
    finishedAt,
    total,
    correct,
    score,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PracticeSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PracticeSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
    );
  }

  @override
  $PracticeSessionsTable createAlias(String alias) {
    return $PracticeSessionsTable(attachedDatabase, alias);
  }
}

class PracticeSession extends DataClass implements Insertable<PracticeSession> {
  final int id;
  final String type;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int total;
  final int correct;
  final double? score;
  const PracticeSession({
    required this.id,
    required this.type,
    required this.startedAt,
    this.finishedAt,
    required this.total,
    required this.correct,
    this.score,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['total'] = Variable<int>(total);
    map['correct'] = Variable<int>(correct);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    return map;
  }

  PracticeSessionsCompanion toCompanion(bool nullToAbsent) {
    return PracticeSessionsCompanion(
      id: Value(id),
      type: Value(type),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      total: Value(total),
      correct: Value(correct),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
    );
  }

  factory PracticeSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeSession(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      total: serializer.fromJson<int>(json['total']),
      correct: serializer.fromJson<int>(json['correct']),
      score: serializer.fromJson<double?>(json['score']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'total': serializer.toJson<int>(total),
      'correct': serializer.toJson<int>(correct),
      'score': serializer.toJson<double?>(score),
    };
  }

  PracticeSession copyWith({
    int? id,
    String? type,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    int? total,
    int? correct,
    Value<double?> score = const Value.absent(),
  }) => PracticeSession(
    id: id ?? this.id,
    type: type ?? this.type,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    total: total ?? this.total,
    correct: correct ?? this.correct,
    score: score.present ? score.value : this.score,
  );
  PracticeSession copyWithCompanion(PracticeSessionsCompanion data) {
    return PracticeSession(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      total: data.total.present ? data.total.value : this.total,
      correct: data.correct.present ? data.correct.value : this.correct,
      score: data.score.present ? data.score.value : this.score,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSession(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('total: $total, ')
          ..write('correct: $correct, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, startedAt, finishedAt, total, correct, score);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeSession &&
          other.id == this.id &&
          other.type == this.type &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.total == this.total &&
          other.correct == this.correct &&
          other.score == this.score);
}

class PracticeSessionsCompanion extends UpdateCompanion<PracticeSession> {
  final Value<int> id;
  final Value<String> type;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> total;
  final Value<int> correct;
  final Value<double?> score;
  const PracticeSessionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.total = const Value.absent(),
    this.correct = const Value.absent(),
    this.score = const Value.absent(),
  });
  PracticeSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    this.total = const Value.absent(),
    this.correct = const Value.absent(),
    this.score = const Value.absent(),
  }) : type = Value(type),
       startedAt = Value(startedAt);
  static Insertable<PracticeSession> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? total,
    Expression<int>? correct,
    Expression<double>? score,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (total != null) 'total': total,
      if (correct != null) 'correct': correct,
      if (score != null) 'score': score,
    });
  }

  PracticeSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int>? total,
    Value<int>? correct,
    Value<double?>? score,
  }) {
    return PracticeSessionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      total: total ?? this.total,
      correct: correct ?? this.correct,
      score: score ?? this.score,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSessionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('total: $total, ')
          ..write('correct: $correct, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }
}

class $ShadowingRecordsTable extends ShadowingRecords
    with TableInfo<$ShadowingRecordsTable, ShadowingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShadowingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceSeqMeta = const VerificationMeta(
    'sentenceSeq',
  );
  @override
  late final GeneratedColumn<int> sentenceSeq = GeneratedColumn<int>(
    'sentence_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailJsonMeta = const VerificationMeta(
    'detailJson',
  );
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
    'detail_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    lessonId,
    sentenceSeq,
    score,
    detailJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shadowing_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShadowingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('sentence_seq')) {
      context.handle(
        _sentenceSeqMeta,
        sentenceSeq.isAcceptableOrUnknown(
          data['sentence_seq']!,
          _sentenceSeqMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sentenceSeqMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('detail_json')) {
      context.handle(
        _detailJsonMeta,
        detailJson.isAcceptableOrUnknown(data['detail_json']!, _detailJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_detailJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShadowingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShadowingRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      sentenceSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sentence_seq'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      detailJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ShadowingRecordsTable createAlias(String alias) {
    return $ShadowingRecordsTable(attachedDatabase, alias);
  }
}

class ShadowingRecord extends DataClass implements Insertable<ShadowingRecord> {
  final int id;
  final int bookId;
  final int lessonId;
  final int sentenceSeq;
  final double score;
  final String detailJson;
  final DateTime createdAt;
  const ShadowingRecord({
    required this.id,
    required this.bookId,
    required this.lessonId,
    required this.sentenceSeq,
    required this.score,
    required this.detailJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['sentence_seq'] = Variable<int>(sentenceSeq);
    map['score'] = Variable<double>(score);
    map['detail_json'] = Variable<String>(detailJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ShadowingRecordsCompanion toCompanion(bool nullToAbsent) {
    return ShadowingRecordsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      lessonId: Value(lessonId),
      sentenceSeq: Value(sentenceSeq),
      score: Value(score),
      detailJson: Value(detailJson),
      createdAt: Value(createdAt),
    );
  }

  factory ShadowingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShadowingRecord(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      sentenceSeq: serializer.fromJson<int>(json['sentenceSeq']),
      score: serializer.fromJson<double>(json['score']),
      detailJson: serializer.fromJson<String>(json['detailJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'lessonId': serializer.toJson<int>(lessonId),
      'sentenceSeq': serializer.toJson<int>(sentenceSeq),
      'score': serializer.toJson<double>(score),
      'detailJson': serializer.toJson<String>(detailJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ShadowingRecord copyWith({
    int? id,
    int? bookId,
    int? lessonId,
    int? sentenceSeq,
    double? score,
    String? detailJson,
    DateTime? createdAt,
  }) => ShadowingRecord(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    lessonId: lessonId ?? this.lessonId,
    sentenceSeq: sentenceSeq ?? this.sentenceSeq,
    score: score ?? this.score,
    detailJson: detailJson ?? this.detailJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ShadowingRecord copyWithCompanion(ShadowingRecordsCompanion data) {
    return ShadowingRecord(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      sentenceSeq: data.sentenceSeq.present
          ? data.sentenceSeq.value
          : this.sentenceSeq,
      score: data.score.present ? data.score.value : this.score,
      detailJson: data.detailJson.present
          ? data.detailJson.value
          : this.detailJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShadowingRecord(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('sentenceSeq: $sentenceSeq, ')
          ..write('score: $score, ')
          ..write('detailJson: $detailJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    lessonId,
    sentenceSeq,
    score,
    detailJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShadowingRecord &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.sentenceSeq == this.sentenceSeq &&
          other.score == this.score &&
          other.detailJson == this.detailJson &&
          other.createdAt == this.createdAt);
}

class ShadowingRecordsCompanion extends UpdateCompanion<ShadowingRecord> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> lessonId;
  final Value<int> sentenceSeq;
  final Value<double> score;
  final Value<String> detailJson;
  final Value<DateTime> createdAt;
  const ShadowingRecordsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.sentenceSeq = const Value.absent(),
    this.score = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ShadowingRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int lessonId,
    required int sentenceSeq,
    required double score,
    required String detailJson,
    required DateTime createdAt,
  }) : bookId = Value(bookId),
       lessonId = Value(lessonId),
       sentenceSeq = Value(sentenceSeq),
       score = Value(score),
       detailJson = Value(detailJson),
       createdAt = Value(createdAt);
  static Insertable<ShadowingRecord> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<int>? sentenceSeq,
    Expression<double>? score,
    Expression<String>? detailJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (sentenceSeq != null) 'sentence_seq': sentenceSeq,
      if (score != null) 'score': score,
      if (detailJson != null) 'detail_json': detailJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ShadowingRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? bookId,
    Value<int>? lessonId,
    Value<int>? sentenceSeq,
    Value<double>? score,
    Value<String>? detailJson,
    Value<DateTime>? createdAt,
  }) {
    return ShadowingRecordsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      sentenceSeq: sentenceSeq ?? this.sentenceSeq,
      score: score ?? this.score,
      detailJson: detailJson ?? this.detailJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (sentenceSeq.present) {
      map['sentence_seq'] = Variable<int>(sentenceSeq.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShadowingRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('sentenceSeq: $sentenceSeq, ')
          ..write('score: $score, ')
          ..write('detailJson: $detailJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadRecordsTable extends DownloadRecords
    with TableInfo<$DownloadRecordsTable, DownloadRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packKeyMeta = const VerificationMeta(
    'packKey',
  );
  @override
  late final GeneratedColumn<String> packKey = GeneratedColumn<String>(
    'pack_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataVersionMeta = const VerificationMeta(
    'dataVersion',
  );
  @override
  late final GeneratedColumn<int> dataVersion = GeneratedColumn<int>(
    'data_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packKey,
    bookId,
    dataVersion,
    source,
    status,
    localPath,
    sha256,
    importedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pack_key')) {
      context.handle(
        _packKeyMeta,
        packKey.isAcceptableOrUnknown(data['pack_key']!, _packKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_packKeyMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('data_version')) {
      context.handle(
        _dataVersionMeta,
        dataVersion.isAcceptableOrUnknown(
          data['data_version']!,
          _dataVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataVersionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packKey};
  @override
  DownloadRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadRecord(
      packKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_key'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      dataVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}data_version'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      ),
    );
  }

  @override
  $DownloadRecordsTable createAlias(String alias) {
    return $DownloadRecordsTable(attachedDatabase, alias);
  }
}

class DownloadRecord extends DataClass implements Insertable<DownloadRecord> {
  final String packKey;
  final int? bookId;
  final int dataVersion;
  final String source;
  final String status;
  final String? localPath;
  final String? sha256;
  final DateTime? importedAt;
  const DownloadRecord({
    required this.packKey,
    this.bookId,
    required this.dataVersion,
    required this.source,
    required this.status,
    this.localPath,
    this.sha256,
    this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pack_key'] = Variable<String>(packKey);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['data_version'] = Variable<int>(dataVersion);
    map['source'] = Variable<String>(source);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || importedAt != null) {
      map['imported_at'] = Variable<DateTime>(importedAt);
    }
    return map;
  }

  DownloadRecordsCompanion toCompanion(bool nullToAbsent) {
    return DownloadRecordsCompanion(
      packKey: Value(packKey),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      dataVersion: Value(dataVersion),
      source: Value(source),
      status: Value(status),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      sha256: sha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256),
      importedAt: importedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(importedAt),
    );
  }

  factory DownloadRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadRecord(
      packKey: serializer.fromJson<String>(json['packKey']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      dataVersion: serializer.fromJson<int>(json['dataVersion']),
      source: serializer.fromJson<String>(json['source']),
      status: serializer.fromJson<String>(json['status']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      importedAt: serializer.fromJson<DateTime?>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packKey': serializer.toJson<String>(packKey),
      'bookId': serializer.toJson<int?>(bookId),
      'dataVersion': serializer.toJson<int>(dataVersion),
      'source': serializer.toJson<String>(source),
      'status': serializer.toJson<String>(status),
      'localPath': serializer.toJson<String?>(localPath),
      'sha256': serializer.toJson<String?>(sha256),
      'importedAt': serializer.toJson<DateTime?>(importedAt),
    };
  }

  DownloadRecord copyWith({
    String? packKey,
    Value<int?> bookId = const Value.absent(),
    int? dataVersion,
    String? source,
    String? status,
    Value<String?> localPath = const Value.absent(),
    Value<String?> sha256 = const Value.absent(),
    Value<DateTime?> importedAt = const Value.absent(),
  }) => DownloadRecord(
    packKey: packKey ?? this.packKey,
    bookId: bookId.present ? bookId.value : this.bookId,
    dataVersion: dataVersion ?? this.dataVersion,
    source: source ?? this.source,
    status: status ?? this.status,
    localPath: localPath.present ? localPath.value : this.localPath,
    sha256: sha256.present ? sha256.value : this.sha256,
    importedAt: importedAt.present ? importedAt.value : this.importedAt,
  );
  DownloadRecord copyWithCompanion(DownloadRecordsCompanion data) {
    return DownloadRecord(
      packKey: data.packKey.present ? data.packKey.value : this.packKey,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      dataVersion: data.dataVersion.present
          ? data.dataVersion.value
          : this.dataVersion,
      source: data.source.present ? data.source.value : this.source,
      status: data.status.present ? data.status.value : this.status,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRecord(')
          ..write('packKey: $packKey, ')
          ..write('bookId: $bookId, ')
          ..write('dataVersion: $dataVersion, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('localPath: $localPath, ')
          ..write('sha256: $sha256, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packKey,
    bookId,
    dataVersion,
    source,
    status,
    localPath,
    sha256,
    importedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadRecord &&
          other.packKey == this.packKey &&
          other.bookId == this.bookId &&
          other.dataVersion == this.dataVersion &&
          other.source == this.source &&
          other.status == this.status &&
          other.localPath == this.localPath &&
          other.sha256 == this.sha256 &&
          other.importedAt == this.importedAt);
}

class DownloadRecordsCompanion extends UpdateCompanion<DownloadRecord> {
  final Value<String> packKey;
  final Value<int?> bookId;
  final Value<int> dataVersion;
  final Value<String> source;
  final Value<String> status;
  final Value<String?> localPath;
  final Value<String?> sha256;
  final Value<DateTime?> importedAt;
  final Value<int> rowid;
  const DownloadRecordsCompanion({
    this.packKey = const Value.absent(),
    this.bookId = const Value.absent(),
    this.dataVersion = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.localPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadRecordsCompanion.insert({
    required String packKey,
    this.bookId = const Value.absent(),
    required int dataVersion,
    required String source,
    required String status,
    this.localPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packKey = Value(packKey),
       dataVersion = Value(dataVersion),
       source = Value(source),
       status = Value(status);
  static Insertable<DownloadRecord> custom({
    Expression<String>? packKey,
    Expression<int>? bookId,
    Expression<int>? dataVersion,
    Expression<String>? source,
    Expression<String>? status,
    Expression<String>? localPath,
    Expression<String>? sha256,
    Expression<DateTime>? importedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packKey != null) 'pack_key': packKey,
      if (bookId != null) 'book_id': bookId,
      if (dataVersion != null) 'data_version': dataVersion,
      if (source != null) 'source': source,
      if (status != null) 'status': status,
      if (localPath != null) 'local_path': localPath,
      if (sha256 != null) 'sha256': sha256,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadRecordsCompanion copyWith({
    Value<String>? packKey,
    Value<int?>? bookId,
    Value<int>? dataVersion,
    Value<String>? source,
    Value<String>? status,
    Value<String?>? localPath,
    Value<String?>? sha256,
    Value<DateTime?>? importedAt,
    Value<int>? rowid,
  }) {
    return DownloadRecordsCompanion(
      packKey: packKey ?? this.packKey,
      bookId: bookId ?? this.bookId,
      dataVersion: dataVersion ?? this.dataVersion,
      source: source ?? this.source,
      status: status ?? this.status,
      localPath: localPath ?? this.localPath,
      sha256: sha256 ?? this.sha256,
      importedAt: importedAt ?? this.importedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packKey.present) {
      map['pack_key'] = Variable<String>(packKey.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (dataVersion.present) {
      map['data_version'] = Variable<int>(dataVersion.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRecordsCompanion(')
          ..write('packKey: $packKey, ')
          ..write('bookId: $bookId, ')
          ..write('dataVersion: $dataVersion, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('localPath: $localPath, ')
          ..write('sha256: $sha256, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AsrModelsTable extends AsrModels
    with TableInfo<$AsrModelsTable, AsrModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AsrModelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    role,
    version,
    localPath,
    sha256,
    sizeBytes,
    status,
    enabled,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asr_models';
  @override
  VerificationContext validateIntegrity(
    Insertable<AsrModel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AsrModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AsrModel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      ),
    );
  }

  @override
  $AsrModelsTable createAlias(String alias) {
    return $AsrModelsTable(attachedDatabase, alias);
  }
}

class AsrModel extends DataClass implements Insertable<AsrModel> {
  final String id;
  final String role;
  final String version;
  final String? localPath;
  final String? sha256;
  final int? sizeBytes;
  final String status;
  final bool enabled;
  final DateTime? downloadedAt;
  const AsrModel({
    required this.id,
    required this.role,
    required this.version,
    this.localPath,
    this.sha256,
    this.sizeBytes,
    required this.status,
    required this.enabled,
    this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['role'] = Variable<String>(role);
    map['version'] = Variable<String>(version);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['status'] = Variable<String>(status);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || downloadedAt != null) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    }
    return map;
  }

  AsrModelsCompanion toCompanion(bool nullToAbsent) {
    return AsrModelsCompanion(
      id: Value(id),
      role: Value(role),
      version: Value(version),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      sha256: sha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      status: Value(status),
      enabled: Value(enabled),
      downloadedAt: downloadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadedAt),
    );
  }

  factory AsrModel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AsrModel(
      id: serializer.fromJson<String>(json['id']),
      role: serializer.fromJson<String>(json['role']),
      version: serializer.fromJson<String>(json['version']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      status: serializer.fromJson<String>(json['status']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      downloadedAt: serializer.fromJson<DateTime?>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'role': serializer.toJson<String>(role),
      'version': serializer.toJson<String>(version),
      'localPath': serializer.toJson<String?>(localPath),
      'sha256': serializer.toJson<String?>(sha256),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'status': serializer.toJson<String>(status),
      'enabled': serializer.toJson<bool>(enabled),
      'downloadedAt': serializer.toJson<DateTime?>(downloadedAt),
    };
  }

  AsrModel copyWith({
    String? id,
    String? role,
    String? version,
    Value<String?> localPath = const Value.absent(),
    Value<String?> sha256 = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    String? status,
    bool? enabled,
    Value<DateTime?> downloadedAt = const Value.absent(),
  }) => AsrModel(
    id: id ?? this.id,
    role: role ?? this.role,
    version: version ?? this.version,
    localPath: localPath.present ? localPath.value : this.localPath,
    sha256: sha256.present ? sha256.value : this.sha256,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    status: status ?? this.status,
    enabled: enabled ?? this.enabled,
    downloadedAt: downloadedAt.present ? downloadedAt.value : this.downloadedAt,
  );
  AsrModel copyWithCompanion(AsrModelsCompanion data) {
    return AsrModel(
      id: data.id.present ? data.id.value : this.id,
      role: data.role.present ? data.role.value : this.role,
      version: data.version.present ? data.version.value : this.version,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      status: data.status.present ? data.status.value : this.status,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AsrModel(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('version: $version, ')
          ..write('localPath: $localPath, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status, ')
          ..write('enabled: $enabled, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    role,
    version,
    localPath,
    sha256,
    sizeBytes,
    status,
    enabled,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsrModel &&
          other.id == this.id &&
          other.role == this.role &&
          other.version == this.version &&
          other.localPath == this.localPath &&
          other.sha256 == this.sha256 &&
          other.sizeBytes == this.sizeBytes &&
          other.status == this.status &&
          other.enabled == this.enabled &&
          other.downloadedAt == this.downloadedAt);
}

class AsrModelsCompanion extends UpdateCompanion<AsrModel> {
  final Value<String> id;
  final Value<String> role;
  final Value<String> version;
  final Value<String?> localPath;
  final Value<String?> sha256;
  final Value<int?> sizeBytes;
  final Value<String> status;
  final Value<bool> enabled;
  final Value<DateTime?> downloadedAt;
  final Value<int> rowid;
  const AsrModelsCompanion({
    this.id = const Value.absent(),
    this.role = const Value.absent(),
    this.version = const Value.absent(),
    this.localPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.enabled = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AsrModelsCompanion.insert({
    required String id,
    required String role,
    required String version,
    this.localPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required String status,
    this.enabled = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       role = Value(role),
       version = Value(version),
       status = Value(status);
  static Insertable<AsrModel> custom({
    Expression<String>? id,
    Expression<String>? role,
    Expression<String>? version,
    Expression<String>? localPath,
    Expression<String>? sha256,
    Expression<int>? sizeBytes,
    Expression<String>? status,
    Expression<bool>? enabled,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (role != null) 'role': role,
      if (version != null) 'version': version,
      if (localPath != null) 'local_path': localPath,
      if (sha256 != null) 'sha256': sha256,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (status != null) 'status': status,
      if (enabled != null) 'enabled': enabled,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AsrModelsCompanion copyWith({
    Value<String>? id,
    Value<String>? role,
    Value<String>? version,
    Value<String?>? localPath,
    Value<String?>? sha256,
    Value<int?>? sizeBytes,
    Value<String>? status,
    Value<bool>? enabled,
    Value<DateTime?>? downloadedAt,
    Value<int>? rowid,
  }) {
    return AsrModelsCompanion(
      id: id ?? this.id,
      role: role ?? this.role,
      version: version ?? this.version,
      localPath: localPath ?? this.localPath,
      sha256: sha256 ?? this.sha256,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      status: status ?? this.status,
      enabled: enabled ?? this.enabled,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AsrModelsCompanion(')
          ..write('id: $id, ')
          ..write('role: $role, ')
          ..write('version: $version, ')
          ..write('localPath: $localPath, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status, ')
          ..write('enabled: $enabled, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiCacheTable extends AiCache with TableInfo<$AiCacheTable, AiCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, payloadJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AiCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiCacheData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AiCacheTable createAlias(String alias) {
    return $AiCacheTable(attachedDatabase, alias);
  }
}

class AiCacheData extends DataClass implements Insertable<AiCacheData> {
  final String key;
  final String payloadJson;
  final DateTime updatedAt;
  const AiCacheData({
    required this.key,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AiCacheCompanion toCompanion(bool nullToAbsent) {
    return AiCacheCompanion(
      key: Value(key),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory AiCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiCacheData(
      key: serializer.fromJson<String>(json['key']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AiCacheData copyWith({
    String? key,
    String? payloadJson,
    DateTime? updatedAt,
  }) => AiCacheData(
    key: key ?? this.key,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AiCacheData copyWithCompanion(AiCacheCompanion data) {
    return AiCacheData(
      key: data.key.present ? data.key.value : this.key,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheData(')
          ..write('key: $key, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, payloadJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiCacheData &&
          other.key == this.key &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class AiCacheCompanion extends UpdateCompanion<AiCacheData> {
  final Value<String> key;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AiCacheCompanion({
    this.key = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiCacheCompanion.insert({
    required String key,
    required String payloadJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<AiCacheData> custom({
    Expression<String>? key,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiCacheCompanion copyWith({
    Value<String>? key,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AiCacheCompanion(
      key: key ?? this.key,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheCompanion(')
          ..write('key: $key, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordbookTable extends Wordbook
    with TableInfo<$WordbookTable, WordbookData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordbookTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayMeta = const VerificationMeta(
    'display',
  );
  @override
  late final GeneratedColumn<String> display = GeneratedColumn<String>(
    'display',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneticUkMeta = const VerificationMeta(
    'phoneticUk',
  );
  @override
  late final GeneratedColumn<String> phoneticUk = GeneratedColumn<String>(
    'phonetic_uk',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneticUsMeta = const VerificationMeta(
    'phoneticUs',
  );
  @override
  late final GeneratedColumn<String> phoneticUs = GeneratedColumn<String>(
    'phonetic_us',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posMeta = const VerificationMeta('pos');
  @override
  late final GeneratedColumn<String> pos = GeneratedColumn<String>(
    'pos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meaningCnMeta = const VerificationMeta(
    'meaningCn',
  );
  @override
  late final GeneratedColumn<String> meaningCn = GeneratedColumn<String>(
    'meaning_cn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleEnMeta = const VerificationMeta(
    'exampleEn',
  );
  @override
  late final GeneratedColumn<String> exampleEn = GeneratedColumn<String>(
    'example_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleCnMeta = const VerificationMeta(
    'exampleCn',
  );
  @override
  late final GeneratedColumn<String> exampleCn = GeneratedColumn<String>(
    'example_cn',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lemma,
    display,
    phoneticUk,
    phoneticUs,
    pos,
    meaningCn,
    exampleEn,
    exampleCn,
    bookId,
    lessonId,
    wordId,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wordbook';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordbookData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('display')) {
      context.handle(
        _displayMeta,
        display.isAcceptableOrUnknown(data['display']!, _displayMeta),
      );
    } else if (isInserting) {
      context.missing(_displayMeta);
    }
    if (data.containsKey('phonetic_uk')) {
      context.handle(
        _phoneticUkMeta,
        phoneticUk.isAcceptableOrUnknown(data['phonetic_uk']!, _phoneticUkMeta),
      );
    }
    if (data.containsKey('phonetic_us')) {
      context.handle(
        _phoneticUsMeta,
        phoneticUs.isAcceptableOrUnknown(data['phonetic_us']!, _phoneticUsMeta),
      );
    }
    if (data.containsKey('pos')) {
      context.handle(
        _posMeta,
        pos.isAcceptableOrUnknown(data['pos']!, _posMeta),
      );
    }
    if (data.containsKey('meaning_cn')) {
      context.handle(
        _meaningCnMeta,
        meaningCn.isAcceptableOrUnknown(data['meaning_cn']!, _meaningCnMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningCnMeta);
    }
    if (data.containsKey('example_en')) {
      context.handle(
        _exampleEnMeta,
        exampleEn.isAcceptableOrUnknown(data['example_en']!, _exampleEnMeta),
      );
    }
    if (data.containsKey('example_cn')) {
      context.handle(
        _exampleCnMeta,
        exampleCn.isAcceptableOrUnknown(data['example_cn']!, _exampleCnMeta),
      );
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lemma};
  @override
  WordbookData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordbookData(
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      display: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display'],
      )!,
      phoneticUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_uk'],
      ),
      phoneticUs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_us'],
      ),
      pos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pos'],
      ),
      meaningCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_cn'],
      )!,
      exampleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_en'],
      ),
      exampleCn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_cn'],
      ),
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      ),
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WordbookTable createAlias(String alias) {
    return $WordbookTable(attachedDatabase, alias);
  }
}

class WordbookData extends DataClass implements Insertable<WordbookData> {
  final String lemma;
  final String display;
  final String? phoneticUk;
  final String? phoneticUs;
  final String? pos;
  final String meaningCn;
  final String? exampleEn;
  final String? exampleCn;
  final int? bookId;
  final int? lessonId;
  final int? wordId;
  final DateTime addedAt;
  const WordbookData({
    required this.lemma,
    required this.display,
    this.phoneticUk,
    this.phoneticUs,
    this.pos,
    required this.meaningCn,
    this.exampleEn,
    this.exampleCn,
    this.bookId,
    this.lessonId,
    this.wordId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lemma'] = Variable<String>(lemma);
    map['display'] = Variable<String>(display);
    if (!nullToAbsent || phoneticUk != null) {
      map['phonetic_uk'] = Variable<String>(phoneticUk);
    }
    if (!nullToAbsent || phoneticUs != null) {
      map['phonetic_us'] = Variable<String>(phoneticUs);
    }
    if (!nullToAbsent || pos != null) {
      map['pos'] = Variable<String>(pos);
    }
    map['meaning_cn'] = Variable<String>(meaningCn);
    if (!nullToAbsent || exampleEn != null) {
      map['example_en'] = Variable<String>(exampleEn);
    }
    if (!nullToAbsent || exampleCn != null) {
      map['example_cn'] = Variable<String>(exampleCn);
    }
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<int>(lessonId);
    }
    if (!nullToAbsent || wordId != null) {
      map['word_id'] = Variable<int>(wordId);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WordbookCompanion toCompanion(bool nullToAbsent) {
    return WordbookCompanion(
      lemma: Value(lemma),
      display: Value(display),
      phoneticUk: phoneticUk == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneticUk),
      phoneticUs: phoneticUs == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneticUs),
      pos: pos == null && nullToAbsent ? const Value.absent() : Value(pos),
      meaningCn: Value(meaningCn),
      exampleEn: exampleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleEn),
      exampleCn: exampleCn == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleCn),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      wordId: wordId == null && nullToAbsent
          ? const Value.absent()
          : Value(wordId),
      addedAt: Value(addedAt),
    );
  }

  factory WordbookData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordbookData(
      lemma: serializer.fromJson<String>(json['lemma']),
      display: serializer.fromJson<String>(json['display']),
      phoneticUk: serializer.fromJson<String?>(json['phoneticUk']),
      phoneticUs: serializer.fromJson<String?>(json['phoneticUs']),
      pos: serializer.fromJson<String?>(json['pos']),
      meaningCn: serializer.fromJson<String>(json['meaningCn']),
      exampleEn: serializer.fromJson<String?>(json['exampleEn']),
      exampleCn: serializer.fromJson<String?>(json['exampleCn']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      lessonId: serializer.fromJson<int?>(json['lessonId']),
      wordId: serializer.fromJson<int?>(json['wordId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lemma': serializer.toJson<String>(lemma),
      'display': serializer.toJson<String>(display),
      'phoneticUk': serializer.toJson<String?>(phoneticUk),
      'phoneticUs': serializer.toJson<String?>(phoneticUs),
      'pos': serializer.toJson<String?>(pos),
      'meaningCn': serializer.toJson<String>(meaningCn),
      'exampleEn': serializer.toJson<String?>(exampleEn),
      'exampleCn': serializer.toJson<String?>(exampleCn),
      'bookId': serializer.toJson<int?>(bookId),
      'lessonId': serializer.toJson<int?>(lessonId),
      'wordId': serializer.toJson<int?>(wordId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  WordbookData copyWith({
    String? lemma,
    String? display,
    Value<String?> phoneticUk = const Value.absent(),
    Value<String?> phoneticUs = const Value.absent(),
    Value<String?> pos = const Value.absent(),
    String? meaningCn,
    Value<String?> exampleEn = const Value.absent(),
    Value<String?> exampleCn = const Value.absent(),
    Value<int?> bookId = const Value.absent(),
    Value<int?> lessonId = const Value.absent(),
    Value<int?> wordId = const Value.absent(),
    DateTime? addedAt,
  }) => WordbookData(
    lemma: lemma ?? this.lemma,
    display: display ?? this.display,
    phoneticUk: phoneticUk.present ? phoneticUk.value : this.phoneticUk,
    phoneticUs: phoneticUs.present ? phoneticUs.value : this.phoneticUs,
    pos: pos.present ? pos.value : this.pos,
    meaningCn: meaningCn ?? this.meaningCn,
    exampleEn: exampleEn.present ? exampleEn.value : this.exampleEn,
    exampleCn: exampleCn.present ? exampleCn.value : this.exampleCn,
    bookId: bookId.present ? bookId.value : this.bookId,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
    wordId: wordId.present ? wordId.value : this.wordId,
    addedAt: addedAt ?? this.addedAt,
  );
  WordbookData copyWithCompanion(WordbookCompanion data) {
    return WordbookData(
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      display: data.display.present ? data.display.value : this.display,
      phoneticUk: data.phoneticUk.present
          ? data.phoneticUk.value
          : this.phoneticUk,
      phoneticUs: data.phoneticUs.present
          ? data.phoneticUs.value
          : this.phoneticUs,
      pos: data.pos.present ? data.pos.value : this.pos,
      meaningCn: data.meaningCn.present ? data.meaningCn.value : this.meaningCn,
      exampleEn: data.exampleEn.present ? data.exampleEn.value : this.exampleEn,
      exampleCn: data.exampleCn.present ? data.exampleCn.value : this.exampleCn,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordbookData(')
          ..write('lemma: $lemma, ')
          ..write('display: $display, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('pos: $pos, ')
          ..write('meaningCn: $meaningCn, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleCn: $exampleCn, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('wordId: $wordId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    lemma,
    display,
    phoneticUk,
    phoneticUs,
    pos,
    meaningCn,
    exampleEn,
    exampleCn,
    bookId,
    lessonId,
    wordId,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordbookData &&
          other.lemma == this.lemma &&
          other.display == this.display &&
          other.phoneticUk == this.phoneticUk &&
          other.phoneticUs == this.phoneticUs &&
          other.pos == this.pos &&
          other.meaningCn == this.meaningCn &&
          other.exampleEn == this.exampleEn &&
          other.exampleCn == this.exampleCn &&
          other.bookId == this.bookId &&
          other.lessonId == this.lessonId &&
          other.wordId == this.wordId &&
          other.addedAt == this.addedAt);
}

class WordbookCompanion extends UpdateCompanion<WordbookData> {
  final Value<String> lemma;
  final Value<String> display;
  final Value<String?> phoneticUk;
  final Value<String?> phoneticUs;
  final Value<String?> pos;
  final Value<String> meaningCn;
  final Value<String?> exampleEn;
  final Value<String?> exampleCn;
  final Value<int?> bookId;
  final Value<int?> lessonId;
  final Value<int?> wordId;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const WordbookCompanion({
    this.lemma = const Value.absent(),
    this.display = const Value.absent(),
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.pos = const Value.absent(),
    this.meaningCn = const Value.absent(),
    this.exampleEn = const Value.absent(),
    this.exampleCn = const Value.absent(),
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordbookCompanion.insert({
    required String lemma,
    required String display,
    this.phoneticUk = const Value.absent(),
    this.phoneticUs = const Value.absent(),
    this.pos = const Value.absent(),
    required String meaningCn,
    this.exampleEn = const Value.absent(),
    this.exampleCn = const Value.absent(),
    this.bookId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.wordId = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : lemma = Value(lemma),
       display = Value(display),
       meaningCn = Value(meaningCn),
       addedAt = Value(addedAt);
  static Insertable<WordbookData> custom({
    Expression<String>? lemma,
    Expression<String>? display,
    Expression<String>? phoneticUk,
    Expression<String>? phoneticUs,
    Expression<String>? pos,
    Expression<String>? meaningCn,
    Expression<String>? exampleEn,
    Expression<String>? exampleCn,
    Expression<int>? bookId,
    Expression<int>? lessonId,
    Expression<int>? wordId,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lemma != null) 'lemma': lemma,
      if (display != null) 'display': display,
      if (phoneticUk != null) 'phonetic_uk': phoneticUk,
      if (phoneticUs != null) 'phonetic_us': phoneticUs,
      if (pos != null) 'pos': pos,
      if (meaningCn != null) 'meaning_cn': meaningCn,
      if (exampleEn != null) 'example_en': exampleEn,
      if (exampleCn != null) 'example_cn': exampleCn,
      if (bookId != null) 'book_id': bookId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (wordId != null) 'word_id': wordId,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordbookCompanion copyWith({
    Value<String>? lemma,
    Value<String>? display,
    Value<String?>? phoneticUk,
    Value<String?>? phoneticUs,
    Value<String?>? pos,
    Value<String>? meaningCn,
    Value<String?>? exampleEn,
    Value<String?>? exampleCn,
    Value<int?>? bookId,
    Value<int?>? lessonId,
    Value<int?>? wordId,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return WordbookCompanion(
      lemma: lemma ?? this.lemma,
      display: display ?? this.display,
      phoneticUk: phoneticUk ?? this.phoneticUk,
      phoneticUs: phoneticUs ?? this.phoneticUs,
      pos: pos ?? this.pos,
      meaningCn: meaningCn ?? this.meaningCn,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleCn: exampleCn ?? this.exampleCn,
      bookId: bookId ?? this.bookId,
      lessonId: lessonId ?? this.lessonId,
      wordId: wordId ?? this.wordId,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (display.present) {
      map['display'] = Variable<String>(display.value);
    }
    if (phoneticUk.present) {
      map['phonetic_uk'] = Variable<String>(phoneticUk.value);
    }
    if (phoneticUs.present) {
      map['phonetic_us'] = Variable<String>(phoneticUs.value);
    }
    if (pos.present) {
      map['pos'] = Variable<String>(pos.value);
    }
    if (meaningCn.present) {
      map['meaning_cn'] = Variable<String>(meaningCn.value);
    }
    if (exampleEn.present) {
      map['example_en'] = Variable<String>(exampleEn.value);
    }
    if (exampleCn.present) {
      map['example_cn'] = Variable<String>(exampleCn.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordbookCompanion(')
          ..write('lemma: $lemma, ')
          ..write('display: $display, ')
          ..write('phoneticUk: $phoneticUk, ')
          ..write('phoneticUs: $phoneticUs, ')
          ..write('pos: $pos, ')
          ..write('meaningCn: $meaningCn, ')
          ..write('exampleEn: $exampleEn, ')
          ..write('exampleCn: $exampleCn, ')
          ..write('bookId: $bookId, ')
          ..write('lessonId: $lessonId, ')
          ..write('wordId: $wordId, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncShadowTable extends SyncShadow
    with TableInfo<$SyncShadowTable, SyncShadowData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncShadowTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tableNameColMeta = const VerificationMeta(
    'tableNameCol',
  );
  @override
  late final GeneratedColumn<String> tableNameCol = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowKeyMeta = const VerificationMeta('rowKey');
  @override
  late final GeneratedColumn<String> rowKey = GeneratedColumn<String>(
    'row_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tableNameCol, rowKey, hash];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_shadow';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncShadowData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _tableNameColMeta,
        tableNameCol.isAcceptableOrUnknown(
          data['table_name']!,
          _tableNameColMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tableNameColMeta);
    }
    if (data.containsKey('row_key')) {
      context.handle(
        _rowKeyMeta,
        rowKey.isAcceptableOrUnknown(data['row_key']!, _rowKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_rowKeyMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tableNameCol, rowKey};
  @override
  SyncShadowData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncShadowData(
      tableNameCol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_key'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
    );
  }

  @override
  $SyncShadowTable createAlias(String alias) {
    return $SyncShadowTable(attachedDatabase, alias);
  }
}

class SyncShadowData extends DataClass implements Insertable<SyncShadowData> {
  final String tableNameCol;
  final String rowKey;
  final String hash;
  const SyncShadowData({
    required this.tableNameCol,
    required this.rowKey,
    required this.hash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(tableNameCol);
    map['row_key'] = Variable<String>(rowKey);
    map['hash'] = Variable<String>(hash);
    return map;
  }

  SyncShadowCompanion toCompanion(bool nullToAbsent) {
    return SyncShadowCompanion(
      tableNameCol: Value(tableNameCol),
      rowKey: Value(rowKey),
      hash: Value(hash),
    );
  }

  factory SyncShadowData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncShadowData(
      tableNameCol: serializer.fromJson<String>(json['tableNameCol']),
      rowKey: serializer.fromJson<String>(json['rowKey']),
      hash: serializer.fromJson<String>(json['hash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tableNameCol': serializer.toJson<String>(tableNameCol),
      'rowKey': serializer.toJson<String>(rowKey),
      'hash': serializer.toJson<String>(hash),
    };
  }

  SyncShadowData copyWith({
    String? tableNameCol,
    String? rowKey,
    String? hash,
  }) => SyncShadowData(
    tableNameCol: tableNameCol ?? this.tableNameCol,
    rowKey: rowKey ?? this.rowKey,
    hash: hash ?? this.hash,
  );
  SyncShadowData copyWithCompanion(SyncShadowCompanion data) {
    return SyncShadowData(
      tableNameCol: data.tableNameCol.present
          ? data.tableNameCol.value
          : this.tableNameCol,
      rowKey: data.rowKey.present ? data.rowKey.value : this.rowKey,
      hash: data.hash.present ? data.hash.value : this.hash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncShadowData(')
          ..write('tableNameCol: $tableNameCol, ')
          ..write('rowKey: $rowKey, ')
          ..write('hash: $hash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tableNameCol, rowKey, hash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncShadowData &&
          other.tableNameCol == this.tableNameCol &&
          other.rowKey == this.rowKey &&
          other.hash == this.hash);
}

class SyncShadowCompanion extends UpdateCompanion<SyncShadowData> {
  final Value<String> tableNameCol;
  final Value<String> rowKey;
  final Value<String> hash;
  final Value<int> rowid;
  const SyncShadowCompanion({
    this.tableNameCol = const Value.absent(),
    this.rowKey = const Value.absent(),
    this.hash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncShadowCompanion.insert({
    required String tableNameCol,
    required String rowKey,
    required String hash,
    this.rowid = const Value.absent(),
  }) : tableNameCol = Value(tableNameCol),
       rowKey = Value(rowKey),
       hash = Value(hash);
  static Insertable<SyncShadowData> custom({
    Expression<String>? tableNameCol,
    Expression<String>? rowKey,
    Expression<String>? hash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tableNameCol != null) 'table_name': tableNameCol,
      if (rowKey != null) 'row_key': rowKey,
      if (hash != null) 'hash': hash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncShadowCompanion copyWith({
    Value<String>? tableNameCol,
    Value<String>? rowKey,
    Value<String>? hash,
    Value<int>? rowid,
  }) {
    return SyncShadowCompanion(
      tableNameCol: tableNameCol ?? this.tableNameCol,
      rowKey: rowKey ?? this.rowKey,
      hash: hash ?? this.hash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tableNameCol.present) {
      map['table_name'] = Variable<String>(tableNameCol.value);
    }
    if (rowKey.present) {
      map['row_key'] = Variable<String>(rowKey.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncShadowCompanion(')
          ..write('tableNameCol: $tableNameCol, ')
          ..write('rowKey: $rowKey, ')
          ..write('hash: $hash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $LessonsTable lessons = $LessonsTable(this);
  late final $SentencesTable sentences = $SentencesTable(this);
  late final $WordsTable words = $WordsTable(this);
  late final $LessonWordsTable lessonWords = $LessonWordsTable(this);
  late final $WordFormsTable wordForms = $WordFormsTable(this);
  late final $AlignmentSilencesTable alignmentSilences =
      $AlignmentSilencesTable(this);
  late final $AlignmentWordsTable alignmentWords = $AlignmentWordsTable(this);
  late final $StudyProgressTable studyProgress = $StudyProgressTable(this);
  late final $StudySessionsTable studySessions = $StudySessionsTable(this);
  late final $WordReviewTable wordReview = $WordReviewTable(this);
  late final $PracticeAttemptsTable practiceAttempts = $PracticeAttemptsTable(
    this,
  );
  late final $WrongQuestionsTable wrongQuestions = $WrongQuestionsTable(this);
  late final $PracticeSessionsTable practiceSessions = $PracticeSessionsTable(
    this,
  );
  late final $ShadowingRecordsTable shadowingRecords = $ShadowingRecordsTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $DownloadRecordsTable downloadRecords = $DownloadRecordsTable(
    this,
  );
  late final $AsrModelsTable asrModels = $AsrModelsTable(this);
  late final $AiCacheTable aiCache = $AiCacheTable(this);
  late final $WordbookTable wordbook = $WordbookTable(this);
  late final $SyncShadowTable syncShadow = $SyncShadowTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    books,
    lessons,
    sentences,
    words,
    lessonWords,
    wordForms,
    alignmentSilences,
    alignmentWords,
    studyProgress,
    studySessions,
    wordReview,
    practiceAttempts,
    wrongQuestions,
    practiceSessions,
    shadowingRecords,
    appSettings,
    downloadRecords,
    asrModels,
    aiCache,
    wordbook,
    syncShadow,
  ];
}

typedef $$BooksTableCreateCompanionBuilder =
    BooksCompanion Function({
      Value<int> bookId,
      required String name,
      required String subtitle,
      required int totalLessons,
      Value<String?> coverUrl,
      Value<String?> coverPath,
      required String packVersion,
      Value<String> voicesJson,
    });
typedef $$BooksTableUpdateCompanionBuilder =
    BooksCompanion Function({
      Value<int> bookId,
      Value<String> name,
      Value<String> subtitle,
      Value<int> totalLessons,
      Value<String?> coverUrl,
      Value<String?> coverPath,
      Value<String> packVersion,
      Value<String> voicesJson,
    });

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voicesJson => $composableBuilder(
    column: $table.voicesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voicesJson => $composableBuilder(
    column: $table.voicesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voicesJson => $composableBuilder(
    column: $table.voicesJson,
    builder: (column) => column,
  );
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, BaseReferences<_$AppDatabase, $BooksTable, Book>),
          Book,
          PrefetchHooks Function()
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<int> totalLessons = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String> packVersion = const Value.absent(),
                Value<String> voicesJson = const Value.absent(),
              }) => BooksCompanion(
                bookId: bookId,
                name: name,
                subtitle: subtitle,
                totalLessons: totalLessons,
                coverUrl: coverUrl,
                coverPath: coverPath,
                packVersion: packVersion,
                voicesJson: voicesJson,
              ),
          createCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                required String name,
                required String subtitle,
                required int totalLessons,
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                required String packVersion,
                Value<String> voicesJson = const Value.absent(),
              }) => BooksCompanion.insert(
                bookId: bookId,
                name: name,
                subtitle: subtitle,
                totalLessons: totalLessons,
                coverUrl: coverUrl,
                coverPath: coverPath,
                packVersion: packVersion,
                voicesJson: voicesJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTable, Book>(table),
                  BaseReferences<_$AppDatabase, $BooksTable, Book>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, BaseReferences<_$AppDatabase, $BooksTable, Book>),
      Book,
      PrefetchHooks Function()
    >;
typedef $$LessonsTableCreateCompanionBuilder =
    LessonsCompanion Function({
      required int bookId,
      required int id,
      required String title,
      required String indexText,
      Value<String?> displayNo,
      required String usAudio,
      Value<String?> ukAudio,
      Value<int> sentenceCount,
      Value<int> wordCount,
      Value<String?> alignSource,
      Value<double?> alignConfidence,
      Value<int> durationMs,
      Value<int?> ukDurationMs,
      Value<int> rowid,
    });
typedef $$LessonsTableUpdateCompanionBuilder =
    LessonsCompanion Function({
      Value<int> bookId,
      Value<int> id,
      Value<String> title,
      Value<String> indexText,
      Value<String?> displayNo,
      Value<String> usAudio,
      Value<String?> ukAudio,
      Value<int> sentenceCount,
      Value<int> wordCount,
      Value<String?> alignSource,
      Value<double?> alignConfidence,
      Value<int> durationMs,
      Value<int?> ukDurationMs,
      Value<int> rowid,
    });

class $$LessonsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indexText => $composableBuilder(
    column: $table.indexText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayNo => $composableBuilder(
    column: $table.displayNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usAudio => $composableBuilder(
    column: $table.usAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ukAudio => $composableBuilder(
    column: $table.ukAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentenceCount => $composableBuilder(
    column: $table.sentenceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alignSource => $composableBuilder(
    column: $table.alignSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alignConfidence => $composableBuilder(
    column: $table.alignConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ukDurationMs => $composableBuilder(
    column: $table.ukDurationMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indexText => $composableBuilder(
    column: $table.indexText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayNo => $composableBuilder(
    column: $table.displayNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usAudio => $composableBuilder(
    column: $table.usAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ukAudio => $composableBuilder(
    column: $table.ukAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentenceCount => $composableBuilder(
    column: $table.sentenceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alignSource => $composableBuilder(
    column: $table.alignSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alignConfidence => $composableBuilder(
    column: $table.alignConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ukDurationMs => $composableBuilder(
    column: $table.ukDurationMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get indexText =>
      $composableBuilder(column: $table.indexText, builder: (column) => column);

  GeneratedColumn<String> get displayNo =>
      $composableBuilder(column: $table.displayNo, builder: (column) => column);

  GeneratedColumn<String> get usAudio =>
      $composableBuilder(column: $table.usAudio, builder: (column) => column);

  GeneratedColumn<String> get ukAudio =>
      $composableBuilder(column: $table.ukAudio, builder: (column) => column);

  GeneratedColumn<int> get sentenceCount => $composableBuilder(
    column: $table.sentenceCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get alignSource => $composableBuilder(
    column: $table.alignSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get alignConfidence => $composableBuilder(
    column: $table.alignConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ukDurationMs => $composableBuilder(
    column: $table.ukDurationMs,
    builder: (column) => column,
  );
}

class $$LessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonsTable,
          Lesson,
          $$LessonsTableFilterComposer,
          $$LessonsTableOrderingComposer,
          $$LessonsTableAnnotationComposer,
          $$LessonsTableCreateCompanionBuilder,
          $$LessonsTableUpdateCompanionBuilder,
          (Lesson, BaseReferences<_$AppDatabase, $LessonsTable, Lesson>),
          Lesson,
          PrefetchHooks Function()
        > {
  $$LessonsTableTableManager(_$AppDatabase db, $LessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> indexText = const Value.absent(),
                Value<String?> displayNo = const Value.absent(),
                Value<String> usAudio = const Value.absent(),
                Value<String?> ukAudio = const Value.absent(),
                Value<int> sentenceCount = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String?> alignSource = const Value.absent(),
                Value<double?> alignConfidence = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> ukDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonsCompanion(
                bookId: bookId,
                id: id,
                title: title,
                indexText: indexText,
                displayNo: displayNo,
                usAudio: usAudio,
                ukAudio: ukAudio,
                sentenceCount: sentenceCount,
                wordCount: wordCount,
                alignSource: alignSource,
                alignConfidence: alignConfidence,
                durationMs: durationMs,
                ukDurationMs: ukDurationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int id,
                required String title,
                required String indexText,
                Value<String?> displayNo = const Value.absent(),
                required String usAudio,
                Value<String?> ukAudio = const Value.absent(),
                Value<int> sentenceCount = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String?> alignSource = const Value.absent(),
                Value<double?> alignConfidence = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> ukDurationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonsCompanion.insert(
                bookId: bookId,
                id: id,
                title: title,
                indexText: indexText,
                displayNo: displayNo,
                usAudio: usAudio,
                ukAudio: ukAudio,
                sentenceCount: sentenceCount,
                wordCount: wordCount,
                alignSource: alignSource,
                alignConfidence: alignConfidence,
                durationMs: durationMs,
                ukDurationMs: ukDurationMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonsTable, Lesson>(table),
                  BaseReferences<_$AppDatabase, $LessonsTable, Lesson>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonsTable,
      Lesson,
      $$LessonsTableFilterComposer,
      $$LessonsTableOrderingComposer,
      $$LessonsTableAnnotationComposer,
      $$LessonsTableCreateCompanionBuilder,
      $$LessonsTableUpdateCompanionBuilder,
      (Lesson, BaseReferences<_$AppDatabase, $LessonsTable, Lesson>),
      Lesson,
      PrefetchHooks Function()
    >;
typedef $$SentencesTableCreateCompanionBuilder =
    SentencesCompanion Function({
      required int bookId,
      required int lessonId,
      required int seq,
      Value<String> kind,
      required String en,
      Value<String> cn,
      required int startMs,
      required int endMs,
      Value<int?> ukStartMs,
      Value<int?> ukEndMs,
      Value<double?> alignConf,
      Value<int?> lrcStartMs,
      Value<int?> lrcEndMs,
      Value<int> rowid,
    });
typedef $$SentencesTableUpdateCompanionBuilder =
    SentencesCompanion Function({
      Value<int> bookId,
      Value<int> lessonId,
      Value<int> seq,
      Value<String> kind,
      Value<String> en,
      Value<String> cn,
      Value<int> startMs,
      Value<int> endMs,
      Value<int?> ukStartMs,
      Value<int?> ukEndMs,
      Value<double?> alignConf,
      Value<int?> lrcStartMs,
      Value<int?> lrcEndMs,
      Value<int> rowid,
    });

class $$SentencesTableFilterComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cn => $composableBuilder(
    column: $table.cn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ukStartMs => $composableBuilder(
    column: $table.ukStartMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ukEndMs => $composableBuilder(
    column: $table.ukEndMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alignConf => $composableBuilder(
    column: $table.alignConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lrcStartMs => $composableBuilder(
    column: $table.lrcStartMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lrcEndMs => $composableBuilder(
    column: $table.lrcEndMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SentencesTableOrderingComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cn => $composableBuilder(
    column: $table.cn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ukStartMs => $composableBuilder(
    column: $table.ukStartMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ukEndMs => $composableBuilder(
    column: $table.ukEndMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alignConf => $composableBuilder(
    column: $table.alignConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lrcStartMs => $composableBuilder(
    column: $table.lrcStartMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lrcEndMs => $composableBuilder(
    column: $table.lrcEndMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SentencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get en =>
      $composableBuilder(column: $table.en, builder: (column) => column);

  GeneratedColumn<String> get cn =>
      $composableBuilder(column: $table.cn, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);

  GeneratedColumn<int> get ukStartMs =>
      $composableBuilder(column: $table.ukStartMs, builder: (column) => column);

  GeneratedColumn<int> get ukEndMs =>
      $composableBuilder(column: $table.ukEndMs, builder: (column) => column);

  GeneratedColumn<double> get alignConf =>
      $composableBuilder(column: $table.alignConf, builder: (column) => column);

  GeneratedColumn<int> get lrcStartMs => $composableBuilder(
    column: $table.lrcStartMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lrcEndMs =>
      $composableBuilder(column: $table.lrcEndMs, builder: (column) => column);
}

class $$SentencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SentencesTable,
          Sentence,
          $$SentencesTableFilterComposer,
          $$SentencesTableOrderingComposer,
          $$SentencesTableAnnotationComposer,
          $$SentencesTableCreateCompanionBuilder,
          $$SentencesTableUpdateCompanionBuilder,
          (Sentence, BaseReferences<_$AppDatabase, $SentencesTable, Sentence>),
          Sentence,
          PrefetchHooks Function()
        > {
  $$SentencesTableTableManager(_$AppDatabase db, $SentencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> en = const Value.absent(),
                Value<String> cn = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<int?> ukStartMs = const Value.absent(),
                Value<int?> ukEndMs = const Value.absent(),
                Value<double?> alignConf = const Value.absent(),
                Value<int?> lrcStartMs = const Value.absent(),
                Value<int?> lrcEndMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SentencesCompanion(
                bookId: bookId,
                lessonId: lessonId,
                seq: seq,
                kind: kind,
                en: en,
                cn: cn,
                startMs: startMs,
                endMs: endMs,
                ukStartMs: ukStartMs,
                ukEndMs: ukEndMs,
                alignConf: alignConf,
                lrcStartMs: lrcStartMs,
                lrcEndMs: lrcEndMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int lessonId,
                required int seq,
                Value<String> kind = const Value.absent(),
                required String en,
                Value<String> cn = const Value.absent(),
                required int startMs,
                required int endMs,
                Value<int?> ukStartMs = const Value.absent(),
                Value<int?> ukEndMs = const Value.absent(),
                Value<double?> alignConf = const Value.absent(),
                Value<int?> lrcStartMs = const Value.absent(),
                Value<int?> lrcEndMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SentencesCompanion.insert(
                bookId: bookId,
                lessonId: lessonId,
                seq: seq,
                kind: kind,
                en: en,
                cn: cn,
                startMs: startMs,
                endMs: endMs,
                ukStartMs: ukStartMs,
                ukEndMs: ukEndMs,
                alignConf: alignConf,
                lrcStartMs: lrcStartMs,
                lrcEndMs: lrcEndMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SentencesTable, Sentence>(table),
                  BaseReferences<_$AppDatabase, $SentencesTable, Sentence>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SentencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SentencesTable,
      Sentence,
      $$SentencesTableFilterComposer,
      $$SentencesTableOrderingComposer,
      $$SentencesTableAnnotationComposer,
      $$SentencesTableCreateCompanionBuilder,
      $$SentencesTableUpdateCompanionBuilder,
      (Sentence, BaseReferences<_$AppDatabase, $SentencesTable, Sentence>),
      Sentence,
      PrefetchHooks Function()
    >;
typedef $$WordsTableCreateCompanionBuilder =
    WordsCompanion Function({
      Value<int> wordId,
      required String lemma,
      required String display,
      Value<String?> phoneticUk,
      Value<String?> phoneticUs,
      Value<String?> pos,
      required String meaningCn,
      Value<String?> cefr,
      Value<String> tagsJson,
      Value<String> otherMeaningsJson,
    });
typedef $$WordsTableUpdateCompanionBuilder =
    WordsCompanion Function({
      Value<int> wordId,
      Value<String> lemma,
      Value<String> display,
      Value<String?> phoneticUk,
      Value<String?> phoneticUs,
      Value<String?> pos,
      Value<String> meaningCn,
      Value<String?> cefr,
      Value<String> tagsJson,
      Value<String> otherMeaningsJson,
    });

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get display => $composableBuilder(
    column: $table.display,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningCn => $composableBuilder(
    column: $table.meaningCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefr => $composableBuilder(
    column: $table.cefr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherMeaningsJson => $composableBuilder(
    column: $table.otherMeaningsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get display => $composableBuilder(
    column: $table.display,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningCn => $composableBuilder(
    column: $table.meaningCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefr => $composableBuilder(
    column: $table.cefr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherMeaningsJson => $composableBuilder(
    column: $table.otherMeaningsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get display =>
      $composableBuilder(column: $table.display, builder: (column) => column);

  GeneratedColumn<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pos =>
      $composableBuilder(column: $table.pos, builder: (column) => column);

  GeneratedColumn<String> get meaningCn =>
      $composableBuilder(column: $table.meaningCn, builder: (column) => column);

  GeneratedColumn<String> get cefr =>
      $composableBuilder(column: $table.cefr, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get otherMeaningsJson => $composableBuilder(
    column: $table.otherMeaningsJson,
    builder: (column) => column,
  );
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, BaseReferences<_$AppDatabase, $WordsTable, Word>),
          Word,
          PrefetchHooks Function()
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<String> lemma = const Value.absent(),
                Value<String> display = const Value.absent(),
                Value<String?> phoneticUk = const Value.absent(),
                Value<String?> phoneticUs = const Value.absent(),
                Value<String?> pos = const Value.absent(),
                Value<String> meaningCn = const Value.absent(),
                Value<String?> cefr = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> otherMeaningsJson = const Value.absent(),
              }) => WordsCompanion(
                wordId: wordId,
                lemma: lemma,
                display: display,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                pos: pos,
                meaningCn: meaningCn,
                cefr: cefr,
                tagsJson: tagsJson,
                otherMeaningsJson: otherMeaningsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                required String lemma,
                required String display,
                Value<String?> phoneticUk = const Value.absent(),
                Value<String?> phoneticUs = const Value.absent(),
                Value<String?> pos = const Value.absent(),
                required String meaningCn,
                Value<String?> cefr = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> otherMeaningsJson = const Value.absent(),
              }) => WordsCompanion.insert(
                wordId: wordId,
                lemma: lemma,
                display: display,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                pos: pos,
                meaningCn: meaningCn,
                cefr: cefr,
                tagsJson: tagsJson,
                otherMeaningsJson: otherMeaningsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  BaseReferences<_$AppDatabase, $WordsTable, Word>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, BaseReferences<_$AppDatabase, $WordsTable, Word>),
      Word,
      PrefetchHooks Function()
    >;
typedef $$LessonWordsTableCreateCompanionBuilder =
    LessonWordsCompanion Function({
      required int bookId,
      required int lessonId,
      required int wordId,
      required int seq,
      Value<String?> meaningInLesson,
      Value<String?> exampleEn,
      Value<String?> exampleCn,
      Value<int?> exampleRefSentenceSeq,
      Value<int> rowid,
    });
typedef $$LessonWordsTableUpdateCompanionBuilder =
    LessonWordsCompanion Function({
      Value<int> bookId,
      Value<int> lessonId,
      Value<int> wordId,
      Value<int> seq,
      Value<String?> meaningInLesson,
      Value<String?> exampleEn,
      Value<String?> exampleCn,
      Value<int?> exampleRefSentenceSeq,
      Value<int> rowid,
    });

class $$LessonWordsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningInLesson => $composableBuilder(
    column: $table.meaningInLesson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleCn => $composableBuilder(
    column: $table.exampleCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exampleRefSentenceSeq => $composableBuilder(
    column: $table.exampleRefSentenceSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningInLesson => $composableBuilder(
    column: $table.meaningInLesson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleCn => $composableBuilder(
    column: $table.exampleCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exampleRefSentenceSeq => $composableBuilder(
    column: $table.exampleRefSentenceSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get meaningInLesson => $composableBuilder(
    column: $table.meaningInLesson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  GeneratedColumn<String> get exampleCn =>
      $composableBuilder(column: $table.exampleCn, builder: (column) => column);

  GeneratedColumn<int> get exampleRefSentenceSeq => $composableBuilder(
    column: $table.exampleRefSentenceSeq,
    builder: (column) => column,
  );
}

class $$LessonWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonWordsTable,
          LessonWord,
          $$LessonWordsTableFilterComposer,
          $$LessonWordsTableOrderingComposer,
          $$LessonWordsTableAnnotationComposer,
          $$LessonWordsTableCreateCompanionBuilder,
          $$LessonWordsTableUpdateCompanionBuilder,
          (
            LessonWord,
            BaseReferences<_$AppDatabase, $LessonWordsTable, LessonWord>,
          ),
          LessonWord,
          PrefetchHooks Function()
        > {
  $$LessonWordsTableTableManager(_$AppDatabase db, $LessonWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String?> meaningInLesson = const Value.absent(),
                Value<String?> exampleEn = const Value.absent(),
                Value<String?> exampleCn = const Value.absent(),
                Value<int?> exampleRefSentenceSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonWordsCompanion(
                bookId: bookId,
                lessonId: lessonId,
                wordId: wordId,
                seq: seq,
                meaningInLesson: meaningInLesson,
                exampleEn: exampleEn,
                exampleCn: exampleCn,
                exampleRefSentenceSeq: exampleRefSentenceSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int lessonId,
                required int wordId,
                required int seq,
                Value<String?> meaningInLesson = const Value.absent(),
                Value<String?> exampleEn = const Value.absent(),
                Value<String?> exampleCn = const Value.absent(),
                Value<int?> exampleRefSentenceSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonWordsCompanion.insert(
                bookId: bookId,
                lessonId: lessonId,
                wordId: wordId,
                seq: seq,
                meaningInLesson: meaningInLesson,
                exampleEn: exampleEn,
                exampleCn: exampleCn,
                exampleRefSentenceSeq: exampleRefSentenceSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonWordsTable, LessonWord>(table),
                  BaseReferences<_$AppDatabase, $LessonWordsTable, LessonWord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonWordsTable,
      LessonWord,
      $$LessonWordsTableFilterComposer,
      $$LessonWordsTableOrderingComposer,
      $$LessonWordsTableAnnotationComposer,
      $$LessonWordsTableCreateCompanionBuilder,
      $$LessonWordsTableUpdateCompanionBuilder,
      (
        LessonWord,
        BaseReferences<_$AppDatabase, $LessonWordsTable, LessonWord>,
      ),
      LessonWord,
      PrefetchHooks Function()
    >;
typedef $$WordFormsTableCreateCompanionBuilder =
    WordFormsCompanion Function({
      required int wordId,
      required String surface,
      Value<int> rowid,
    });
typedef $$WordFormsTableUpdateCompanionBuilder =
    WordFormsCompanion Function({
      Value<int> wordId,
      Value<String> surface,
      Value<int> rowid,
    });

class $$WordFormsTableFilterComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordFormsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordFormsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordFormsTable> {
  $$WordFormsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);
}

class $$WordFormsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordFormsTable,
          WordForm,
          $$WordFormsTableFilterComposer,
          $$WordFormsTableOrderingComposer,
          $$WordFormsTableAnnotationComposer,
          $$WordFormsTableCreateCompanionBuilder,
          $$WordFormsTableUpdateCompanionBuilder,
          (WordForm, BaseReferences<_$AppDatabase, $WordFormsTable, WordForm>),
          WordForm,
          PrefetchHooks Function()
        > {
  $$WordFormsTableTableManager(_$AppDatabase db, $WordFormsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordFormsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordFormsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordFormsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<String> surface = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion(
                wordId: wordId,
                surface: surface,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int wordId,
                required String surface,
                Value<int> rowid = const Value.absent(),
              }) => WordFormsCompanion.insert(
                wordId: wordId,
                surface: surface,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordFormsTable, WordForm>(table),
                  BaseReferences<_$AppDatabase, $WordFormsTable, WordForm>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordFormsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordFormsTable,
      WordForm,
      $$WordFormsTableFilterComposer,
      $$WordFormsTableOrderingComposer,
      $$WordFormsTableAnnotationComposer,
      $$WordFormsTableCreateCompanionBuilder,
      $$WordFormsTableUpdateCompanionBuilder,
      (WordForm, BaseReferences<_$AppDatabase, $WordFormsTable, WordForm>),
      WordForm,
      PrefetchHooks Function()
    >;
typedef $$AlignmentSilencesTableCreateCompanionBuilder =
    AlignmentSilencesCompanion Function({
      required int bookId,
      required int lessonId,
      Value<String> voice,
      required int startMs,
      required int endMs,
      Value<int> rowid,
    });
typedef $$AlignmentSilencesTableUpdateCompanionBuilder =
    AlignmentSilencesCompanion Function({
      Value<int> bookId,
      Value<int> lessonId,
      Value<String> voice,
      Value<int> startMs,
      Value<int> endMs,
      Value<int> rowid,
    });

class $$AlignmentSilencesTableFilterComposer
    extends Composer<_$AppDatabase, $AlignmentSilencesTable> {
  $$AlignmentSilencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voice => $composableBuilder(
    column: $table.voice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlignmentSilencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AlignmentSilencesTable> {
  $$AlignmentSilencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voice => $composableBuilder(
    column: $table.voice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlignmentSilencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlignmentSilencesTable> {
  $$AlignmentSilencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get voice =>
      $composableBuilder(column: $table.voice, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);
}

class $$AlignmentSilencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlignmentSilencesTable,
          AlignmentSilence,
          $$AlignmentSilencesTableFilterComposer,
          $$AlignmentSilencesTableOrderingComposer,
          $$AlignmentSilencesTableAnnotationComposer,
          $$AlignmentSilencesTableCreateCompanionBuilder,
          $$AlignmentSilencesTableUpdateCompanionBuilder,
          (
            AlignmentSilence,
            BaseReferences<
              _$AppDatabase,
              $AlignmentSilencesTable,
              AlignmentSilence
            >,
          ),
          AlignmentSilence,
          PrefetchHooks Function()
        > {
  $$AlignmentSilencesTableTableManager(
    _$AppDatabase db,
    $AlignmentSilencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlignmentSilencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlignmentSilencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlignmentSilencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<String> voice = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlignmentSilencesCompanion(
                bookId: bookId,
                lessonId: lessonId,
                voice: voice,
                startMs: startMs,
                endMs: endMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int lessonId,
                Value<String> voice = const Value.absent(),
                required int startMs,
                required int endMs,
                Value<int> rowid = const Value.absent(),
              }) => AlignmentSilencesCompanion.insert(
                bookId: bookId,
                lessonId: lessonId,
                voice: voice,
                startMs: startMs,
                endMs: endMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlignmentSilencesTable, AlignmentSilence>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AlignmentSilencesTable,
                    AlignmentSilence
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlignmentSilencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlignmentSilencesTable,
      AlignmentSilence,
      $$AlignmentSilencesTableFilterComposer,
      $$AlignmentSilencesTableOrderingComposer,
      $$AlignmentSilencesTableAnnotationComposer,
      $$AlignmentSilencesTableCreateCompanionBuilder,
      $$AlignmentSilencesTableUpdateCompanionBuilder,
      (
        AlignmentSilence,
        BaseReferences<
          _$AppDatabase,
          $AlignmentSilencesTable,
          AlignmentSilence
        >,
      ),
      AlignmentSilence,
      PrefetchHooks Function()
    >;
typedef $$AlignmentWordsTableCreateCompanionBuilder =
    AlignmentWordsCompanion Function({
      required int bookId,
      required int lessonId,
      Value<String> voice,
      required int sentenceSeq,
      required int seq,
      required String word,
      required int startMs,
      required int endMs,
      Value<int> rowid,
    });
typedef $$AlignmentWordsTableUpdateCompanionBuilder =
    AlignmentWordsCompanion Function({
      Value<int> bookId,
      Value<int> lessonId,
      Value<String> voice,
      Value<int> sentenceSeq,
      Value<int> seq,
      Value<String> word,
      Value<int> startMs,
      Value<int> endMs,
      Value<int> rowid,
    });

class $$AlignmentWordsTableFilterComposer
    extends Composer<_$AppDatabase, $AlignmentWordsTable> {
  $$AlignmentWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voice => $composableBuilder(
    column: $table.voice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlignmentWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlignmentWordsTable> {
  $$AlignmentWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voice => $composableBuilder(
    column: $table.voice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMs => $composableBuilder(
    column: $table.startMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMs => $composableBuilder(
    column: $table.endMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlignmentWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlignmentWordsTable> {
  $$AlignmentWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get voice =>
      $composableBuilder(column: $table.voice, builder: (column) => column);

  GeneratedColumn<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<int> get startMs =>
      $composableBuilder(column: $table.startMs, builder: (column) => column);

  GeneratedColumn<int> get endMs =>
      $composableBuilder(column: $table.endMs, builder: (column) => column);
}

class $$AlignmentWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlignmentWordsTable,
          AlignmentWord,
          $$AlignmentWordsTableFilterComposer,
          $$AlignmentWordsTableOrderingComposer,
          $$AlignmentWordsTableAnnotationComposer,
          $$AlignmentWordsTableCreateCompanionBuilder,
          $$AlignmentWordsTableUpdateCompanionBuilder,
          (
            AlignmentWord,
            BaseReferences<_$AppDatabase, $AlignmentWordsTable, AlignmentWord>,
          ),
          AlignmentWord,
          PrefetchHooks Function()
        > {
  $$AlignmentWordsTableTableManager(
    _$AppDatabase db,
    $AlignmentWordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlignmentWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlignmentWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlignmentWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<String> voice = const Value.absent(),
                Value<int> sentenceSeq = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<int> startMs = const Value.absent(),
                Value<int> endMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlignmentWordsCompanion(
                bookId: bookId,
                lessonId: lessonId,
                voice: voice,
                sentenceSeq: sentenceSeq,
                seq: seq,
                word: word,
                startMs: startMs,
                endMs: endMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int lessonId,
                Value<String> voice = const Value.absent(),
                required int sentenceSeq,
                required int seq,
                required String word,
                required int startMs,
                required int endMs,
                Value<int> rowid = const Value.absent(),
              }) => AlignmentWordsCompanion.insert(
                bookId: bookId,
                lessonId: lessonId,
                voice: voice,
                sentenceSeq: sentenceSeq,
                seq: seq,
                word: word,
                startMs: startMs,
                endMs: endMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlignmentWordsTable, AlignmentWord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AlignmentWordsTable,
                    AlignmentWord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlignmentWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlignmentWordsTable,
      AlignmentWord,
      $$AlignmentWordsTableFilterComposer,
      $$AlignmentWordsTableOrderingComposer,
      $$AlignmentWordsTableAnnotationComposer,
      $$AlignmentWordsTableCreateCompanionBuilder,
      $$AlignmentWordsTableUpdateCompanionBuilder,
      (
        AlignmentWord,
        BaseReferences<_$AppDatabase, $AlignmentWordsTable, AlignmentWord>,
      ),
      AlignmentWord,
      PrefetchHooks Function()
    >;
typedef $$StudyProgressTableCreateCompanionBuilder =
    StudyProgressCompanion Function({
      required int bookId,
      required int lessonId,
      Value<int> lastSentenceSeq,
      Value<int> lastPositionMs,
      Value<DateTime?> lastStudiedAt,
      Value<bool> completed,
      Value<int> rowid,
    });
typedef $$StudyProgressTableUpdateCompanionBuilder =
    StudyProgressCompanion Function({
      Value<int> bookId,
      Value<int> lessonId,
      Value<int> lastSentenceSeq,
      Value<int> lastPositionMs,
      Value<DateTime?> lastStudiedAt,
      Value<bool> completed,
      Value<int> rowid,
    });

class $$StudyProgressTableFilterComposer
    extends Composer<_$AppDatabase, $StudyProgressTable> {
  $$StudyProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSentenceSeq => $composableBuilder(
    column: $table.lastSentenceSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastStudiedAt => $composableBuilder(
    column: $table.lastStudiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudyProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyProgressTable> {
  $$StudyProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSentenceSeq => $composableBuilder(
    column: $table.lastSentenceSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastStudiedAt => $composableBuilder(
    column: $table.lastStudiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudyProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyProgressTable> {
  $$StudyProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get lastSentenceSeq => $composableBuilder(
    column: $table.lastSentenceSeq,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPositionMs => $composableBuilder(
    column: $table.lastPositionMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastStudiedAt => $composableBuilder(
    column: $table.lastStudiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);
}

class $$StudyProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyProgressTable,
          StudyProgressData,
          $$StudyProgressTableFilterComposer,
          $$StudyProgressTableOrderingComposer,
          $$StudyProgressTableAnnotationComposer,
          $$StudyProgressTableCreateCompanionBuilder,
          $$StudyProgressTableUpdateCompanionBuilder,
          (
            StudyProgressData,
            BaseReferences<
              _$AppDatabase,
              $StudyProgressTable,
              StudyProgressData
            >,
          ),
          StudyProgressData,
          PrefetchHooks Function()
        > {
  $$StudyProgressTableTableManager(_$AppDatabase db, $StudyProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> lastSentenceSeq = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<DateTime?> lastStudiedAt = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyProgressCompanion(
                bookId: bookId,
                lessonId: lessonId,
                lastSentenceSeq: lastSentenceSeq,
                lastPositionMs: lastPositionMs,
                lastStudiedAt: lastStudiedAt,
                completed: completed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int lessonId,
                Value<int> lastSentenceSeq = const Value.absent(),
                Value<int> lastPositionMs = const Value.absent(),
                Value<DateTime?> lastStudiedAt = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyProgressCompanion.insert(
                bookId: bookId,
                lessonId: lessonId,
                lastSentenceSeq: lastSentenceSeq,
                lastPositionMs: lastPositionMs,
                lastStudiedAt: lastStudiedAt,
                completed: completed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudyProgressTable, StudyProgressData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StudyProgressTable,
                    StudyProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudyProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyProgressTable,
      StudyProgressData,
      $$StudyProgressTableFilterComposer,
      $$StudyProgressTableOrderingComposer,
      $$StudyProgressTableAnnotationComposer,
      $$StudyProgressTableCreateCompanionBuilder,
      $$StudyProgressTableUpdateCompanionBuilder,
      (
        StudyProgressData,
        BaseReferences<_$AppDatabase, $StudyProgressTable, StudyProgressData>,
      ),
      StudyProgressData,
      PrefetchHooks Function()
    >;
typedef $$StudySessionsTableCreateCompanionBuilder =
    StudySessionsCompanion Function({
      Value<int> id,
      required int bookId,
      required int lessonId,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      required String mode,
      Value<int> sentencesPlayed,
    });
typedef $$StudySessionsTableUpdateCompanionBuilder =
    StudySessionsCompanion Function({
      Value<int> id,
      Value<int> bookId,
      Value<int> lessonId,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<String> mode,
      Value<int> sentencesPlayed,
    });

class $$StudySessionsTableFilterComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentencesPlayed => $composableBuilder(
    column: $table.sentencesPlayed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudySessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentencesPlayed => $composableBuilder(
    column: $table.sentencesPlayed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudySessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudySessionsTable> {
  $$StudySessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get sentencesPlayed => $composableBuilder(
    column: $table.sentencesPlayed,
    builder: (column) => column,
  );
}

class $$StudySessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudySessionsTable,
          StudySession,
          $$StudySessionsTableFilterComposer,
          $$StudySessionsTableOrderingComposer,
          $$StudySessionsTableAnnotationComposer,
          $$StudySessionsTableCreateCompanionBuilder,
          $$StudySessionsTableUpdateCompanionBuilder,
          (
            StudySession,
            BaseReferences<_$AppDatabase, $StudySessionsTable, StudySession>,
          ),
          StudySession,
          PrefetchHooks Function()
        > {
  $$StudySessionsTableTableManager(_$AppDatabase db, $StudySessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudySessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudySessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudySessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> sentencesPlayed = const Value.absent(),
              }) => StudySessionsCompanion(
                id: id,
                bookId: bookId,
                lessonId: lessonId,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                sentencesPlayed: sentencesPlayed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bookId,
                required int lessonId,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required String mode,
                Value<int> sentencesPlayed = const Value.absent(),
              }) => StudySessionsCompanion.insert(
                id: id,
                bookId: bookId,
                lessonId: lessonId,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                sentencesPlayed: sentencesPlayed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudySessionsTable, StudySession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StudySessionsTable,
                    StudySession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudySessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudySessionsTable,
      StudySession,
      $$StudySessionsTableFilterComposer,
      $$StudySessionsTableOrderingComposer,
      $$StudySessionsTableAnnotationComposer,
      $$StudySessionsTableCreateCompanionBuilder,
      $$StudySessionsTableUpdateCompanionBuilder,
      (
        StudySession,
        BaseReferences<_$AppDatabase, $StudySessionsTable, StudySession>,
      ),
      StudySession,
      PrefetchHooks Function()
    >;
typedef $$WordReviewTableCreateCompanionBuilder =
    WordReviewCompanion Function({
      Value<int> wordId,
      Value<double> ease,
      Value<double> intervalDays,
      Value<DateTime?> dueAt,
      Value<int> reps,
      Value<int> lapses,
      Value<int?> lastGrade,
    });
typedef $$WordReviewTableUpdateCompanionBuilder =
    WordReviewCompanion Function({
      Value<int> wordId,
      Value<double> ease,
      Value<double> intervalDays,
      Value<DateTime?> dueAt,
      Value<int> reps,
      Value<int> lapses,
      Value<int?> lastGrade,
    });

class $$WordReviewTableFilterComposer
    extends Composer<_$AppDatabase, $WordReviewTable> {
  $$WordReviewTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastGrade => $composableBuilder(
    column: $table.lastGrade,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordReviewTableOrderingComposer
    extends Composer<_$AppDatabase, $WordReviewTable> {
  $$WordReviewTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastGrade => $composableBuilder(
    column: $table.lastGrade,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordReviewTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordReviewTable> {
  $$WordReviewTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<double> get ease =>
      $composableBuilder(column: $table.ease, builder: (column) => column);

  GeneratedColumn<double> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get lastGrade =>
      $composableBuilder(column: $table.lastGrade, builder: (column) => column);
}

class $$WordReviewTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordReviewTable,
          WordReviewData,
          $$WordReviewTableFilterComposer,
          $$WordReviewTableOrderingComposer,
          $$WordReviewTableAnnotationComposer,
          $$WordReviewTableCreateCompanionBuilder,
          $$WordReviewTableUpdateCompanionBuilder,
          (
            WordReviewData,
            BaseReferences<_$AppDatabase, $WordReviewTable, WordReviewData>,
          ),
          WordReviewData,
          PrefetchHooks Function()
        > {
  $$WordReviewTableTableManager(_$AppDatabase db, $WordReviewTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordReviewTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordReviewTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordReviewTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<double> ease = const Value.absent(),
                Value<double> intervalDays = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int?> lastGrade = const Value.absent(),
              }) => WordReviewCompanion(
                wordId: wordId,
                ease: ease,
                intervalDays: intervalDays,
                dueAt: dueAt,
                reps: reps,
                lapses: lapses,
                lastGrade: lastGrade,
              ),
          createCompanionCallback:
              ({
                Value<int> wordId = const Value.absent(),
                Value<double> ease = const Value.absent(),
                Value<double> intervalDays = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int?> lastGrade = const Value.absent(),
              }) => WordReviewCompanion.insert(
                wordId: wordId,
                ease: ease,
                intervalDays: intervalDays,
                dueAt: dueAt,
                reps: reps,
                lapses: lapses,
                lastGrade: lastGrade,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordReviewTable, WordReviewData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WordReviewTable,
                    WordReviewData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordReviewTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordReviewTable,
      WordReviewData,
      $$WordReviewTableFilterComposer,
      $$WordReviewTableOrderingComposer,
      $$WordReviewTableAnnotationComposer,
      $$WordReviewTableCreateCompanionBuilder,
      $$WordReviewTableUpdateCompanionBuilder,
      (
        WordReviewData,
        BaseReferences<_$AppDatabase, $WordReviewTable, WordReviewData>,
      ),
      WordReviewData,
      PrefetchHooks Function()
    >;
typedef $$PracticeAttemptsTableCreateCompanionBuilder =
    PracticeAttemptsCompanion Function({
      Value<int> id,
      required String kind,
      required String refType,
      required String refKey,
      Value<bool?> isCorrect,
      Value<double?> score,
      Value<String?> userAnswer,
      required DateTime createdAt,
      Value<int?> durationMs,
    });
typedef $$PracticeAttemptsTableUpdateCompanionBuilder =
    PracticeAttemptsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> refType,
      Value<String> refKey,
      Value<bool?> isCorrect,
      Value<double?> score,
      Value<String?> userAnswer,
      Value<DateTime> createdAt,
      Value<int?> durationMs,
    });

class $$PracticeAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeAttemptsTable> {
  $$PracticeAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PracticeAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeAttemptsTable> {
  $$PracticeAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PracticeAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeAttemptsTable> {
  $$PracticeAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get refType =>
      $composableBuilder(column: $table.refType, builder: (column) => column);

  GeneratedColumn<String> get refKey =>
      $composableBuilder(column: $table.refKey, builder: (column) => column);

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );
}

class $$PracticeAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PracticeAttemptsTable,
          PracticeAttempt,
          $$PracticeAttemptsTableFilterComposer,
          $$PracticeAttemptsTableOrderingComposer,
          $$PracticeAttemptsTableAnnotationComposer,
          $$PracticeAttemptsTableCreateCompanionBuilder,
          $$PracticeAttemptsTableUpdateCompanionBuilder,
          (
            PracticeAttempt,
            BaseReferences<
              _$AppDatabase,
              $PracticeAttemptsTable,
              PracticeAttempt
            >,
          ),
          PracticeAttempt,
          PrefetchHooks Function()
        > {
  $$PracticeAttemptsTableTableManager(
    _$AppDatabase db,
    $PracticeAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> refType = const Value.absent(),
                Value<String> refKey = const Value.absent(),
                Value<bool?> isCorrect = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<String?> userAnswer = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
              }) => PracticeAttemptsCompanion(
                id: id,
                kind: kind,
                refType: refType,
                refKey: refKey,
                isCorrect: isCorrect,
                score: score,
                userAnswer: userAnswer,
                createdAt: createdAt,
                durationMs: durationMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String refType,
                required String refKey,
                Value<bool?> isCorrect = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<String?> userAnswer = const Value.absent(),
                required DateTime createdAt,
                Value<int?> durationMs = const Value.absent(),
              }) => PracticeAttemptsCompanion.insert(
                id: id,
                kind: kind,
                refType: refType,
                refKey: refKey,
                isCorrect: isCorrect,
                score: score,
                userAnswer: userAnswer,
                createdAt: createdAt,
                durationMs: durationMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PracticeAttemptsTable, PracticeAttempt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PracticeAttemptsTable,
                    PracticeAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PracticeAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PracticeAttemptsTable,
      PracticeAttempt,
      $$PracticeAttemptsTableFilterComposer,
      $$PracticeAttemptsTableOrderingComposer,
      $$PracticeAttemptsTableAnnotationComposer,
      $$PracticeAttemptsTableCreateCompanionBuilder,
      $$PracticeAttemptsTableUpdateCompanionBuilder,
      (
        PracticeAttempt,
        BaseReferences<_$AppDatabase, $PracticeAttemptsTable, PracticeAttempt>,
      ),
      PracticeAttempt,
      PrefetchHooks Function()
    >;
typedef $$WrongQuestionsTableCreateCompanionBuilder =
    WrongQuestionsCompanion Function({
      Value<int> id,
      required String kind,
      required String refType,
      required String refKey,
      required String payloadJson,
      Value<int> wrongCount,
      required DateTime lastWrongAt,
      Value<DateTime?> resolvedAt,
    });
typedef $$WrongQuestionsTableUpdateCompanionBuilder =
    WrongQuestionsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> refType,
      Value<String> refKey,
      Value<String> payloadJson,
      Value<int> wrongCount,
      Value<DateTime> lastWrongAt,
      Value<DateTime?> resolvedAt,
    });

class $$WrongQuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $WrongQuestionsTable> {
  $$WrongQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WrongQuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WrongQuestionsTable> {
  $$WrongQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refType => $composableBuilder(
    column: $table.refType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refKey => $composableBuilder(
    column: $table.refKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WrongQuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WrongQuestionsTable> {
  $$WrongQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get refType =>
      $composableBuilder(column: $table.refType, builder: (column) => column);

  GeneratedColumn<String> get refKey =>
      $composableBuilder(column: $table.refKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWrongAt => $composableBuilder(
    column: $table.lastWrongAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );
}

class $$WrongQuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WrongQuestionsTable,
          WrongQuestion,
          $$WrongQuestionsTableFilterComposer,
          $$WrongQuestionsTableOrderingComposer,
          $$WrongQuestionsTableAnnotationComposer,
          $$WrongQuestionsTableCreateCompanionBuilder,
          $$WrongQuestionsTableUpdateCompanionBuilder,
          (
            WrongQuestion,
            BaseReferences<_$AppDatabase, $WrongQuestionsTable, WrongQuestion>,
          ),
          WrongQuestion,
          PrefetchHooks Function()
        > {
  $$WrongQuestionsTableTableManager(
    _$AppDatabase db,
    $WrongQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WrongQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WrongQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WrongQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> refType = const Value.absent(),
                Value<String> refKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<DateTime> lastWrongAt = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => WrongQuestionsCompanion(
                id: id,
                kind: kind,
                refType: refType,
                refKey: refKey,
                payloadJson: payloadJson,
                wrongCount: wrongCount,
                lastWrongAt: lastWrongAt,
                resolvedAt: resolvedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String refType,
                required String refKey,
                required String payloadJson,
                Value<int> wrongCount = const Value.absent(),
                required DateTime lastWrongAt,
                Value<DateTime?> resolvedAt = const Value.absent(),
              }) => WrongQuestionsCompanion.insert(
                id: id,
                kind: kind,
                refType: refType,
                refKey: refKey,
                payloadJson: payloadJson,
                wrongCount: wrongCount,
                lastWrongAt: lastWrongAt,
                resolvedAt: resolvedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WrongQuestionsTable, WrongQuestion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WrongQuestionsTable,
                    WrongQuestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WrongQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WrongQuestionsTable,
      WrongQuestion,
      $$WrongQuestionsTableFilterComposer,
      $$WrongQuestionsTableOrderingComposer,
      $$WrongQuestionsTableAnnotationComposer,
      $$WrongQuestionsTableCreateCompanionBuilder,
      $$WrongQuestionsTableUpdateCompanionBuilder,
      (
        WrongQuestion,
        BaseReferences<_$AppDatabase, $WrongQuestionsTable, WrongQuestion>,
      ),
      WrongQuestion,
      PrefetchHooks Function()
    >;
typedef $$PracticeSessionsTableCreateCompanionBuilder =
    PracticeSessionsCompanion Function({
      Value<int> id,
      required String type,
      required DateTime startedAt,
      Value<DateTime?> finishedAt,
      Value<int> total,
      Value<int> correct,
      Value<double?> score,
    });
typedef $$PracticeSessionsTableUpdateCompanionBuilder =
    PracticeSessionsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<int> total,
      Value<int> correct,
      Value<double?> score,
    });

class $$PracticeSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PracticeSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PracticeSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeSessionsTable> {
  $$PracticeSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);
}

class $$PracticeSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PracticeSessionsTable,
          PracticeSession,
          $$PracticeSessionsTableFilterComposer,
          $$PracticeSessionsTableOrderingComposer,
          $$PracticeSessionsTableAnnotationComposer,
          $$PracticeSessionsTableCreateCompanionBuilder,
          $$PracticeSessionsTableUpdateCompanionBuilder,
          (
            PracticeSession,
            BaseReferences<
              _$AppDatabase,
              $PracticeSessionsTable,
              PracticeSession
            >,
          ),
          PracticeSession,
          PrefetchHooks Function()
        > {
  $$PracticeSessionsTableTableManager(
    _$AppDatabase db,
    $PracticeSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<double?> score = const Value.absent(),
              }) => PracticeSessionsCompanion(
                id: id,
                type: type,
                startedAt: startedAt,
                finishedAt: finishedAt,
                total: total,
                correct: correct,
                score: score,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<double?> score = const Value.absent(),
              }) => PracticeSessionsCompanion.insert(
                id: id,
                type: type,
                startedAt: startedAt,
                finishedAt: finishedAt,
                total: total,
                correct: correct,
                score: score,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PracticeSessionsTable, PracticeSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PracticeSessionsTable,
                    PracticeSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PracticeSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PracticeSessionsTable,
      PracticeSession,
      $$PracticeSessionsTableFilterComposer,
      $$PracticeSessionsTableOrderingComposer,
      $$PracticeSessionsTableAnnotationComposer,
      $$PracticeSessionsTableCreateCompanionBuilder,
      $$PracticeSessionsTableUpdateCompanionBuilder,
      (
        PracticeSession,
        BaseReferences<_$AppDatabase, $PracticeSessionsTable, PracticeSession>,
      ),
      PracticeSession,
      PrefetchHooks Function()
    >;
typedef $$ShadowingRecordsTableCreateCompanionBuilder =
    ShadowingRecordsCompanion Function({
      Value<int> id,
      required int bookId,
      required int lessonId,
      required int sentenceSeq,
      required double score,
      required String detailJson,
      required DateTime createdAt,
    });
typedef $$ShadowingRecordsTableUpdateCompanionBuilder =
    ShadowingRecordsCompanion Function({
      Value<int> id,
      Value<int> bookId,
      Value<int> lessonId,
      Value<int> sentenceSeq,
      Value<double> score,
      Value<String> detailJson,
      Value<DateTime> createdAt,
    });

class $$ShadowingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ShadowingRecordsTable> {
  $$ShadowingRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShadowingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShadowingRecordsTable> {
  $$ShadowingRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShadowingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShadowingRecordsTable> {
  $$ShadowingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get sentenceSeq => $composableBuilder(
    column: $table.sentenceSeq,
    builder: (column) => column,
  );

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ShadowingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShadowingRecordsTable,
          ShadowingRecord,
          $$ShadowingRecordsTableFilterComposer,
          $$ShadowingRecordsTableOrderingComposer,
          $$ShadowingRecordsTableAnnotationComposer,
          $$ShadowingRecordsTableCreateCompanionBuilder,
          $$ShadowingRecordsTableUpdateCompanionBuilder,
          (
            ShadowingRecord,
            BaseReferences<
              _$AppDatabase,
              $ShadowingRecordsTable,
              ShadowingRecord
            >,
          ),
          ShadowingRecord,
          PrefetchHooks Function()
        > {
  $$ShadowingRecordsTableTableManager(
    _$AppDatabase db,
    $ShadowingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShadowingRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShadowingRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShadowingRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bookId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> sentenceSeq = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String> detailJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ShadowingRecordsCompanion(
                id: id,
                bookId: bookId,
                lessonId: lessonId,
                sentenceSeq: sentenceSeq,
                score: score,
                detailJson: detailJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bookId,
                required int lessonId,
                required int sentenceSeq,
                required double score,
                required String detailJson,
                required DateTime createdAt,
              }) => ShadowingRecordsCompanion.insert(
                id: id,
                bookId: bookId,
                lessonId: lessonId,
                sentenceSeq: sentenceSeq,
                score: score,
                detailJson: detailJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShadowingRecordsTable, ShadowingRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ShadowingRecordsTable,
                    ShadowingRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShadowingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShadowingRecordsTable,
      ShadowingRecord,
      $$ShadowingRecordsTableFilterComposer,
      $$ShadowingRecordsTableOrderingComposer,
      $$ShadowingRecordsTableAnnotationComposer,
      $$ShadowingRecordsTableCreateCompanionBuilder,
      $$ShadowingRecordsTableUpdateCompanionBuilder,
      (
        ShadowingRecord,
        BaseReferences<_$AppDatabase, $ShadowingRecordsTable, ShadowingRecord>,
      ),
      ShadowingRecord,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$DownloadRecordsTableCreateCompanionBuilder =
    DownloadRecordsCompanion Function({
      required String packKey,
      Value<int?> bookId,
      required int dataVersion,
      required String source,
      required String status,
      Value<String?> localPath,
      Value<String?> sha256,
      Value<DateTime?> importedAt,
      Value<int> rowid,
    });
typedef $$DownloadRecordsTableUpdateCompanionBuilder =
    DownloadRecordsCompanion Function({
      Value<String> packKey,
      Value<int?> bookId,
      Value<int> dataVersion,
      Value<String> source,
      Value<String> status,
      Value<String?> localPath,
      Value<String?> sha256,
      Value<DateTime?> importedAt,
      Value<int> rowid,
    });

class $$DownloadRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packKey => $composableBuilder(
    column: $table.packKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dataVersion => $composableBuilder(
    column: $table.dataVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packKey => $composableBuilder(
    column: $table.packKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dataVersion => $composableBuilder(
    column: $table.dataVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadRecordsTable> {
  $$DownloadRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packKey =>
      $composableBuilder(column: $table.packKey, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get dataVersion => $composableBuilder(
    column: $table.dataVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$DownloadRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadRecordsTable,
          DownloadRecord,
          $$DownloadRecordsTableFilterComposer,
          $$DownloadRecordsTableOrderingComposer,
          $$DownloadRecordsTableAnnotationComposer,
          $$DownloadRecordsTableCreateCompanionBuilder,
          $$DownloadRecordsTableUpdateCompanionBuilder,
          (
            DownloadRecord,
            BaseReferences<
              _$AppDatabase,
              $DownloadRecordsTable,
              DownloadRecord
            >,
          ),
          DownloadRecord,
          PrefetchHooks Function()
        > {
  $$DownloadRecordsTableTableManager(
    _$AppDatabase db,
    $DownloadRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packKey = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<int> dataVersion = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<DateTime?> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadRecordsCompanion(
                packKey: packKey,
                bookId: bookId,
                dataVersion: dataVersion,
                source: source,
                status: status,
                localPath: localPath,
                sha256: sha256,
                importedAt: importedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packKey,
                Value<int?> bookId = const Value.absent(),
                required int dataVersion,
                required String source,
                required String status,
                Value<String?> localPath = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<DateTime?> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadRecordsCompanion.insert(
                packKey: packKey,
                bookId: bookId,
                dataVersion: dataVersion,
                source: source,
                status: status,
                localPath: localPath,
                sha256: sha256,
                importedAt: importedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadRecordsTable, DownloadRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadRecordsTable,
                    DownloadRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadRecordsTable,
      DownloadRecord,
      $$DownloadRecordsTableFilterComposer,
      $$DownloadRecordsTableOrderingComposer,
      $$DownloadRecordsTableAnnotationComposer,
      $$DownloadRecordsTableCreateCompanionBuilder,
      $$DownloadRecordsTableUpdateCompanionBuilder,
      (
        DownloadRecord,
        BaseReferences<_$AppDatabase, $DownloadRecordsTable, DownloadRecord>,
      ),
      DownloadRecord,
      PrefetchHooks Function()
    >;
typedef $$AsrModelsTableCreateCompanionBuilder =
    AsrModelsCompanion Function({
      required String id,
      required String role,
      required String version,
      Value<String?> localPath,
      Value<String?> sha256,
      Value<int?> sizeBytes,
      required String status,
      Value<bool> enabled,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });
typedef $$AsrModelsTableUpdateCompanionBuilder =
    AsrModelsCompanion Function({
      Value<String> id,
      Value<String> role,
      Value<String> version,
      Value<String?> localPath,
      Value<String?> sha256,
      Value<int?> sizeBytes,
      Value<String> status,
      Value<bool> enabled,
      Value<DateTime?> downloadedAt,
      Value<int> rowid,
    });

class $$AsrModelsTableFilterComposer
    extends Composer<_$AppDatabase, $AsrModelsTable> {
  $$AsrModelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AsrModelsTableOrderingComposer
    extends Composer<_$AppDatabase, $AsrModelsTable> {
  $$AsrModelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AsrModelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AsrModelsTable> {
  $$AsrModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$AsrModelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AsrModelsTable,
          AsrModel,
          $$AsrModelsTableFilterComposer,
          $$AsrModelsTableOrderingComposer,
          $$AsrModelsTableAnnotationComposer,
          $$AsrModelsTableCreateCompanionBuilder,
          $$AsrModelsTableUpdateCompanionBuilder,
          (AsrModel, BaseReferences<_$AppDatabase, $AsrModelsTable, AsrModel>),
          AsrModel,
          PrefetchHooks Function()
        > {
  $$AsrModelsTableTableManager(_$AppDatabase db, $AsrModelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AsrModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AsrModelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AsrModelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AsrModelsCompanion(
                id: id,
                role: role,
                version: version,
                localPath: localPath,
                sha256: sha256,
                sizeBytes: sizeBytes,
                status: status,
                enabled: enabled,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String role,
                required String version,
                Value<String?> localPath = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                required String status,
                Value<bool> enabled = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AsrModelsCompanion.insert(
                id: id,
                role: role,
                version: version,
                localPath: localPath,
                sha256: sha256,
                sizeBytes: sizeBytes,
                status: status,
                enabled: enabled,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AsrModelsTable, AsrModel>(table),
                  BaseReferences<_$AppDatabase, $AsrModelsTable, AsrModel>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AsrModelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AsrModelsTable,
      AsrModel,
      $$AsrModelsTableFilterComposer,
      $$AsrModelsTableOrderingComposer,
      $$AsrModelsTableAnnotationComposer,
      $$AsrModelsTableCreateCompanionBuilder,
      $$AsrModelsTableUpdateCompanionBuilder,
      (AsrModel, BaseReferences<_$AppDatabase, $AsrModelsTable, AsrModel>),
      AsrModel,
      PrefetchHooks Function()
    >;
typedef $$AiCacheTableCreateCompanionBuilder =
    AiCacheCompanion Function({
      required String key,
      required String payloadJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AiCacheTableUpdateCompanionBuilder =
    AiCacheCompanion Function({
      Value<String> key,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AiCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AiCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiCacheTable,
          AiCacheData,
          $$AiCacheTableFilterComposer,
          $$AiCacheTableOrderingComposer,
          $$AiCacheTableAnnotationComposer,
          $$AiCacheTableCreateCompanionBuilder,
          $$AiCacheTableUpdateCompanionBuilder,
          (
            AiCacheData,
            BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>,
          ),
          AiCacheData,
          PrefetchHooks Function()
        > {
  $$AiCacheTableTableManager(_$AppDatabase db, $AiCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion(
                key: key,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String payloadJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion.insert(
                key: key,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiCacheTable, AiCacheData>(table),
                  BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiCacheTable,
      AiCacheData,
      $$AiCacheTableFilterComposer,
      $$AiCacheTableOrderingComposer,
      $$AiCacheTableAnnotationComposer,
      $$AiCacheTableCreateCompanionBuilder,
      $$AiCacheTableUpdateCompanionBuilder,
      (AiCacheData, BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>),
      AiCacheData,
      PrefetchHooks Function()
    >;
typedef $$WordbookTableCreateCompanionBuilder =
    WordbookCompanion Function({
      required String lemma,
      required String display,
      Value<String?> phoneticUk,
      Value<String?> phoneticUs,
      Value<String?> pos,
      required String meaningCn,
      Value<String?> exampleEn,
      Value<String?> exampleCn,
      Value<int?> bookId,
      Value<int?> lessonId,
      Value<int?> wordId,
      required DateTime addedAt,
      Value<int> rowid,
    });
typedef $$WordbookTableUpdateCompanionBuilder =
    WordbookCompanion Function({
      Value<String> lemma,
      Value<String> display,
      Value<String?> phoneticUk,
      Value<String?> phoneticUs,
      Value<String?> pos,
      Value<String> meaningCn,
      Value<String?> exampleEn,
      Value<String?> exampleCn,
      Value<int?> bookId,
      Value<int?> lessonId,
      Value<int?> wordId,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$WordbookTableFilterComposer
    extends Composer<_$AppDatabase, $WordbookTable> {
  $$WordbookTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get display => $composableBuilder(
    column: $table.display,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningCn => $composableBuilder(
    column: $table.meaningCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleCn => $composableBuilder(
    column: $table.exampleCn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordbookTableOrderingComposer
    extends Composer<_$AppDatabase, $WordbookTable> {
  $$WordbookTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get display => $composableBuilder(
    column: $table.display,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pos => $composableBuilder(
    column: $table.pos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningCn => $composableBuilder(
    column: $table.meaningCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleEn => $composableBuilder(
    column: $table.exampleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleCn => $composableBuilder(
    column: $table.exampleCn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordbookTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordbookTable> {
  $$WordbookTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get display =>
      $composableBuilder(column: $table.display, builder: (column) => column);

  GeneratedColumn<String> get phoneticUk => $composableBuilder(
    column: $table.phoneticUk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneticUs => $composableBuilder(
    column: $table.phoneticUs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pos =>
      $composableBuilder(column: $table.pos, builder: (column) => column);

  GeneratedColumn<String> get meaningCn =>
      $composableBuilder(column: $table.meaningCn, builder: (column) => column);

  GeneratedColumn<String> get exampleEn =>
      $composableBuilder(column: $table.exampleEn, builder: (column) => column);

  GeneratedColumn<String> get exampleCn =>
      $composableBuilder(column: $table.exampleCn, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$WordbookTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordbookTable,
          WordbookData,
          $$WordbookTableFilterComposer,
          $$WordbookTableOrderingComposer,
          $$WordbookTableAnnotationComposer,
          $$WordbookTableCreateCompanionBuilder,
          $$WordbookTableUpdateCompanionBuilder,
          (
            WordbookData,
            BaseReferences<_$AppDatabase, $WordbookTable, WordbookData>,
          ),
          WordbookData,
          PrefetchHooks Function()
        > {
  $$WordbookTableTableManager(_$AppDatabase db, $WordbookTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordbookTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordbookTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordbookTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lemma = const Value.absent(),
                Value<String> display = const Value.absent(),
                Value<String?> phoneticUk = const Value.absent(),
                Value<String?> phoneticUs = const Value.absent(),
                Value<String?> pos = const Value.absent(),
                Value<String> meaningCn = const Value.absent(),
                Value<String?> exampleEn = const Value.absent(),
                Value<String?> exampleCn = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<int?> lessonId = const Value.absent(),
                Value<int?> wordId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordbookCompanion(
                lemma: lemma,
                display: display,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                pos: pos,
                meaningCn: meaningCn,
                exampleEn: exampleEn,
                exampleCn: exampleCn,
                bookId: bookId,
                lessonId: lessonId,
                wordId: wordId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lemma,
                required String display,
                Value<String?> phoneticUk = const Value.absent(),
                Value<String?> phoneticUs = const Value.absent(),
                Value<String?> pos = const Value.absent(),
                required String meaningCn,
                Value<String?> exampleEn = const Value.absent(),
                Value<String?> exampleCn = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<int?> lessonId = const Value.absent(),
                Value<int?> wordId = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => WordbookCompanion.insert(
                lemma: lemma,
                display: display,
                phoneticUk: phoneticUk,
                phoneticUs: phoneticUs,
                pos: pos,
                meaningCn: meaningCn,
                exampleEn: exampleEn,
                exampleCn: exampleCn,
                bookId: bookId,
                lessonId: lessonId,
                wordId: wordId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordbookTable, WordbookData>(table),
                  BaseReferences<_$AppDatabase, $WordbookTable, WordbookData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordbookTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordbookTable,
      WordbookData,
      $$WordbookTableFilterComposer,
      $$WordbookTableOrderingComposer,
      $$WordbookTableAnnotationComposer,
      $$WordbookTableCreateCompanionBuilder,
      $$WordbookTableUpdateCompanionBuilder,
      (
        WordbookData,
        BaseReferences<_$AppDatabase, $WordbookTable, WordbookData>,
      ),
      WordbookData,
      PrefetchHooks Function()
    >;
typedef $$SyncShadowTableCreateCompanionBuilder =
    SyncShadowCompanion Function({
      required String tableNameCol,
      required String rowKey,
      required String hash,
      Value<int> rowid,
    });
typedef $$SyncShadowTableUpdateCompanionBuilder =
    SyncShadowCompanion Function({
      Value<String> tableNameCol,
      Value<String> rowKey,
      Value<String> hash,
      Value<int> rowid,
    });

class $$SyncShadowTableFilterComposer
    extends Composer<_$AppDatabase, $SyncShadowTable> {
  $$SyncShadowTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tableNameCol => $composableBuilder(
    column: $table.tableNameCol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowKey => $composableBuilder(
    column: $table.rowKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncShadowTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncShadowTable> {
  $$SyncShadowTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tableNameCol => $composableBuilder(
    column: $table.tableNameCol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowKey => $composableBuilder(
    column: $table.rowKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncShadowTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncShadowTable> {
  $$SyncShadowTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tableNameCol => $composableBuilder(
    column: $table.tableNameCol,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowKey =>
      $composableBuilder(column: $table.rowKey, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);
}

class $$SyncShadowTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncShadowTable,
          SyncShadowData,
          $$SyncShadowTableFilterComposer,
          $$SyncShadowTableOrderingComposer,
          $$SyncShadowTableAnnotationComposer,
          $$SyncShadowTableCreateCompanionBuilder,
          $$SyncShadowTableUpdateCompanionBuilder,
          (
            SyncShadowData,
            BaseReferences<_$AppDatabase, $SyncShadowTable, SyncShadowData>,
          ),
          SyncShadowData,
          PrefetchHooks Function()
        > {
  $$SyncShadowTableTableManager(_$AppDatabase db, $SyncShadowTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncShadowTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncShadowTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncShadowTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tableNameCol = const Value.absent(),
                Value<String> rowKey = const Value.absent(),
                Value<String> hash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncShadowCompanion(
                tableNameCol: tableNameCol,
                rowKey: rowKey,
                hash: hash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tableNameCol,
                required String rowKey,
                required String hash,
                Value<int> rowid = const Value.absent(),
              }) => SyncShadowCompanion.insert(
                tableNameCol: tableNameCol,
                rowKey: rowKey,
                hash: hash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncShadowTable, SyncShadowData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncShadowTable,
                    SyncShadowData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncShadowTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncShadowTable,
      SyncShadowData,
      $$SyncShadowTableFilterComposer,
      $$SyncShadowTableOrderingComposer,
      $$SyncShadowTableAnnotationComposer,
      $$SyncShadowTableCreateCompanionBuilder,
      $$SyncShadowTableUpdateCompanionBuilder,
      (
        SyncShadowData,
        BaseReferences<_$AppDatabase, $SyncShadowTable, SyncShadowData>,
      ),
      SyncShadowData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$LessonsTableTableManager get lessons =>
      $$LessonsTableTableManager(_db, _db.lessons);
  $$SentencesTableTableManager get sentences =>
      $$SentencesTableTableManager(_db, _db.sentences);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$LessonWordsTableTableManager get lessonWords =>
      $$LessonWordsTableTableManager(_db, _db.lessonWords);
  $$WordFormsTableTableManager get wordForms =>
      $$WordFormsTableTableManager(_db, _db.wordForms);
  $$AlignmentSilencesTableTableManager get alignmentSilences =>
      $$AlignmentSilencesTableTableManager(_db, _db.alignmentSilences);
  $$AlignmentWordsTableTableManager get alignmentWords =>
      $$AlignmentWordsTableTableManager(_db, _db.alignmentWords);
  $$StudyProgressTableTableManager get studyProgress =>
      $$StudyProgressTableTableManager(_db, _db.studyProgress);
  $$StudySessionsTableTableManager get studySessions =>
      $$StudySessionsTableTableManager(_db, _db.studySessions);
  $$WordReviewTableTableManager get wordReview =>
      $$WordReviewTableTableManager(_db, _db.wordReview);
  $$PracticeAttemptsTableTableManager get practiceAttempts =>
      $$PracticeAttemptsTableTableManager(_db, _db.practiceAttempts);
  $$WrongQuestionsTableTableManager get wrongQuestions =>
      $$WrongQuestionsTableTableManager(_db, _db.wrongQuestions);
  $$PracticeSessionsTableTableManager get practiceSessions =>
      $$PracticeSessionsTableTableManager(_db, _db.practiceSessions);
  $$ShadowingRecordsTableTableManager get shadowingRecords =>
      $$ShadowingRecordsTableTableManager(_db, _db.shadowingRecords);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$DownloadRecordsTableTableManager get downloadRecords =>
      $$DownloadRecordsTableTableManager(_db, _db.downloadRecords);
  $$AsrModelsTableTableManager get asrModels =>
      $$AsrModelsTableTableManager(_db, _db.asrModels);
  $$AiCacheTableTableManager get aiCache =>
      $$AiCacheTableTableManager(_db, _db.aiCache);
  $$WordbookTableTableManager get wordbook =>
      $$WordbookTableTableManager(_db, _db.wordbook);
  $$SyncShadowTableTableManager get syncShadow =>
      $$SyncShadowTableTableManager(_db, _db.syncShadow);
}
