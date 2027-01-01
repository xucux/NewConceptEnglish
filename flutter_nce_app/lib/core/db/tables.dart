import 'package:drift/drift.dart';

/// ---------------------------------------------------------------------------
/// 资源数据（随「资源包 v3」导入，App 内只读）
/// 命名与计划文档 §3.4 对应；主键统一包含 bookId，便于按册事务导入/删除。
/// ---------------------------------------------------------------------------

/// 书册：books
class Books extends Table {
  IntColumn get bookId => integer()();
  TextColumn get name => text()();
  TextColumn get subtitle => text()();
  IntColumn get totalLessons => integer()();
  TextColumn get coverUrl => text().nullable()();

  /// 随资源包导入的本地封面绝对路径（dataVersion ≥ 6；为空时回退 coverUrl / 渐变占位）。
  TextColumn get coverPath => text().nullable()();
  TextColumn get packVersion => text()();
  TextColumn get voicesJson => text().withDefault(const Constant('["us","uk"]'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId};
}

/// 课次：lessons（课次 id 在册内唯一，故用 (bookId, id) 复合主键）
class Lessons extends Table {
  IntColumn get bookId => integer()();
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get indexText => text()();
  TextColumn get displayNo => text().nullable()();
  TextColumn get usAudio => text()();
  TextColumn get ukAudio => text().nullable()();
  IntColumn get sentenceCount => integer().withDefault(const Constant(0))();
  IntColumn get wordCount => integer().withDefault(const Constant(0))();
  TextColumn get alignSource => text().nullable()();
  RealColumn get alignConfidence => real().nullable()();
  // 音频时长：durationMs=美音（LRC 时间轴对应美音），ukDurationMs=英音独立录音
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  IntColumn get ukDurationMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, id};
}

/// 句子：sentences（对齐后的起止时间以 startMs/endMs 为准，lrc 原始时间保留备查）
class Sentences extends Table {
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  IntColumn get seq => integer()();
  TextColumn get kind => text().withDefault(const Constant('sentence'))();
  TextColumn get en => text()();
  TextColumn get cn => text().withDefault(const Constant(''))();
  IntColumn get startMs => integer()();
  IntColumn get endMs => integer()();
  // M5：英音独立强制对齐后的句边界（为空时 App 回退按 ukDurationMs/durationMs 缩放）
  IntColumn get ukStartMs => integer().nullable()();
  IntColumn get ukEndMs => integer().nullable()();
  RealColumn get alignConf => real().nullable()();
  IntColumn get lrcStartMs => integer().nullable()();
  IntColumn get lrcEndMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, lessonId, seq};
}

/// 全局词库：words（由 AI 清洗流水线产出）
class Words extends Table {
  IntColumn get wordId => integer().autoIncrement()();
  TextColumn get lemma => text().unique()();
  TextColumn get display => text()();
  TextColumn get phoneticUk => text().nullable()();
  TextColumn get phoneticUs => text().nullable()();
  TextColumn get pos => text().nullable()();
  TextColumn get meaningCn => text()();
  TextColumn get cefr => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get otherMeaningsJson => text().withDefault(const Constant('[]'))();
}

/// 课-词关联：lesson_words
class LessonWords extends Table {
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  IntColumn get wordId => integer()();
  IntColumn get seq => integer()();
  TextColumn get meaningInLesson => text().nullable()();
  TextColumn get exampleEn => text().nullable()();
  TextColumn get exampleCn => text().nullable()();
  IntColumn get exampleRefSentenceSeq => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey =>
      <Column<Object>>{bookId, lessonId, wordId};
}

/// 词形变化：word_forms（供文本匹配/填空）
class WordForms extends Table {
  IntColumn get wordId => integer()();
  TextColumn get surface => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{wordId, surface};
}

/// 静音区间：alignment_silences（运行时轻量校准用；M5 起按口音 voice 区分）
class AlignmentSilences extends Table {
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  TextColumn get voice => text().withDefault(const Constant('us'))();
  IntColumn get startMs => integer()();
  IntColumn get endMs => integer()();

  @override
  Set<Column<Object>> get primaryKey =>
      <Column<Object>>{bookId, lessonId, voice, startMs};
}

/// 词级时间戳：alignment_words（跟读逐词高亮 / 单词片段播放用；M5 起按口音 voice 区分）
class AlignmentWords extends Table {
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  TextColumn get voice => text().withDefault(const Constant('us'))();
  IntColumn get sentenceSeq => integer()();
  IntColumn get seq => integer()();
  TextColumn get word => text()();
  IntColumn get startMs => integer()();
  IntColumn get endMs => integer()();

  @override
  Set<Column<Object>> get primaryKey =>
      <Column<Object>>{bookId, lessonId, voice, sentenceSeq, seq};
}

/// ---------------------------------------------------------------------------
/// 用户数据（可写）
/// ---------------------------------------------------------------------------

/// 学习进度：study_progress
class StudyProgress extends Table {
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  IntColumn get lastSentenceSeq => integer().withDefault(const Constant(0))();
  IntColumn get lastPositionMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastStudiedAt => dateTime().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, lessonId};
}

/// 学习会话：study_sessions
class StudySessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get mode => text()();
  IntColumn get sentencesPlayed => integer().withDefault(const Constant(0))();
}

/// 词级复习调度（简化 SM-2）：word_review
class WordReview extends Table {
  IntColumn get wordId => integer()();
  RealColumn get ease => real().withDefault(const Constant(2.5))();
  RealColumn get intervalDays => real().withDefault(const Constant(0))();
  DateTimeColumn get dueAt => dateTime().nullable()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get lastGrade => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{wordId};
}

/// 练习作答明细：practice_attempts
class PracticeAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get refType => text()();
  TextColumn get refKey => text()();
  BoolColumn get isCorrect => boolean().nullable()();
  RealColumn get score => real().nullable()();
  TextColumn get userAnswer => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get durationMs => integer().nullable()();
}

/// 错题本：wrong_questions
class WrongQuestions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get refType => text()();
  TextColumn get refKey => text()();
  TextColumn get payloadJson => text()();
  IntColumn get wrongCount => integer().withDefault(const Constant(1))();
  DateTimeColumn get lastWrongAt => dateTime()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

/// 练习会话汇总：practice_sessions
class PracticeSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
  IntColumn get correct => integer().withDefault(const Constant(0))();
  RealColumn get score => real().nullable()();
}

/// 跟读评分记录：shadowing_records
class ShadowingRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer()();
  IntColumn get lessonId => integer()();
  IntColumn get sentenceSeq => integer()();
  RealColumn get score => real()();
  TextColumn get detailJson => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// 偏好设置：app_settings（key-value）
class AppSettings extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

/// 资源包导入/下载记录：download_records
class DownloadRecords extends Table {
  TextColumn get packKey => text()();
  IntColumn get bookId => integer().nullable()();
  IntColumn get dataVersion => integer()();
  TextColumn get source => text()();
  TextColumn get status => text()();
  TextColumn get localPath => text().nullable()();
  TextColumn get sha256 => text().nullable()();
  DateTimeColumn get importedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{packKey};
}

/// 端侧 ASR 模型下载管理：asr_models
class AsrModels extends Table {
  TextColumn get id => text()();
  TextColumn get role => text()();
  TextColumn get version => text()();
  TextColumn get localPath => text().nullable()();
  TextColumn get sha256 => text().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  TextColumn get status => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get downloadedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 单词本：收藏的单词（保存快照，资源包删除/重导后仍保留）。
class Wordbook extends Table {
  TextColumn get lemma => text()();
  TextColumn get display => text()();
  TextColumn get phoneticUk => text().nullable()();
  TextColumn get phoneticUs => text().nullable()();
  TextColumn get pos => text().nullable()();
  TextColumn get meaningCn => text()();
  TextColumn get exampleEn => text().nullable()();
  TextColumn get exampleCn => text().nullable()();
  IntColumn get bookId => integer().nullable()();
  IntColumn get lessonId => integer().nullable()();
  IntColumn get wordId => integer().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{lemma};
}

/// 可选 AI 增强缓存：ai_cache
class AiCache extends Table {
  TextColumn get key => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}


/// 同步影子表：记录上次同步时每个表格行的内容哈希，用于检测本地新增/修改/删除。
/// 仅保存 rowKey 与 payload 的 sha256；不含任何业务数据，退出登录/切换账号时清空。
class SyncShadow extends Table {
  @override
  String get tableName => 'sync_shadow';

  TextColumn get tableNameCol => text().named('table_name')();
  TextColumn get rowKey => text().named('row_key')();
  TextColumn get hash => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{tableNameCol, rowKey};
}
