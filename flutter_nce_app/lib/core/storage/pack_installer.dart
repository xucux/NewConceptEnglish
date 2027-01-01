import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../db/database.dart';
import 'pack_exceptions.dart';
import 'pack_models.dart';
import 'resource_storage.dart';

/// 资源包来源（写入 download_records.source）。
enum PackSource { remote, localZip, legacy }

class InstallResult {
  const InstallResult({
    required this.bookId,
    required this.packKey,
    required this.title,
    required this.lessons,
    required this.sentences,
    required this.voices,
    required this.dataVersion,
  });

  final int bookId;
  final String packKey;
  final String title;
  final int lessons;
  final int sentences;
  final List<String> voices;
  final int dataVersion;
}

class InstalledPackRecord {
  const InstalledPackRecord({
    required this.packKey,
    required this.bookId,
    required this.title,
    required this.dataVersion,
    required this.source,
    required this.importedAt,
    required this.localPath,
  });

  final String packKey;
  final int bookId;
  final String title;
  final int dataVersion;
  final String source;
  final DateTime? importedAt;
  final String? localPath;
}

/// 资源包安装器：解压校验 → 目录切换（带旧版本备份）→ SQLite 事务导入。
///
/// 任一步失败都会回滚到安装前状态（旧目录恢复、新目录清理、事务不提交）。
class PackInstaller {
  PackInstaller({required this.db, required this.storage});

  final AppDatabase db;
  final ResourceStorage storage;

  Future<InstallResult> installZip(
    File zipFile, {
    required PackSource source,
    String? sha256,
    void Function(double progress)? onExtractProgress,
    void Function(double progress)? onImportProgress,
  }) async {
    final ExtractedPack extracted = await storage.extractToStaging(
      zipFile,
      onProgress: onExtractProgress,
    );
    final PackData pack = extracted.pack;
    final String packKey = extracted.rootKey;
    final Directory finalDir = storage.packDir(packKey);

    await storage.packsDir.create(recursive: true);
    final Directory trashDir = Directory(
      '${finalDir.path}.old_${DateTime.now().millisecondsSinceEpoch}',
    );
    bool movedOld = false;
    if (await finalDir.exists()) {
      await finalDir.rename(trashDir.path);
      movedOld = true;
    }

    try {
      await extracted.bookDir.rename(finalDir.path);
    } catch (e) {
      await ResourceStorage.deleteQuietly(extracted.stageRoot);
      if (movedOld) {
        try {
          await trashDir.rename(finalDir.path);
        } catch (_) {}
      }
      throw PackException(PackErrorCode.io, '安装资源包失败：$e');
    }

    try {
      await _importToDb(
        pack,
        source: source,
        sha256: sha256 ?? '',
        localPath: finalDir.path,
        onProgress: onImportProgress,
      );
    } catch (_) {
      // 回滚目录
      await ResourceStorage.deleteQuietly(finalDir);
      if (movedOld) {
        try {
          await trashDir.rename(finalDir.path);
        } catch (_) {}
      }
      await ResourceStorage.deleteQuietly(extracted.stageRoot);
      rethrow;
    }

    if (movedOld) {
      await ResourceStorage.deleteQuietly(trashDir);
    }
    await ResourceStorage.deleteQuietly(extracted.stageRoot);

    final int sentenceCount = pack.lessons.fold<int>(
      0,
      (int sum, PackLesson l) => sum + l.sentences.length,
    );
    return InstallResult(
      bookId: pack.bookId,
      packKey: packKey,
      title: pack.name,
      lessons: pack.lessons.length,
      sentences: sentenceCount,
      voices: pack.voices,
      dataVersion: pack.dataVersion,
    );
  }

  Future<void> _importToDb(
    PackData pack, {
    required PackSource source,
    required String sha256,
    required String localPath,
    void Function(double progress)? onProgress,
  }) async {
    final int bookId = pack.bookId;
    await db.transaction(() async {
      await (db.delete(
        db.sentences,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.lessonWords,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.alignmentSilences,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.alignmentWords,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(db.lessons)..where((t) => t.bookId.equals(bookId))).go();

      // 随包封面：优先使用包内本地文件（离线可用），缺失时回退远端 coverUrl / 渐变占位。
      String? localCoverPath;
      final String? coverFile = pack.coverFile;
      if (coverFile != null && coverFile.isNotEmpty) {
        final File cf = File(p.join(localPath, coverFile));
        if (cf.existsSync()) localCoverPath = cf.path;
      }
      await db
          .into(db.books)
          .insertOnConflictUpdate(
            BooksCompanion.insert(
              bookId: Value<int>(bookId),
              name: pack.name,
              subtitle: pack.subtitle,
              totalLessons: pack.totalLessons,
              coverUrl: Value<String?>(pack.coverUrl),
              coverPath: Value<String?>(localCoverPath),
              packVersion: pack.dataVersion.toString(),
              voicesJson: Value<String>(jsonEncode(pack.voices)),
            ),
          );

      final List<LessonsCompanion> lessonRows = <LessonsCompanion>[];
      final List<SentencesCompanion> sentenceRows = <SentencesCompanion>[];
      final List<AlignmentWordsCompanion> alignWordRows =
          <AlignmentWordsCompanion>[];
      final List<AlignmentSilencesCompanion> alignSilenceRows =
          <AlignmentSilencesCompanion>[];
      for (final PackLesson l in pack.lessons) {
        lessonRows.add(
          LessonsCompanion.insert(
            bookId: bookId,
            id: l.id,
            title: l.title,
            indexText: l.indexText,
            displayNo: Value<String?>(l.displayNo),
            usAudio: l.usAudio,
            ukAudio: Value<String?>(l.ukAudio),
            sentenceCount: Value<int>(l.sentences.length),
            wordCount: Value<int>(l.words.length),
            durationMs: Value<int>(l.durationMs),
            ukDurationMs: Value<int?>(l.ukDurationMs),
            alignSource: Value<String>(l.alignSource ?? 'lrc'),
            alignConfidence: Value<double?>(l.alignConfidence),
          ),
        );
        for (final PackSentence s in l.sentences) {
          sentenceRows.add(
            SentencesCompanion.insert(
              bookId: bookId,
              lessonId: l.id,
              seq: s.seq,
              kind: Value<String>(s.kind),
              en: s.en,
              cn: Value<String>(s.cn),
              startMs: s.startMs,
              endMs: s.endMs,
              ukStartMs: Value<int?>(s.ukStartMs),
              ukEndMs: Value<int?>(s.ukEndMs),
              alignConf: Value<double?>(s.alignConf),
              lrcStartMs: Value<int?>(s.lrcStartMs),
              lrcEndMs: Value<int?>(s.lrcEndMs),
            ),
          );
        }
        // M5：强制对齐产物（美/英音各一份词级时间戳与静音区间；旧包无 alignment 则跳过）
        final PackAlignment? alignment = l.alignment;
        if (alignment != null) {
          final Map<String, PackVoiceAlignment?> byVoice =
              <String, PackVoiceAlignment?>{
                'us': alignment.us,
                'uk': alignment.uk,
              };
          byVoice.forEach((String voice, PackVoiceAlignment? va) {
            if (va == null) return;
            for (final PackAlignWord w in va.words) {
              alignWordRows.add(
                AlignmentWordsCompanion.insert(
                  bookId: bookId,
                  lessonId: l.id,
                  voice: Value<String>(voice),
                  sentenceSeq: w.sentenceSeq,
                  seq: w.seq,
                  word: w.word,
                  startMs: w.startMs,
                  endMs: w.endMs,
                ),
              );
            }
            for (final PackAlignSilence sl in va.silences) {
              alignSilenceRows.add(
                AlignmentSilencesCompanion.insert(
                  bookId: bookId,
                  lessonId: l.id,
                  voice: Value<String>(voice),
                  startMs: sl.startMs,
                  endMs: sl.endMs,
                ),
              );
            }
          });
        }
      }
      await db.batch((Batch batch) {
        batch.insertAll(db.lessons, lessonRows);
        batch.insertAll(db.sentences, sentenceRows);
        if (alignWordRows.isNotEmpty) {
          batch.insertAll(db.alignmentWords, alignWordRows);
        }
        if (alignSilenceRows.isNotEmpty) {
          batch.insertAll(db.alignmentSilences, alignSilenceRows);
        }
      });
      onProgress?.call(0.6);

      // 词表（M3 起才有数据；逻辑先通用实现）
      final Map<String, int> wordIdByLemma = <String, int>{};
      for (final PackLesson l in pack.lessons) {
        int seq = 0;
        for (final PackWord w in l.words) {
          seq++;
          final String lemma = (w.lemma == null || w.lemma!.isEmpty)
              ? w.word
              : w.lemma!;
          int? wordId = wordIdByLemma[lemma];
          if (wordId == null) {
            final Word? existing = await (db.select(
              db.words,
            )..where((t) => t.lemma.equals(lemma))).getSingleOrNull();
            wordId = existing?.wordId;
            wordId ??= await db
                .into(db.words)
                .insert(
                  WordsCompanion.insert(
                    lemma: lemma,
                    display: w.word,
                    phoneticUk: Value<String?>(w.phoneticUk),
                    phoneticUs: Value<String?>(w.phoneticUs),
                    pos: Value<String?>(w.pos),
                    meaningCn: w.meaningCn,
                    cefr: Value<String?>(w.cefr),
                    tagsJson: Value<String>(jsonEncode(w.tags)),
                  ),
                );
            wordIdByLemma[lemma] = wordId;
          }
          await db
              .into(db.lessonWords)
              .insertOnConflictUpdate(
                LessonWordsCompanion.insert(
                  bookId: bookId,
                  lessonId: l.id,
                  wordId: wordId,
                  seq: seq,
                  meaningInLesson: Value<String?>(
                    w.meaningCn.isEmpty ? null : w.meaningCn,
                  ),
                  exampleEn: Value<String?>(w.exampleEn),
                  exampleCn: Value<String?>(w.exampleCn),
                  exampleRefSentenceSeq: Value<int?>(w.exampleRefSeq),
                ),
              );
          for (final String form in w.forms) {
            await db
                .into(db.wordForms)
                .insert(
                  WordFormsCompanion.insert(wordId: wordId, surface: form),
                  mode: InsertMode.insertOrIgnore,
                );
          }
        }
      }
      onProgress?.call(0.9);

      await db
          .into(db.downloadRecords)
          .insertOnConflictUpdate(
            DownloadRecordsCompanion.insert(
              packKey: 'NCE$bookId',
              bookId: Value<int?>(bookId),
              dataVersion: pack.dataVersion,
              source: source.name,
              status: 'installed',
              localPath: Value<String?>(localPath),
              sha256: Value<String?>(sha256.isEmpty ? null : sha256),
              importedAt: Value<DateTime?>(DateTime.now()),
            ),
          );
    });
    onProgress?.call(1);
  }

  /// 卸载某册：清理数据库记录与本地音频目录；历史练习记录保留。
  Future<void> uninstall(int bookId) async {
    final String packKey = 'NCE$bookId';
    await db.transaction(() async {
      await (db.delete(
        db.lessonWords,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.sentences,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.alignmentSilences,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.alignmentWords,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(db.lessons)..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(db.books)..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.studyProgress,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (db.delete(
        db.downloadRecords,
      )..where((t) => t.packKey.equals(packKey))).go();
    });
    await ResourceStorage.deleteQuietly(storage.packDir(packKey));
    try {
      if (await storage.packsDir.exists()) {
        await for (final FileSystemEntity e in storage.packsDir.list()) {
          if (e is Directory &&
              p.basename(e.path).startsWith('$packKey.old_')) {
            await ResourceStorage.deleteQuietly(e);
          }
        }
      }
    } catch (_) {
      // 清理残留备份失败不影响卸载结果
    }
  }

  Future<List<InstalledPackRecord>> installedPacks() async {
    final List<DownloadRecord> records = await (db.select(
      db.downloadRecords,
    )..where((t) => t.status.equals('installed'))).get();
    final List<Book> books = await db.select(db.books).get();
    final Map<int, String> names = <int, String>{
      for (final Book b in books) b.bookId: b.name,
    };
    final List<InstalledPackRecord> out = records
        .map(
          (DownloadRecord r) => InstalledPackRecord(
            packKey: r.packKey,
            bookId: r.bookId ?? 0,
            title: names[r.bookId] ?? r.packKey,
            dataVersion: r.dataVersion,
            source: r.source,
            importedAt: r.importedAt,
            localPath: r.localPath,
          ),
        )
        .toList();
    out.sort(
      (InstalledPackRecord a, InstalledPackRecord b) =>
          a.bookId.compareTo(b.bookId),
    );
    return out;
  }
}
