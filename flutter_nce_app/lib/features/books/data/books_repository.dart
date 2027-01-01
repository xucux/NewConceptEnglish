import '../domain/book.dart';
import '../domain/lesson.dart';

/// 课程数据来源抽象。
///
/// M0 由 [MockBooksRepository] 提供假数据打通页面；
/// M1 起新增 `DriftBooksRepository`，从本地 SQLite（资源包导入）读取，本抽象不变。
abstract interface class BooksRepository {
  Future<List<Book>> getBooks();

  Future<Book?> getBook(int bookId);

  Future<List<Lesson>> getLessons(int bookId);
}

/// M0 假数据实现：仅用于打通页面与测试，**M1 会被真实数据库实现替换**。
class MockBooksRepository implements BooksRepository {
  MockBooksRepository();

  static const List<Book> _books = <Book>[
    Book(
      bookId: 1,
      name: '新概念英语第1册',
      subtitle: '英语初阶',
      totalLessons: 72,
      coverUrl:
          'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=400&h=400&fit=crop',
    ),
    Book(
      bookId: 2,
      name: '新概念英语第2册',
      subtitle: '实践与进步',
      totalLessons: 96,
      coverUrl:
          'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=400&h=400&fit=crop',
    ),
    Book(
      bookId: 3,
      name: '新概念英语第3册',
      subtitle: '培养技能',
      totalLessons: 60,
      coverUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop',
    ),
    Book(
      bookId: 4,
      name: '新概念英语第4册',
      subtitle: '流利英语',
      totalLessons: 48,
      coverUrl:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=400&h=400&fit=crop',
    ),
  ];

  // 每册只放前几课做演示（NCE2 第 4 课为补齐后的 An Exciting Trip）；M1 从资源包全量导入。
  static const Map<int, List<Lesson>> _lessons = <int, List<Lesson>>{
    1: <Lesson>[
      Lesson(id: 1, bookId: 1, title: 'Excuse Me!', indexText: '1&2', sentenceCount: 11, wordCount: 8),
      Lesson(id: 2, bookId: 1, title: 'Sorry, Sir.', indexText: '3&4', sentenceCount: 13, wordCount: 9),
      Lesson(id: 3, bookId: 1, title: 'Nice to Meet You.', indexText: '5&6', sentenceCount: 14, wordCount: 10),
      Lesson(id: 4, bookId: 1, title: 'Are You a Teacher?', indexText: '7&8', sentenceCount: 12, wordCount: 9),
      Lesson(id: 5, bookId: 1, title: 'How Are You Today?', indexText: '9&10', sentenceCount: 16, wordCount: 11),
    ],
    2: <Lesson>[
      Lesson(id: 1, bookId: 2, title: 'A Private Conversation', indexText: '1', sentenceCount: 18, wordCount: 12),
      Lesson(id: 2, bookId: 2, title: 'Breakfast or Lunch?', indexText: '2', sentenceCount: 14, wordCount: 10),
      Lesson(id: 3, bookId: 2, title: 'Please Send Me a Card', indexText: '3', sentenceCount: 15, wordCount: 11),
      Lesson(id: 4, bookId: 2, title: 'An Exciting Trip', indexText: '4', sentenceCount: 12, wordCount: 9),
    ],
    3: <Lesson>[
      Lesson(id: 1, bookId: 3, title: 'A Puma at Large', indexText: '1', sentenceCount: 28, wordCount: 14),
      Lesson(id: 2, bookId: 3, title: 'Thirteen Equals One', indexText: '2', sentenceCount: 30, wordCount: 15),
      Lesson(id: 3, bookId: 3, title: 'An Unknown Goddess', indexText: '3', sentenceCount: 33, wordCount: 16),
      Lesson(id: 4, bookId: 3, title: 'The Double Life of Alfred Bloggs', indexText: '4', sentenceCount: 27, wordCount: 13),
    ],
    4: <Lesson>[
      Lesson(id: 1, bookId: 4, title: 'Finding Fossil Man', indexText: '1', sentenceCount: 18, wordCount: 15),
      Lesson(id: 2, bookId: 4, title: 'Spare That Spider', indexText: '2', sentenceCount: 22, wordCount: 16),
      Lesson(id: 3, bookId: 4, title: 'Matterhorn Man', indexText: '3', sentenceCount: 25, wordCount: 17),
      Lesson(id: 4, bookId: 4, title: 'Seeing Hands', indexText: '4', sentenceCount: 24, wordCount: 15),
    ],
  };

  @override
  Future<List<Book>> getBooks() async => _books;

  @override
  Future<Book?> getBook(int bookId) async {
    for (final Book book in _books) {
      if (book.bookId == bookId) return book;
    }
    return null;
  }

  @override
  Future<List<Lesson>> getLessons(int bookId) async =>
      _lessons[bookId] ?? const <Lesson>[];
}
