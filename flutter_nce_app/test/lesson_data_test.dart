import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/features/lesson/data/lesson_repository.dart';
import 'package:english_learn/features/lesson/data/study_progress_store.dart';
import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            bookId: const Value<int>(1),
            name: '新概念英语第1册',
            subtitle: '英语初阶',
            totalLessons: 1,
            packVersion: '3',
            voicesJson: const Value<String>('["us","uk"]'),
          ),
        );
    await db
        .into(db.lessons)
        .insert(
          LessonsCompanion.insert(
            bookId: 1,
            id: 1,
            title: 'Excuse Me!',
            indexText: '1&2',
            displayNo: const Value<String?>('1-2'),
            usAudio: 'audio/us/l001.mp3',
            ukAudio: const Value<String?>('audio/uk/l001.mp3'),
            sentenceCount: const Value<int>(2),
            wordCount: const Value<int>(1),
            durationMs: const Value<int>(37000),
            ukDurationMs: const Value<int?>(35000),
          ),
        );
    await db
        .into(db.sentences)
        .insert(
          SentencesCompanion.insert(
            bookId: 1,
            lessonId: 1,
            seq: 1,
            en: 'Lesson 1',
            cn: const Value<String>('第1课'),
            startMs: 610,
            endMs: 2710,
            kind: const Value<String>('title'),
          ),
        );
    await db
        .into(db.sentences)
        .insert(
          SentencesCompanion.insert(
            bookId: 1,
            lessonId: 1,
            seq: 2,
            en: 'Excuse me!',
            cn: const Value<String>('打扰一下！'),
            startMs: 2710,
            endMs: 5600,
          ),
        );
    final int wordId = await db
        .into(db.words)
        .insert(
          WordsCompanion.insert(
            lemma: 'handbag',
            display: 'handbag',
            meaningCn: '手提包',
            phoneticUs: const Value<String?>('/ˈhændbæɡ/'),
            phoneticUk: const Value<String?>('/ˈhændbæɡ/'),
            pos: const Value<String?>('n.'),
          ),
        );
    await db
        .into(db.lessonWords)
        .insert(
          LessonWordsCompanion.insert(
            bookId: 1,
            lessonId: 1,
            wordId: wordId,
            seq: 1,
            meaningInLesson: const Value<String?>('（女用）手提包'),
            exampleEn: const Value<String?>('Is this your handbag?'),
            exampleCn: const Value<String?>('这是你的手提包吗？'),
            exampleRefSentenceSeq: const Value<int?>(2),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  test('DriftLessonRepository 读取课文、句子（按 seq）、单词（含本课释义）与发音列表', () async {
    final DriftLessonRepository repo = DriftLessonRepository(db);
    final LessonDetail detail = await repo.loadLesson(1, 1);

    expect(detail.lesson.title, 'Excuse Me!');
    expect(detail.lesson.indexText, '1&2');
    expect(detail.lesson.usAudio, 'audio/us/l001.mp3');
    expect(detail.lesson.ukAudio, 'audio/uk/l001.mp3');
    expect(detail.lesson.durationMs, 37000);
    expect(detail.lesson.ukDurationMs, 35000);
    expect(detail.bookVoices, <String>['us', 'uk']);
    expect(detail.hasUkRecording, isTrue);

    expect(detail.sentences, hasLength(2));
    expect(detail.sentences.first.seq, 1);
    expect(detail.sentences.first.kind, 'title');
    expect(detail.sentences.last.en, 'Excuse me!');
    expect(detail.sentences.last.cn, '打扰一下！');
    expect(detail.sentences.last.startMs, 2710);
    expect(detail.sentences.last.endMs, 5600);

    expect(detail.words, hasLength(1));
    expect(detail.words.single.word.lemma, 'handbag');
    expect(detail.words.single.meaningCn, '（女用）手提包');
    expect(detail.words.single.exampleEn, 'Is this your handbag?');
    expect(detail.words.single.exampleRefSentenceSeq, 2);
    expect(detail.words.single.word.phoneticUs, '/ˈhændbæɡ/');
    expect(detail.words.single.word.pos, 'n.');
  });

  test('DriftLessonRepository 未找到课次 → LessonLoadException', () async {
    final DriftLessonRepository repo = DriftLessonRepository(db);
    await expectLater(
      repo.loadLesson(1, 99),
      throwsA(
        isA<LessonLoadException>().having(
          (LessonLoadException e) => e.message,
          'message',
          contains('未找到第 99 课'),
        ),
      ),
    );
  });

  test('DriftStudyProgressStore 保存/读取/更新进度', () async {
    final DriftStudyProgressStore store = DriftStudyProgressStore(db);
    expect(await store.load(1, 1), isNull);

    await store.save(
      1,
      1,
      lastSentenceSeq: 2,
      lastPositionMs: 3400,
      completed: false,
    );
    final StudyProgressRecord? first = await store.load(1, 1);
    expect(first, isNotNull);
    expect(first!.lastSentenceSeq, 2);
    expect(first.lastPositionMs, 3400);
    expect(first.completed, isFalse);
    expect(first.lastStudiedAt, isNotNull);

    await store.save(
      1,
      1,
      lastSentenceSeq: 3,
      lastPositionMs: 7000,
      completed: true,
    );
    final StudyProgressRecord? second = await store.load(1, 1);
    expect(second!.lastSentenceSeq, 3);
    expect(second.lastPositionMs, 7000);
    expect(second.completed, isTrue);
  });
}
