import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/core/storage/pack_exceptions.dart';
import 'package:english_learn/core/storage/pack_installer.dart';
import 'package:english_learn/core/storage/resource_storage.dart';
import 'package:english_learn/features/books/data/drift_books_repository.dart';
import 'package:english_learn/features/lesson/data/lesson_repository.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart'
    as detail;
import 'package:english_learn/features/lesson/domain/sentence.dart' as ds;
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

Map<String, dynamic> _packJson({
  int dataVersion = 3,
  String sentenceEn = 'Excuse me!',
}) {
  return <String, dynamic>{
    'schemaVersion': 3,
    'dataVersion': dataVersion,
    'packKey': 'NCE1',
    'bookId': 1,
    'name': '新概念英语第1册',
    'subtitle': '英语初阶',
    'totalLessons': 2,
    'coverUrl': null,
    'voices': <String>['us', 'uk'],
    'lessons': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'title': 'Excuse Me!',
        'indexText': '1&2',
        'displayNo': '1-2',
        'usAudio': 'audio/us/l001.mp3',
        'ukAudio': 'audio/uk/l001.mp3',
        'durationMs': 37000,
        'ukDurationMs': 35000,
        'sentences': <Map<String, dynamic>>[
          <String, dynamic>{
            'seq': 1,
            'kind': 'title',
            'en': 'Lesson 1',
            'cn': '第1课',
            'startMs': 610,
            'endMs': 2710,
            'lrcStartMs': 610,
            'lrcEndMs': 2710,
          },
          <String, dynamic>{
            'seq': 2,
            'kind': 'sentence',
            'en': sentenceEn,
            'cn': '打扰一下！',
            'startMs': 2710,
            'endMs': 5600,
            'lrcStartMs': 2710,
            'lrcEndMs': null,
          },
        ],
        'words': <Map<String, dynamic>>[
          <String, dynamic>{
            'word': 'handbag',
            'lemma': 'handbag',
            'pos': 'n.',
            'phoneticUs': '/ˈhændbæɡ/',
            'meaningCn': '手提包',
            'cefr': 'A1',
            'tags': <String>['核心词'],
            'forms': <String>['handbags'],
            'exampleEn': 'Is this your handbag?',
            'exampleCn': '这是你的手提包吗？',
            'exampleRefSeq': 2,
          },
        ],
      },
      <String, dynamic>{
        'id': 2,
        'title': 'Sorry, Sir.',
        'indexText': '3&4',
        'displayNo': '3-4',
        'usAudio': 'audio/us/l002.mp3',
        'ukAudio': 'audio/uk/l002.mp3',
        'durationMs': 31000,
        'ukDurationMs': 30000,
        'sentences': <Map<String, dynamic>>[
          <String, dynamic>{
            'seq': 1,
            'kind': 'title',
            'en': 'Lesson 2',
            'cn': '第2课',
            'startMs': 500,
            'endMs': 1500,
            'lrcStartMs': 500,
            'lrcEndMs': 1500,
          },
          <String, dynamic>{
            'seq': 2,
            'kind': 'sentence',
            'en': 'Sorry, Sir.',
            'cn': '对不起，先生。',
            'startMs': 1500,
            'endMs': 3000,
            'lrcStartMs': 1500,
            'lrcEndMs': null,
          },
        ],
        'words': <Map<String, dynamic>>[],
      },
    ],
  };
}

List<int> _buildZip(
  Map<String, dynamic> pack, {
  List<String>? audioRels,
  String? extraEntry,
}) {
  final List<int> packBytes = utf8.encode(jsonEncode(pack));
  final Archive archive = Archive()
    ..addFile(ArchiveFile('NCE1/pack.json', packBytes.length, packBytes));
  final List<String> rels =
      audioRels ??
      <String>[
        'audio/us/l001.mp3',
        'audio/uk/l001.mp3',
        'audio/us/l002.mp3',
        'audio/uk/l002.mp3',
      ];
  for (final String rel in rels) {
    final List<int> data = List<int>.filled(20000, 7);
    archive.addFile(ArchiveFile('NCE1/$rel', data.length, data));
  }
  if (extraEntry != null) {
    final List<int> evil = utf8.encode('evil');
    archive.addFile(ArchiveFile(extraEntry, evil.length, evil));
  }
  return ZipEncoder().encode(archive);
}

File _writeZip(Directory dir, String name, List<int> bytes) {
  final File f = File('${dir.path}${Platform.pathSeparator}$name');
  f.writeAsBytesSync(bytes);
  return f;
}

void main() {
  late Directory tempDir;
  late AppDatabase db;
  late ResourceStorage storage;
  late PackInstaller installer;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('nce_installer_test_');
    db = AppDatabase(NativeDatabase.memory());
    storage = ResourceStorage(rootDir: tempDir);
    installer = PackInstaller(db: db, storage: storage);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('随包封面：pack.coverFile 存在时 books.coverPath 指向包内本地文件（离线可用）', () async {
    final Map<String, dynamic> pack = _packJson(dataVersion: 6)
      ..['coverFile'] = 'cover.jpg';
    final File zip = _writeZip(
      tempDir,
      'NCE1_cover.zip',
      _buildZip(pack, extraEntry: 'NCE1/cover.jpg'),
    );
    await installer.installZip(zip, source: PackSource.localZip);

    final Book book = (await db.select(db.books).get()).single;
    expect(book.coverPath, isNotNull);
    expect(book.coverPath!, endsWith('cover.jpg'));
    expect(File(book.coverPath!).existsSync(), isTrue);

    final dynamic repoBook = (await DriftBooksRepository(db).getBooks()).single;
    expect(repoBook.coverPath, book.coverPath);
  });

  test('安装 zip：写库（书/课/句/词/下载记录）+ 音频落盘 + 清理暂存', () async {
    final File zip = _writeZip(tempDir, 'NCE1.zip', _buildZip(_packJson()));
    final InstallResult result = await installer.installZip(
      zip,
      source: PackSource.remote,
      sha256: 'abc123',
    );

    expect(result.bookId, 1);
    expect(result.packKey, 'NCE1');
    expect(result.lessons, 2);
    expect(result.sentences, 4);
    expect(result.voices, <String>['us', 'uk']);

    final List<Book> books = await db.select(db.books).get();
    expect(books, hasLength(1));
    expect(books.single.name, '新概念英语第1册');
    expect(books.single.totalLessons, 2);
    expect(books.single.voicesJson, '["us","uk"]');
    expect(books.single.packVersion, '3');

    final List<Lesson> lessons = await db.select(db.lessons).get();
    expect(lessons, hasLength(2));
    final Lesson l1 = lessons.firstWhere((Lesson l) => l.id == 1);
    expect(l1.title, 'Excuse Me!');
    expect(l1.sentenceCount, 2);
    expect(l1.wordCount, 1);
    expect(l1.durationMs, 37000);
    expect(l1.ukDurationMs, 35000);
    expect(l1.usAudio, 'audio/us/l001.mp3');
    expect(l1.alignSource, 'lrc');

    final List<Sentence> sentences = await db.select(db.sentences).get();
    expect(sentences, hasLength(4));
    final Sentence s = sentences.firstWhere(
      (Sentence x) => x.lessonId == 1 && x.seq == 2,
    );
    expect(s.en, 'Excuse me!');
    expect(s.kind, 'sentence');
    expect(s.startMs, 2710);
    expect(s.endMs, 5600);
    expect(s.lrcEndMs, isNull);

    final List<Word> words = await db.select(db.words).get();
    expect(words, hasLength(1));
    expect(words.single.lemma, 'handbag');
    expect(words.single.tagsJson, '["核心词"]');
    final List<LessonWord> lws = await db.select(db.lessonWords).get();
    expect(lws, hasLength(1));
    expect(lws.single.lessonId, 1);
    expect(lws.single.exampleRefSentenceSeq, 2);
    expect(await db.select(db.wordForms).get(), hasLength(1));

    final List<DownloadRecord> recs = await db.select(db.downloadRecords).get();
    expect(recs, hasLength(1));
    expect(recs.single.packKey, 'NCE1');
    expect(recs.single.status, 'installed');
    expect(recs.single.source, 'remote');
    expect(recs.single.dataVersion, 3);
    expect(recs.single.sha256, 'abc123');
    expect(recs.single.importedAt, isNotNull);

    // 文件落盘
    expect(
      File(storage.resolvePackFile('NCE1', 'audio/us/l001.mp3')).existsSync(),
      isTrue,
    );
    expect(
      File(storage.resolvePackFile('NCE1', 'audio/uk/l002.mp3')).existsSync(),
      isTrue,
    );
    expect(
      File(
        '${storage.packDir('NCE1').path}${Platform.pathSeparator}pack.json',
      ).existsSync(),
      isTrue,
    );
    // 暂存目录清理
    final List<String> leftovers = storage.tmpDir.existsSync()
        ? storage.tmpDir
              .listSync()
              .where((FileSystemEntity e) => e.path.contains('stage_'))
              .map((FileSystemEntity e) => e.path)
              .toList()
        : <String>[];
    expect(leftovers, isEmpty);

    // DriftBooksRepository 从库中读回
    final DriftBooksRepository repo = DriftBooksRepository(db);
    final repoBooks = await repo.getBooks();
    expect(repoBooks, hasLength(1));
    final repoLessons = await repo.getLessons(1);
    expect(repoLessons, hasLength(2));
    expect(await repo.getBook(99), isNull);
  });

  test('重复导入同一册：覆盖旧数据不产生重复行', () async {
    final File v3 = _writeZip(tempDir, 'v3.zip', _buildZip(_packJson()));
    await installer.installZip(v3, source: PackSource.remote);

    final File v4 = _writeZip(
      tempDir,
      'v4.zip',
      _buildZip(_packJson(dataVersion: 4, sentenceEn: 'Excuse me, please!')),
    );
    await installer.installZip(v4, source: PackSource.localZip);

    final List<Book> books = await db.select(db.books).get();
    expect(books, hasLength(1));
    expect(books.single.packVersion, '4');

    final List<Lesson> lessons = await db.select(db.lessons).get();
    expect(lessons, hasLength(2));

    final List<Sentence> sentences = await db.select(db.sentences).get();
    expect(sentences, hasLength(4));
    final Sentence s2 = sentences.firstWhere(
      (Sentence x) => x.lessonId == 1 && x.seq == 2,
    );
    expect(s2.en, 'Excuse me, please!');

    final List<DownloadRecord> recs = await db.select(db.downloadRecords).get();
    expect(recs, hasLength(1));
    expect(recs.single.source, 'localZip');
    expect(recs.single.dataVersion, 4);
    // 词表去重（同一 lemma 只保留一行）
    expect(await db.select(db.words).get(), hasLength(1));
  });

  test('卸载：删除库记录与本地目录', () async {
    final File zip = _writeZip(tempDir, 'NCE1.zip', _buildZip(_packJson()));
    await installer.installZip(zip, source: PackSource.remote);
    expect((await installer.installedPacks()), hasLength(1));

    await installer.uninstall(1);

    expect(await db.select(db.books).get(), isEmpty);
    expect(await db.select(db.lessons).get(), isEmpty);
    expect(await db.select(db.sentences).get(), isEmpty);
    expect(await db.select(db.downloadRecords).get(), isEmpty);
    expect(storage.packDir('NCE1').existsSync(), isFalse);
    expect(await installer.installedPacks(), isEmpty);
  });

  test('拒绝路径穿越的恶意 zip（且不写出任何文件）', () async {
    final File bad = _writeZip(
      tempDir,
      'bad.zip',
      _buildZip(_packJson(), extraEntry: 'NCE1/../../evil.txt'),
    );
    await expectLater(
      installer.installZip(bad, source: PackSource.localZip),
      throwsA(
        isA<PackException>().having(
          (PackException e) => e.code,
          'code',
          PackErrorCode.zipUnsafe,
        ),
      ),
    );
    expect(storage.packDir('NCE1').existsSync(), isFalse);
    expect(await db.select(db.books).get(), isEmpty);
    expect(
      File(
        '${tempDir.parent.path}${Platform.pathSeparator}evil.txt',
      ).existsSync(),
      isFalse,
    );
  });

  test('拒绝非 v3 schema 的 pack.json', () async {
    final Map<String, dynamic> old = _packJson()..['schemaVersion'] = 2;
    final File zip = _writeZip(tempDir, 'old.zip', _buildZip(old));
    await expectLater(
      installer.installZip(zip, source: PackSource.localZip),
      throwsA(
        isA<PackException>().having(
          (PackException e) => e.code,
          'code',
          PackErrorCode.invalidPack,
        ),
      ),
    );
    expect(await db.select(db.books).get(), isEmpty);
  });

  test('缺少音频文件的包被拒绝，且不影响已安装版本', () async {
    final File good = _writeZip(tempDir, 'good.zip', _buildZip(_packJson()));
    await installer.installZip(good, source: PackSource.remote);

    final File broken = _writeZip(
      tempDir,
      'broken.zip',
      _buildZip(
        _packJson(dataVersion: 9),
        audioRels: <String>['audio/us/l001.mp3'], // 缺 3 个音频
      ),
    );
    await expectLater(
      installer.installZip(broken, source: PackSource.localZip),
      throwsA(
        isA<PackException>().having(
          (PackException e) => e.code,
          'code',
          PackErrorCode.invalidPack,
        ),
      ),
    );

    final List<Book> books = await db.select(db.books).get();
    expect(books.single.packVersion, '3');
    expect(await db.select(db.lessons).get(), hasLength(2));
    expect(
      File(storage.resolvePackFile('NCE1', 'audio/uk/l002.mp3')).existsSync(),
      isTrue,
    );
  });

  test('安装 v5 包（dataVersion 5 + alignment）：写英音独立时间轴与词级/静音表，仓库按口音读出', () async {
    final Map<String, dynamic> pack = _packJson(dataVersion: 5);
    final Map<String, dynamic> lesson =
        (pack['lessons'] as List<dynamic>).first as Map<String, dynamic>;
    lesson['alignSource'] = 'asr-v1';
    lesson['alignConfidence'] = 0.95;
    final Map<String, dynamic> s2Json =
        ((lesson['sentences'] as List<dynamic>)[1]) as Map<String, dynamic>;
    s2Json['startMs'] = 2700;
    s2Json['endMs'] = 5500;
    s2Json['ukStartMs'] = 2600;
    s2Json['ukEndMs'] = 5200;
    s2Json['alignConf'] = 0.95;
    lesson['alignment'] = <String, dynamic>{
      'us': <String, dynamic>{
        'source': 'asr-v1',
        'confidence': 0.95,
        'sentences': <Map<String, dynamic>>[
          <String, dynamic>{
            'seq': 1,
            'startMs': 610,
            'endMs': 2600,
            'conf': 0.9,
          },
          <String, dynamic>{
            'seq': 2,
            'startMs': 2700,
            'endMs': 5500,
            'conf': 0.95,
          },
        ],
        'words': <Map<String, dynamic>>[
          <String, dynamic>{
            'sentenceSeq': 2,
            'seq': 1,
            'word': 'excuse',
            'startMs': 2700,
            'endMs': 3300,
          },
          <String, dynamic>{
            'sentenceSeq': 2,
            'seq': 2,
            'word': 'me',
            'startMs': 3300,
            'endMs': 3800,
          },
        ],
        'silences': <Map<String, dynamic>>[
          <String, dynamic>{'startMs': 0, 'endMs': 610},
          <String, dynamic>{'startMs': 2600, 'endMs': 2700},
        ],
      },
      'uk': <String, dynamic>{
        'source': 'asr-v1',
        'confidence': 0.9,
        'sentences': <Map<String, dynamic>>[
          <String, dynamic>{
            'seq': 1,
            'startMs': 500,
            'endMs': 2500,
            'conf': 0.85,
          },
          <String, dynamic>{
            'seq': 2,
            'startMs': 2600,
            'endMs': 5200,
            'conf': 0.9,
          },
        ],
        'words': <Map<String, dynamic>>[
          <String, dynamic>{
            'sentenceSeq': 2,
            'seq': 1,
            'word': 'excuse',
            'startMs': 2600,
            'endMs': 3100,
          },
        ],
        'silences': <Map<String, dynamic>>[
          <String, dynamic>{'startMs': 0, 'endMs': 500},
        ],
      },
    };
    final List<String> audioRels = <String>[
      'audio/us/l001.mp3',
      'audio/uk/l001.mp3',
      'audio/us/l002.mp3',
      'audio/uk/l002.mp3',
    ];
    final List<int> packBytes = utf8.encode(jsonEncode(pack));
    final Archive archive = Archive()
      ..addFile(ArchiveFile('NCE1/pack.json', packBytes.length, packBytes));
    for (final String rel in audioRels) {
      final List<int> data = List<int>.filled(20000, 7);
      archive.addFile(ArchiveFile('NCE1/$rel', data.length, data));
    }
    final File zip = _writeZip(
      tempDir,
      'NCE1_v5.zip',
      ZipEncoder().encode(archive),
    );
    // PackInstaller 从 zip 读 PackData：可由 zip 解析（同现有用例）
    final InstallResult result = await installer.installZip(
      zip,
      source: PackSource.localZip,
    );
    expect(result.lessons, 2);

    final List<Lesson> lessons = await db.select(db.lessons).get();
    final Lesson l1 = lessons.firstWhere((Lesson l) => l.id == 1);
    expect(l1.alignSource, 'asr-v1');
    expect(l1.alignConfidence, 0.95);

    final List<Sentence> sentences = await db.select(db.sentences).get();
    final Sentence s2 = sentences.firstWhere(
      (Sentence x) => x.lessonId == 1 && x.seq == 2,
    );
    expect(s2.startMs, 2700);
    expect(s2.endMs, 5500);
    expect(s2.ukStartMs, 2600);
    expect(s2.ukEndMs, 5200);
    expect(s2.alignConf, 0.95);
    expect(s2.lrcStartMs, 2710); // 原始 LRC 保留备查

    final List<AlignmentWord> words = await db.select(db.alignmentWords).get();
    expect(words.where((AlignmentWord w) => w.voice == 'us').length, 2);
    expect(words.where((AlignmentWord w) => w.voice == 'uk').length, 1);
    final List<AlignmentSilence> silences = await db
        .select(db.alignmentSilences)
        .get();
    expect(silences.where((AlignmentSilence s) => s.voice == 'us').length, 2);
    expect(silences.where((AlignmentSilence s) => s.voice == 'uk').length, 1);

    final DriftLessonRepository repo = DriftLessonRepository(db);
    final detail.LessonDetail detailData = await repo.loadLesson(1, 1);
    final ds.Sentence loaded = detailData.sentences.firstWhere(
      (ds.Sentence s) => s.seq == 2,
    );
    expect(loaded.ukStartMs, 2600);
    expect(loaded.ukEndMs, 5200);
    expect(detailData.silencesUs, hasLength(2));
    expect(detailData.silencesUk, hasLength(1));
    expect(detailData.wordsUs, hasLength(2));
    expect(detailData.wordsUk, hasLength(1));
    expect(detailData.hasAlignment, isTrue);
  });
}
