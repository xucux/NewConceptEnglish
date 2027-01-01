import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/db_provider.dart';
import '../../books/domain/book.dart';
import '../data/practice_repository.dart';
import '../domain/practice_generator.dart';
import '../domain/practice_session.dart';
import '../domain/practice_stats.dart';
import 'practice_service.dart';

final practiceRepositoryProvider = Provider<PracticeRepository>(
  (Ref ref) => DriftPracticeRepository(ref.watch(appDatabaseProvider)),
);

final practiceGeneratorProvider = Provider<PracticeGenerator>(
  (Ref ref) => PracticeGenerator(),
);

final practiceServiceProvider = Provider<PracticeService>(
  (Ref ref) => PracticeService(
    repository: ref.watch(practiceRepositoryProvider),
    generator: ref.watch(practiceGeneratorProvider),
  ),
);

/// 练习中心首页聚合数据。
@immutable
class PracticeDashboard {
  const PracticeDashboard({
    required this.progress,
    required this.goals,
    required this.dueCount,
    required this.wrongCount,
    required this.books,
    this.activeSession,
  });

  final DailyProgress progress;
  final DailyGoals goals;
  final int dueCount;
  final int wrongCount;
  final List<Book> books;
  final PracticeSessionState? activeSession;
}

final practiceDashboardProvider = FutureProvider<PracticeDashboard>((
  Ref ref,
) async {
  final PracticeRepository repo = ref.watch(practiceRepositoryProvider);
  final PracticeService service = ref.watch(practiceServiceProvider);
  final DateTime now = DateTime.now();
  final DailyProgress progress = await repo.loadDailyProgress(now);
  final DailyGoals goals = await service.loadGoals();
  final List<DueReviewWord> due = await repo.loadDueWords(now, limit: 100);
  final List<WrongQuestionItem> wrongs = await repo.loadWrongQuestions();
  final PracticeSessionState? active = await service.loadActiveSession();
  final List<Book> books = await repo.loadBooks();
  return PracticeDashboard(
    progress: progress,
    goals: goals,
    dueCount: due.length,
    wrongCount: wrongs.length,
    books: books,
    activeSession: active,
  );
});

final practiceDueProvider = FutureProvider<List<DueReviewWord>>((
  Ref ref,
) async {
  final PracticeRepository repo = ref.watch(practiceRepositoryProvider);
  return repo.loadDueWords(DateTime.now(), limit: 50);
});

final practiceWrongProvider = FutureProvider<List<WrongQuestionItem>>((
  Ref ref,
) async {
  final PracticeRepository repo = ref.watch(practiceRepositoryProvider);
  return repo.loadWrongQuestions();
});

final practiceStatsProvider = FutureProvider<PracticeStats>((Ref ref) async {
  final PracticeRepository repo = ref.watch(practiceRepositoryProvider);
  return repo.loadStats(DateTime.now());
});

/// 刷新练习相关页面数据（完成练习/做题/标记错题后调用）。
void invalidatePracticeData(WidgetRef ref) {
  ref.invalidate(practiceDashboardProvider);
  ref.invalidate(practiceDueProvider);
  ref.invalidate(practiceWrongProvider);
  ref.invalidate(practiceStatsProvider);
}
