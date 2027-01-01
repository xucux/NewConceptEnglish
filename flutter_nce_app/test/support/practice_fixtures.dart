import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart' as dbs;

/// M4 测试用内存 SQLite 数据：2 册 3 课 + 词表/词形/句子。
class PracticeFixture {
  PracticeFixture(this.db, this.wordIds);

  final dbs.AppDatabase db;
  final Map<String, int> wordIds;

  int word(String lemma) => wordIds[lemma]!;
}

Future<PracticeFixture> createPracticeFixture() async {
  final dbs.AppDatabase database = dbs.AppDatabase(NativeDatabase.memory());

  await database
      .into(database.books)
      .insert(
        dbs.BooksCompanion.insert(
          bookId: const Value<int>(1),
          name: '新概念英语第1册',
          subtitle: '英语初阶',
          totalLessons: 2,
          packVersion: '4',
          voicesJson: const Value<String>('["us","uk"]'),
        ),
      );
  await database
      .into(database.books)
      .insert(
        dbs.BooksCompanion.insert(
          bookId: const Value<int>(2),
          name: '新概念英语第2册',
          subtitle: '实践与进步',
          totalLessons: 1,
          packVersion: '4',
          voicesJson: const Value<String>('["us","uk"]'),
        ),
      );

  await database
      .into(database.lessons)
      .insert(
        dbs.LessonsCompanion.insert(
          bookId: 1,
          id: 1,
          title: 'Excuse Me!',
          indexText: '1&2',
          usAudio: 'audio/us/l001.mp3',
          ukAudio: const Value<String?>('audio/uk/l001.mp3'),
          sentenceCount: const Value<int>(6),
          wordCount: const Value<int>(10),
          durationMs: const Value<int>(10000),
          ukDurationMs: const Value<int?>(8000),
        ),
      );
  await database
      .into(database.lessons)
      .insert(
        dbs.LessonsCompanion.insert(
          bookId: 1,
          id: 2,
          title: 'Sorry, Sir.',
          indexText: '3&4',
          usAudio: 'audio/us/l002.mp3',
          ukAudio: const Value<String?>('audio/uk/l002.mp3'),
          sentenceCount: const Value<int>(2),
          wordCount: const Value<int>(0),
          durationMs: const Value<int>(5000),
          ukDurationMs: const Value<int?>(4000),
        ),
      );
  await database
      .into(database.lessons)
      .insert(
        dbs.LessonsCompanion.insert(
          bookId: 2,
          id: 1,
          title: 'A Private Conversation',
          indexText: '1',
          usAudio: 'audio/us/l001.mp3',
          ukAudio: const Value<String?>('audio/uk/l001.mp3'),
          sentenceCount: const Value<int>(4),
          wordCount: const Value<int>(4),
          durationMs: const Value<int>(12000),
          ukDurationMs: const Value<int?>(11000),
        ),
      );

  Future<void> addSentence(
    int bookId,
    int lessonId,
    int seq,
    String en,
    String cn,
    int startMs,
    int endMs, {
    String kind = 'sentence',
  }) async {
    await database
        .into(database.sentences)
        .insert(
          dbs.SentencesCompanion.insert(
            bookId: bookId,
            lessonId: lessonId,
            seq: seq,
            kind: Value<String>(kind),
            en: en,
            cn: Value<String>(cn),
            startMs: startMs,
            endMs: endMs,
          ),
        );
  }

  // 册1 第1课
  await addSentence(1, 1, 1, 'Lesson 1', '第1课', 0, 500, kind: 'title');
  await addSentence(1, 1, 2, 'Excuse me!', '打扰一下！', 600, 1600);
  await addSentence(1, 1, 3, 'Is this your handbag?', '这是你的手提包吗？', 1600, 2600);
  await addSentence(1, 1, 4, 'My coat and my umbrella, please.', '请拿我的外套和雨伞。', 2600, 3800);
  await addSentence(1, 1, 5, 'Thank you very much.', '非常感谢。', 3800, 4800);
  await addSentence(1, 1, 6, 'I went to the theatre last week.', '上周我去剧院看戏了。', 4800, 6000);

  // 册1 第2课
  await addSentence(1, 2, 1, 'Lesson 2', '第2课', 0, 400, kind: 'title');
  await addSentence(1, 2, 2, 'Sorry, sir.', '对不起，先生。', 500, 1800);

  // 册2 第1课
  await addSentence(2, 1, 1, 'Lesson 1', '第1课', 0, 400, kind: 'title');
  await addSentence(2, 1, 2, 'I had a very good seat.', '我的座位非常好。', 500, 1800);
  await addSentence(2, 1, 3, 'I went to the theatre last week.', '上周我去剧院看戏了。', 1800, 3200);
  await addSentence(2, 1, 4, 'The play was very interesting.', '这出戏非常有趣。', 3200, 4600);

  final Map<String, int> ids = <String, int>{};

  Future<int> addWord(
    String lemma,
    String meaning, {
    String pos = 'n.',
    String phonetic = '/test/',
    String cefr = 'A2',
    List<String> tags = const <String>['核心词'],
    List<String> forms = const <String>[],
  }) async {
    final int id = await database
        .into(database.words)
        .insert(
          dbs.WordsCompanion.insert(
            lemma: lemma,
            display: lemma,
            phoneticUs: Value<String?>(phonetic),
            phoneticUk: Value<String?>(phonetic),
            pos: Value<String?>(pos),
            meaningCn: meaning,
            cefr: Value<String?>(cefr),
            tagsJson: Value<String>(jsonEncode(tags)),
          ),
        );
    ids[lemma] = id;
    for (final String form in forms) {
      await database
          .into(database.wordForms)
          .insert(
            dbs.WordFormsCompanion.insert(wordId: id, surface: form),
            mode: InsertMode.insertOrIgnore,
          );
    }
    return id;
  }

  Future<void> linkWord(
    int bookId,
    int lessonId,
    int wordId,
    int seq, {
    String? meaningInLesson,
    String? exampleEn,
    String? exampleCn,
    int? exampleSeq,
  }) async {
    await database
        .into(database.lessonWords)
        .insert(
          dbs.LessonWordsCompanion.insert(
            bookId: bookId,
            lessonId: lessonId,
            wordId: wordId,
            seq: seq,
            meaningInLesson: Value<String?>(meaningInLesson),
            exampleEn: Value<String?>(exampleEn),
            exampleCn: Value<String?>(exampleCn),
            exampleRefSentenceSeq: Value<int?>(exampleSeq),
          ),
        );
  }

  final int handbag = await addWord('handbag', '手提包', phonetic: '/ˈhændbæg/', forms: <String>['handbags']);
  final int excuse = await addWord('excuse', '原谅；劳驾', pos: 'v.', phonetic: '/ikˈskjuːz/', forms: <String>['excused']);
  final int coat = await addWord('coat', '外套', phonetic: '/kəut/', forms: <String>['coats']);
  final int umbrella = await addWord('umbrella', '雨伞', phonetic: '/ʌmˈbrelə/', forms: <String>['umbrellas']);
  final int thank = await addWord('thank', '感谢', pos: 'v.', phonetic: '/θæŋk/', forms: <String>['thanks', 'thanked']);
  final int go = await addWord('go', '去', pos: 'v.', phonetic: '/gəu/', forms: <String>['went', 'goes', 'gone']);
  final int theatre = await addWord('theatre', '剧院', phonetic: '/ˈθiətə/', forms: <String>['theatres']);
  final int week = await addWord('week', '周；星期', phonetic: '/wiːk/', forms: <String>['weeks']);
  final int very = await addWord('very', '非常', pos: 'adv.', phonetic: '/ˈveri/');
  final int please = await addWord('please', '请', pos: 'adv.', phonetic: '/pliːz/');

  await linkWord(1, 1, handbag, 1, meaningInLesson: '手提包', exampleEn: 'Is this your handbag?', exampleCn: '这是你的手提包吗？', exampleSeq: 3);
  await linkWord(1, 1, excuse, 2, meaningInLesson: '原谅；劳驾', exampleEn: 'Excuse me!', exampleCn: '打扰一下！', exampleSeq: 2);
  await linkWord(1, 1, coat, 3, meaningInLesson: '外套', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4);
  await linkWord(1, 1, umbrella, 4, meaningInLesson: '雨伞', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4);
  await linkWord(1, 1, thank, 5, meaningInLesson: '感谢', exampleEn: 'Thank you very much.', exampleCn: '非常感谢。', exampleSeq: 5);
  await linkWord(1, 1, go, 6, meaningInLesson: '去', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6);
  await linkWord(1, 1, theatre, 7, meaningInLesson: '剧院', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6);
  await linkWord(1, 1, week, 8, meaningInLesson: '周；星期', exampleEn: 'I went to the theatre last week.', exampleCn: '上周我去剧院看戏了。', exampleSeq: 6);
  await linkWord(1, 1, very, 9, meaningInLesson: '非常', exampleEn: 'Thank you very much.', exampleCn: '非常感谢。', exampleSeq: 5);
  await linkWord(1, 1, please, 10, meaningInLesson: '请', exampleEn: 'My coat and my umbrella, please.', exampleCn: '请拿我的外套和雨伞。', exampleSeq: 4);

  // 册2 第1课 4 个词（用于错题本书册筛选等）
  final int conversation = await addWord('conversation', '会话；谈话', phonetic: '/ˌkɒnvəˈseiʃən/', forms: <String>['conversations']);
  final int seat = await addWord('seat', '座位', phonetic: '/siːt/', forms: <String>['seats']);
  final int good = await addWord('good', '好的', pos: 'adj.', phonetic: '/gud/');
  final int play = await addWord('play', '戏；戏剧', phonetic: '/plei/', forms: <String>['plays']);
  await linkWord(2, 1, conversation, 1, exampleEn: 'I had a very good seat.', exampleCn: '我的座位非常好。', exampleSeq: 2);
  await linkWord(2, 1, seat, 2, exampleEn: 'I had a very good seat.', exampleCn: '我的座位非常好。', exampleSeq: 2);
  await linkWord(2, 1, good, 3, exampleEn: 'I had a very good seat.', exampleCn: '我的座位非常好。', exampleSeq: 2);
  await linkWord(2, 1, play, 4, exampleEn: 'The play was very interesting.', exampleCn: '这出戏非常有趣。', exampleSeq: 4);

  return PracticeFixture(database, ids);
}
