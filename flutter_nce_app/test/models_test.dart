import 'package:english_learn/features/books/domain/book.dart';
import 'package:english_learn/features/books/domain/lesson.dart';
import 'package:english_learn/features/lesson/domain/playback_options.dart';
import 'package:english_learn/features/lesson/domain/sentence.dart';
import 'package:english_learn/features/lesson/domain/word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Book.fromJson 兼容 v2 资源字段并带默认值', () {
    final Book book = Book.fromJson(<String, Object?>{
      'book_id': 1,
      'book_name': '新概念英语第1册',
      'book_subtitle': '英语初阶',
      'book_total_lessons': 72,
      'book_cover': 'https://example.com/cover.png',
    });

    expect(book.bookId, 1);
    expect(book.name, '新概念英语第1册');
    expect(book.subtitle, '英语初阶');
    expect(book.totalLessons, 72);
    expect(book.coverUrl, 'https://example.com/cover.png');
    expect(book.voices, <String>['us', 'uk']);
  });

  test('Lesson.fromJson 兼容 v2 字段与默认值', () {
    final Lesson lesson = Lesson.fromJson(<String, Object?>{
      'id': 4,
      'title': 'An Exciting Trip',
      'indexName': '4',
      'audioPath': 'audio/us/04.mp3',
      'britishAudioPath': 'audio/uk/04.mp3',
    });

    expect(lesson.id, 4);
    expect(lesson.title, 'An Exciting Trip');
    expect(lesson.indexText, '4');
    expect(lesson.usAudio, 'audio/us/04.mp3');
    expect(lesson.ukAudio, 'audio/uk/04.mp3');
    expect(lesson.sentenceCount, 0);
  });

  test('Sentence / Word 序列化往返一致', () {
    const Sentence sentence = Sentence(
      seq: 1,
      en: 'Excuse me!',
      cn: '打扰一下！',
      startMs: 610,
      endMs: 2710,
    );
    expect(Sentence.fromJson(sentence.toJson()), sentence);

    const Word word = Word(
      id: 1,
      lemma: 'handbag',
      display: 'handbag',
      meaningCn: '手提包',
      phoneticUs: '/ˈhændbæɡ/',
      tags: <String>['核心词'],
    );
    expect(Word.fromJson(word.toJson()), word);
  });

  test('文本显示模式按 EN → EN+CN → CN → EN 循环', () {
    expect(TextDisplayMode.en.next, TextDisplayMode.enAndCn);
    expect(TextDisplayMode.enAndCn.next, TextDisplayMode.cn);
    expect(TextDisplayMode.cn.next, TextDisplayMode.en);
  });
}
