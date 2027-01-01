import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SQLite schema v1：可建库并写入/读取资源与用户数据', () async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            bookId: const Value(1),
            name: '新概念英语第1册',
            subtitle: '英语初阶',
            totalLessons: 72,
            packVersion: '3',
          ),
        );
    await db
        .into(db.lessons)
        .insert(
          LessonsCompanion.insert(
            bookId: 1,
            id: 4,
            title: 'An Exciting Trip',
            indexText: '4',
            usAudio: 'audio/us/04.mp3',
          ),
        );
    await db
        .into(db.sentences)
        .insert(
          SentencesCompanion.insert(
            bookId: 1,
            lessonId: 4,
            seq: 1,
            en: 'Why is Tim finding this trip exciting?',
            cn: const Value('为什么蒂姆觉得这次旅行如此令人兴奋呢？'),
            startMs: 9850,
            endMs: 15950,
          ),
        );
    await db
        .into(db.appSettings)
        .insert(
          AppSettingsCompanion.insert(key: 'playback.speed', value: '1.0'),
        );

    final List<Book> books = await db.select(db.books).get();
    expect(books, hasLength(1));
    expect(books.single.name, '新概念英语第1册');

    final List<Lesson> lessons = await db.select(db.lessons).get();
    expect(lessons.single.title, 'An Exciting Trip');
    expect(lessons.single.sentenceCount, 0);

    final List<Sentence> sentences = await db.select(db.sentences).get();
    expect(sentences.single.startMs, 9850);
    expect(sentences.single.endMs, 15950);
    expect(sentences.single.kind, 'sentence');

    final List<AppSetting> settings = await db.select(db.appSettings).get();
    expect(settings.single.value, '1.0');
  });
}
