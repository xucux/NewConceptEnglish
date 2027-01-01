import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_provider.dart';
import '../data/wordbook_repository.dart';
import '../domain/wordbook_entry.dart';

final wordbookRepositoryProvider = Provider<WordbookRepository>(
  (Ref ref) => WordbookRepository(ref.watch(appDatabaseProvider)),
);

/// 单词本实时列表（数据库变化自动刷新）；无数据库/测试环境退回空列表。
final wordbookListProvider = StreamProvider<List<WordbookEntry>>((Ref ref) {
  final WordbookRepository repo = ref.watch(wordbookRepositoryProvider);
  return repo.watchAll();
});

/// 当前已收录单词的 lemma 集合（课文页高亮已收录状态用）。
final wordbookLemmasProvider = Provider<Set<String>>((Ref ref) {
  final List<WordbookEntry> list =
      ref.watch(wordbookListProvider).value ?? const <WordbookEntry>[];
  return list.map((WordbookEntry e) => e.lemma).toSet();
});
