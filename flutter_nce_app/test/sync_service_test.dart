import 'package:drift/drift.dart' show QueryRow;
import 'package:drift/native.dart';
import 'package:english_learn/core/constants.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/features/sync/data/sync_service.dart';
import 'package:english_learn/features/sync/domain/sync_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_sync_api.dart';

/// 一台「设备」= 独立 SQLite 内存库 + 独立 SharedPreferences + 共享同一个假服务端。
class Device {
  Device(this.api, this.db, this.prefs)
    : service = SyncService(db: db, prefs: prefs, api: api);

  final FakeSyncApi api;
  final AppDatabase db;
  final SharedPreferences prefs;
  final SyncService service;
  String token = '';
  String username = '';
  String serverUrl = 'http://test.local:8080';

  Future<void> register(String name, String password) async {
    final SyncAuthResult res = await api.register(serverUrl, name, password);
    token = res.token;
    username = res.user.username;
  }

  Future<void> login(String name, String password) async {
    final SyncAuthResult res = await api.login(serverUrl, name, password);
    token = res.token;
    username = res.user.username;
  }

  Future<SyncSummary> sync() =>
      service.syncNow(serverUrl: serverUrl, token: token);

  Future<void> insert(String sql, [List<Object?> args = const <Object?>[]]) =>
      db.customStatement(sql, args);

  Future<List<Map<String, dynamic>>> rows(String table, {String? orderBy}) async {
    final List<QueryRow> r = await db
        .customSelect('SELECT * FROM "$table"${orderBy == null ? '' : ' ORDER BY $orderBy'}')
        .get();
    return r.map((QueryRow row) => Map<String, dynamic>.from(row.data)).toList();
  }
}

Future<Device> newDevice(FakeSyncApi api) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  return Device(api, db, prefs);
}

Future<void> insertWordbook(
  Device d, {
  required String lemma,
  String meaning = '释义',
  int addedAt = 1700000000,
}) => d.insert(
  'INSERT INTO wordbook (lemma, display, meaning_cn, added_at) VALUES (?, ?, ?, ?)',
  <Object?>[lemma, lemma, meaning, addedAt],
);

Future<void> insertProgress(
  Device d, {
  int bookId = 1,
  int lessonId = 1,
  int seq = 1,
}) => d.insert(
  'INSERT INTO study_progress (book_id, lesson_id, last_sentence_seq, last_position_ms, completed) VALUES (?, ?, ?, 0, 0)',
  <Object?>[bookId, lessonId, seq],
);

Future<void> insertAttempt(
  Device d, {
  required String refKey,
  required int createdAt,
  String kind = 'spelling',
  String refType = 'word',
  int? isCorrect = 1,
  double? score = 0.8,
}) => d.insert(
  'INSERT INTO practice_attempts (kind, ref_type, ref_key, is_correct, score, created_at) VALUES (?, ?, ?, ?, ?, ?)',
  <Object?>[kind, refType, refKey, isCorrect, score, createdAt],
);

Future<void> insertPracticeSession(
  Device d, {
  required int startedAt,
  String type = 'quiz',
  int? total = 10,
  double? score,
}) => d.insert(
  'INSERT INTO practice_sessions (type, started_at, total, correct, score) VALUES (?, ?, ?, 0, ?)',
  <Object?>[type, startedAt, total, score],
);

void main() {
  group('SyncService 基础流程', () {
    test('首次同步推送本机 8 张学习表数据，二次同步无变更不重复推送', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      addTearDown(a.db.close);
      await a.register('alice', 'pass1234');

      await insertWordbook(a, lemma: 'excuse', meaning: '原谅');
      await insertProgress(a, bookId: 1, lessonId: 1, seq: 3);
      await insertAttempt(a, refKey: 'word:1', createdAt: 1700000100);
      await insertPracticeSession(a, startedAt: 1700000200);
      await a.insert(
        'INSERT INTO study_sessions (book_id, lesson_id, started_at, mode, sentences_played) VALUES (1, 1, 1700000300, ?, 5)',
        <Object?>['listen'],
      );
      await a.insert(
        'INSERT INTO word_review (word_id, ease, interval_days, reps, lapses) VALUES (101, 2.5, 1.0, 2, 0)',
      );
      await a.insert(
        "INSERT INTO wrong_questions (kind, ref_type, ref_key, payload_json, wrong_count, last_wrong_at) VALUES ('spelling', 'word', 'word:101', '{}', 1, 1700000400)",
      );
      await a.insert(
        'INSERT INTO shadowing_records (book_id, lesson_id, sentence_seq, score, detail_json, created_at) VALUES (1, 1, 2, 88.5, ?, 1700000500)',
        <Object?>['{}'],
      );
      // 非同步表：不应上传
      await a.insert(
        "INSERT INTO app_settings (key, value) VALUES ('appearance.themeStyle', 'mint')",
      );

      final SyncSummary first = await a.sync();
      expect(first.pushed, 8);
      expect(first.pulled, 8); // 自己推的变更也会在增量拉取中回放（幂等）
      expect(first.rev, 8);
      expect(api.stateOf('alice').length, 8);
      expect(
        api.stateOf('alice').keys.any((String k) => k.startsWith('app_settings')),
        isFalse,
      );
      // 影子表记录 8 条
      expect((await a.rows('sync_shadow')).length, 8);
      // 偏好未被同步
      expect(api.stateOf('alice').values.any((SyncChange c) => c.table == 'app_settings'), isFalse);

      // 二次同步：没有任何变更，不推送、不拉取
      final int pushBefore = api.pushCalls;
      final SyncSummary second = await a.sync();
      expect(second.pushed, 0);
      expect(second.pulled, 0);
      expect(api.pushCalls, pushBefore);
      expect(second.rev, first.rev);

      // 关键：行数没有因为回放重复增长；自增 id 与字段正确
      expect((await a.rows('practice_attempts')).length, 1);
      expect((await a.rows('study_sessions')).length, 1);
      expect((await a.rows('wordbook')).single['meaning_cn'], '原谅');
      expect((await a.rows('shadowing_records')).single['score'], 88.5);
      expect(a.prefs.getInt(kPrefSyncLastRev), first.rev);
      expect(a.prefs.getInt(kPrefSyncLastSyncAtMs), second.syncedAtMs);
    });

    test('本地修改推送更新、本地删除推送墓碑', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      addTearDown(a.db.close);
      await a.register('bob1', 'pass1234');

      await insertWordbook(a, lemma: 'excuse', meaning: '原谅');
      await insertProgress(a, seq: 1);
      await a.sync();
      api.pushCalls = 0;

      // 修改进度
      await a.insert(
        'UPDATE study_progress SET last_sentence_seq = 9 WHERE book_id = 1 AND lesson_id = 1',
      );
      // 删除单词本
      await a.insert("DELETE FROM wordbook WHERE lemma = 'excuse'");
      final SyncSummary s = await a.sync();
      expect(s.pushed, 2);

      final Map<String, SyncChange> state = api.stateOf('bob1');
      final SyncChange progress = state.values.firstWhere(
        (SyncChange c) => c.table == 'study_progress',
      );
      expect(progress.data!['last_sentence_seq'], 9);
      final SyncChange tomb = state.values.firstWhere(
        (SyncChange c) => c.table == 'wordbook',
      );
      expect(tomb.deleted, isTrue);
      expect(tomb.data, isNull);
      // 影子已删除对应行
      final List<Map<String, dynamic>> shadow = await a.rows('sync_shadow');
      expect(shadow.any((Map<String, dynamic> r) => r['table_name'] == 'wordbook'), isFalse);
      expect(shadow.length, 1);
    });

    test('两台设备同步：自增 id 不冲突、按自然键合并、删除互通', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      final Device b = await newDevice(api);
      addTearDown(a.db.close);
      addTearDown(b.db.close);
      await a.register('carol', 'pass1234');
      await b.login('carol', 'pass1234');

      // A：学习进度 + 单词本 + 练习会话（本机 id=1）
      await insertProgress(a, seq: 5);
      await insertWordbook(a, lemma: 'excuse', meaning: '原谅');
      await insertPracticeSession(a, startedAt: 1700001000, total: 12, score: 90);
      await a.sync();

      // B：本机已有自己的一条练习会话（同样是 id=1，但 started_at 不同）
      await insertPracticeSession(b, startedAt: 1700002000, total: 8, score: 70.5);
      final SyncSummary bs = await b.sync();
      expect(bs.pushed, 1);
      expect(bs.pulled, 4); // A 的 3 条 + 自己刚推的 1 条回放

      final List<Map<String, dynamic>> bSessions = await b.rows(
        'practice_sessions',
        orderBy: 'started_at',
      );
      expect(bSessions.length, 2);
      expect(bSessions[0]['started_at'], 1700001000);
      expect(bSessions[0]['total'], 12);
      expect(bSessions[0]['score'], 90.0);
      expect(bSessions[1]['started_at'], 1700002000);
      expect(bSessions[1]['total'], 8);
      // B 拿到 A 的单词本与进度
      expect((await b.rows('wordbook')).single['meaning_cn'], '原谅');
      expect((await b.rows('study_progress')).single['last_sentence_seq'], 5);

      // A 再同步拿到 B 的会话；两边会话总数为 2 且各 id 唯一
      await a.sync();
      final List<Map<String, dynamic>> aSessions = await a.rows(
        'practice_sessions',
        orderBy: 'started_at',
      );
      expect(aSessions.length, 2);
      final Set<dynamic> ids = aSessions.map((Map<String, dynamic> r) => r['id']).toSet();
      expect(ids.length, 2);

      // A 删除单词本，B 同步后本地单词本被删除
      await a.insert("DELETE FROM wordbook WHERE lemma = 'excuse'");
      await a.sync();
      await b.sync();
      expect((await b.rows('wordbook')), isEmpty);
    });

    test('冲突：推送时间戳较旧被服务端拒绝时，用服务端版本覆盖本地（含删除墓碑）', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      final Device b = await newDevice(api);
      addTearDown(a.db.close);
      addTearDown(b.db.close);
      await a.register('dave', 'pass1234');
      await b.login('dave', 'pass1234');

      await insertWordbook(a, lemma: 'excuse', meaning: '原始释义');
      await a.sync();
      await b.sync();

      // B 通过 API 直接制造一个「未来时间戳」的新版本（模拟对端时钟/更晚修改）
      final int future = DateTime.now().millisecondsSinceEpoch + 60000;
      await api.push(b.serverUrl, b.token, <SyncChange>[
        SyncChange.fromJson(<String, dynamic>{
          'table': 'wordbook',
          'key': '[${'"excuse"'}]',
          'data': <String, dynamic>{
            'lemma': 'excuse',
            'display': 'excuse',
            'meaning_cn': 'B 远端最新释义',
            'added_at': 1700000000,
          },
          'updatedAtMs': future,
        }),
      ]);

      // A 本地改成旧时间戳版本再去推 → 被拒绝
      await a.insert(
        "UPDATE wordbook SET meaning_cn = 'A 本地修改' WHERE lemma = 'excuse'",
      );
      final SyncSummary s = await a.sync();
      expect(s.pushed, 0);
      final List<Map<String, dynamic>> rows = await a.rows('wordbook');
      expect(rows.single['meaning_cn'], 'B 远端最新释义');
      // 影子已同步到服务端版本 → 再次同步不会把旧修改重新推上去
      final SyncSummary again = await a.sync();
      expect(again.pushed, 0);

      // 服务端墓碑（未来时间戳）覆盖本地未修改的行
      await api.push(b.serverUrl, b.token, <SyncChange>[
        SyncChange.fromJson(<String, dynamic>{
          'table': 'wordbook',
          'key': '[${'"excuse"'}]',
          'deleted': true,
          'updatedAtMs': future + 1000,
        }),
      ]);
      await a.sync();
      expect(await a.rows('wordbook'), isEmpty);
    });

    test('增量拉取分页（hasMore）与服务端修订号重置后自动归零对齐', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      final Device b = await newDevice(api);
      addTearDown(a.db.close);
      addTearDown(b.db.close);
      await a.register('erin1', 'pass1234');
      await b.login('erin1', 'pass1234');

      // B 推 450 条（每批 200 条，服务端独立校验限制不在 fake 内）
      for (int i = 0; i < 450; i++) {
        await insertWordbook(b, lemma: 'w$i', meaning: '释义$i', addedAt: 1700000000 + i);
      }
      final SyncSummary bs = await b.sync();
      expect(bs.pushed, 450);

      // A 首次拉取应自动翻页（每页 200），全部 450 条落地
      final SyncSummary as = await a.sync();
      expect(as.pushed, 0);
      expect(as.pulled, 450);
      expect((await a.rows('wordbook')).length, 450);
      expect(api.lastPullLimit, 200);

      // 服务端被重置（rev 归零）但本地 lastRev 还很大 → 自动从 0 重新对齐
      final FakeSyncApi fresh = FakeSyncApi();
      final Device c = await newDevice(fresh);
      addTearDown(c.db.close);
      await c.register('frank', 'pass1234');
      await insertWordbook(c, lemma: 'reset_me', meaning: '重置后的数据');
      await c.sync();
      // C 本地游标是 1；把游标改大模拟「旧服务器上的更大修订号」
      await c.prefs.setInt(kPrefSyncLastRev, 999);
      final SyncSummary cs = await c.sync();
      expect(cs.rev, 1);
      expect((await c.rows('wordbook')).single['meaning_cn'], '重置后的数据');
    });

    test('未知表与远端多余列被安全忽略；缺失列使用默认值；清空本地同步态后重新推送', () async {
      final FakeSyncApi api = FakeSyncApi();
      final Device a = await newDevice(api);
      addTearDown(a.db.close);
      await a.register('grace', 'pass1234');

      // 服务端存在未知表的记录（模拟未来版本新增表）→ 拉取时忽略不报错
      final int future = DateTime.now().millisecondsSinceEpoch + 1000;
      await api.push(a.serverUrl, a.token, <SyncChange>[
        SyncChange.fromJson(<String, dynamic>{
          'table': 'future_table',
          'key': '"x"',
          'data': <String, dynamic>{'foo': 1},
          'updatedAtMs': future,
        }),
      ]);

      // 远端 study_progress 带多余列、缺少部分列
      await api.push(a.serverUrl, a.token, <SyncChange>[
        SyncChange.fromJson(<String, dynamic>{
          'table': 'study_progress',
          'key': '[1,2]',
          'data': <String, dynamic>{
            'book_id': 1,
            'lesson_id': 2,
            'last_sentence_seq': 7,
            'unknown_column': 'ignored',
          },
          'updatedAtMs': 1,
        }),
      ]);

      final SyncSummary s = await a.sync();
      expect(s.pushed, 0);
      expect((await a.rows('wordbook')), isEmpty);
      final Map<String, dynamic> progress = (await a.rows('study_progress')).single;
      expect(progress['last_sentence_seq'], 7);
      expect(progress['completed'], 0); // 缺失列使用默认值

      // 清空本地同步态（退出登录/换账号）：影子与游标清空，下次同步重新上传本地全部行
      await insertWordbook(a, lemma: 'keep', meaning: '保留');
      await a.sync();
      final int before = api.stateOf('grace').length;
      await a.service.clearLocalSyncState();
      expect(await a.rows('sync_shadow'), isEmpty);
      expect(a.prefs.getInt(kPrefSyncLastRev), isNull);
      final SyncSummary after = await a.sync();
      expect(after.pushed, 2); // study_progress + wordbook 重新推送（LWW 幂等）
      expect(api.stateOf('grace').length, before);
      // 本地未丢数据
      expect((await a.rows('wordbook')).single['meaning_cn'], '保留');
    });
  });
}
