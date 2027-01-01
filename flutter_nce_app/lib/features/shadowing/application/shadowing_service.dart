import 'dart:convert';

import '../../../core/db/database.dart';
import '../../practice/data/practice_repository.dart';
import '../domain/shadowing_scorer.dart';

/// 跟读评分落库：practice_attempts（每次评分）+ shadowing_records（明细）+
/// 错句/错词收录 wrong_questions（未通过或存在错词时，同句未解决则累加）。
class ShadowingService {
  ShadowingService({required this.db, required this.practiceRepository});

  final AppDatabase db;
  final PracticeRepository practiceRepository;

  Future<void> saveResult({
    required int bookId,
    required int lessonId,
    required int sentenceSeq,
    required String sentenceEn,
    required String sentenceCn,
    required ShadowingScore score,
    required int recordedDurationMs,
    DateTime? now,
  }) async {
    final DateTime ts = now ?? DateTime.now();
    final String refKey = '$bookId:$lessonId:$sentenceSeq';
    final Map<String, dynamic> detail = <String, dynamic>{
      'rawVersion': 1,
      'sentenceEn': sentenceEn,
      'sentenceCn': sentenceCn,
      'recordedDurationMs': recordedDurationMs,
      'score': score.toJson(),
    };
    await db
        .into(db.shadowingRecords)
        .insert(
          ShadowingRecordsCompanion.insert(
            bookId: bookId,
            lessonId: lessonId,
            sentenceSeq: sentenceSeq,
            score: score.total.toDouble(),
            detailJson: jsonEncode(detail),
            createdAt: ts,
          ),
        );
    await practiceRepository.recordAttempt(
      PracticeAttemptRecord(
        kind: 'shadowing',
        refType: 'sentence',
        refKey: refKey,
        isCorrect: score.passed,
        score: score.total.toDouble(),
        userAnswer: score.recognizedText,
        createdAt: ts,
        durationMs: recordedDurationMs,
      ),
    );
    final bool hasWordIssue = score.words.any(
      (ShadowWordResult w) => w.status != ShadowWordStatus.correct,
    );
    if (!score.passed || hasWordIssue) {
      await practiceRepository.addWrongQuestion(
        kind: 'shadowing',
        refType: 'sentence',
        refKey: refKey,
        payloadJson: jsonEncode(<String, dynamic>{
          'bookId': bookId,
          'lessonId': lessonId,
          'sentenceSeq': sentenceSeq,
          'en': sentenceEn,
          'cn': sentenceCn,
          'score': score.total,
          'wrongWords': score.words
              .where(
                (ShadowWordResult w) => w.status != ShadowWordStatus.correct,
              )
              .map((ShadowWordResult w) => w.word)
              .toList(),
        }),
        now: ts,
      );
    } else {
      // 本次通过且无错词：消除该句历史错题
      await practiceRepository.resolveWrongByRef(
        'shadowing',
        'sentence',
        refKey,
        ts,
      );
    }
  }
}
