import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

/// 本地 SQLite：
/// - 资源数据（books / lessons / sentences / words ...）：由资源包导入，只读；
/// - 用户数据（study_progress / practice_attempts / app_settings ...）：App 写入。
///
/// `AppDatabase.defaults()` 供运行时使用；`AppDatabase(executor)` 供测试注入内存库。
@DriftDatabase(
  tables: <Type>[
    Books,
    Lessons,
    Sentences,
    Words,
    LessonWords,
    WordForms,
    AlignmentSilences,
    AlignmentWords,
    StudyProgress,
    StudySessions,
    WordReview,
    PracticeAttempts,
    WrongQuestions,
    PracticeSessions,
    ShadowingRecords,
    AppSettings,
    DownloadRecords,
    AsrModels,
    AiCache,
    Wordbook,
    SyncShadow,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults() : super(driftDatabase(name: 'nce_app'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // v1 → v2（M5）：sentences 增加英音独立时间轴；对齐词/静音表增加口音维度。
      // 对齐表属于「可由资源包重新导入」的派生数据，旧包无对齐字段 → 直接重建空表；
      // 旧设备重装/重导新资源包（dataVersion 5）即可获得对齐数据。
      if (from < 2) {
        await m.addColumn(sentences, sentences.ukStartMs);
        await m.addColumn(sentences, sentences.ukEndMs);
        await m.drop(alignmentWords);
        await m.createTable(alignmentWords);
        await m.drop(alignmentSilences);
        await m.createTable(alignmentSilences);
      }
      // v2 → v3：新增单词本表（用户数据，保留）。
      if (from < 3) {
        await m.createTable(wordbook);
      }
      // v3 → v4：books 增加本地封面路径（资源包 dataVersion 6 起随包附带封面）。
      if (from < 4) {
        await m.addColumn(books, books.coverPath);
      }
      // v4 → v5：新增同步影子表（仅本地元数据，云端同步用）。
      if (from < 5) {
        await m.createTable(syncShadow);
      }
    },
  );
}
