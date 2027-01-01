import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:english_learn/core/db/database.dart';
import 'package:english_learn/features/sync/data/sync_api.dart';
import 'package:english_learn/features/sync/data/sync_service.dart';
import 'package:english_learn/features/sync/domain/sync_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 真实 Go 后端端到端烟测（默认跳过）：
/// 1. 启动 server_go：`go run ./cmd/nce-server -addr 127.0.0.1:18080 -dist ../tools/dist`
/// 2. 运行：`NCE_E2E_URL=http://127.0.0.1:18080 flutter test test/sync_e2e_manual_test.dart`
void main() {
  final String? baseUrl = Platform.environment['NCE_E2E_URL'];

  test(
    'HttpSyncApi + SyncService 与真实 Go 服务端：注册→推送→第二设备登录拉取→注销',
    () async {
      final HttpSyncApi api = HttpSyncApi();
      final SyncServerInfo health = await api.health(baseUrl!);
      expect(health.service, 'nce-server');
      expect(health.version, isNotEmpty);

      final String username =
          'e2e_${DateTime.now().millisecondsSinceEpoch % 100000000}';
      final SyncAuthResult reg = await api.register(
        baseUrl,
        username,
        'pass1234',
        nickname: '端到端测试用户',
      );
      expect(reg.token, isNotEmpty);
      expect(reg.user.username, username);
      expect(reg.user.nickname, '端到端测试用户');
      expect(reg.user.hasAvatar, isFalse);

      // 账号资料：改昵称 + 上传 PNG 头像 + 读回头像
      const String pngDataUrl =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
      final SyncUser updated = await api.updateProfile(
        baseUrl,
        reg.token,
        nickname: '云端小明',
        avatarDataUrl: pngDataUrl,
      );
      expect(updated.nickname, '云端小明');
      expect(updated.avatarVersion, greaterThan(0));
      expect(updated.avatarUrl(baseUrl), isNotNull);
      final SyncUser fresh = await api.me(baseUrl, reg.token);
      expect(fresh.nickname, '云端小明');
      expect(fresh.avatarVersion, updated.avatarVersion);
      final SyncAuthResult relogin = await api.login(baseUrl, username, 'pass1234');
      expect(relogin.user.nickname, '云端小明');
      expect(relogin.user.avatarVersion, updated.avatarVersion);
      // 实际拉取头像二进制（带 Bearer 令牌）
      final HttpClientRequest req = await HttpClient().getUrl(
        Uri.parse(updated.avatarUrl(baseUrl)!),
      );
      req.headers.set('Authorization', 'Bearer ${reg.token}');
      final HttpClientResponse imgResp = await req.close();
      final Uint8List imgBytes = await imgResp.fold<Uint8List>(
        Uint8List(0),
        (Uint8List acc, List<int> chunk) =>
            Uint8List.fromList(<int>[...acc, ...chunk]),
      );
      expect(imgResp.statusCode, 200);
      expect(imgResp.headers.value('content-type'), 'image/png');
      expect(
        imgBytes,
        base64Decode(pngDataUrl.substring(pngDataUrl.indexOf(',') + 1)),
      );

      // 设备 A：本机写入一条单词本 + 一条学习进度，推送
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefsA = await SharedPreferences.getInstance();
      final AppDatabase dbA = AppDatabase(NativeDatabase.memory());
      addTearDown(dbA.close);
      await dbA.customStatement(
        "INSERT INTO wordbook (lemma, display, meaning_cn, added_at) VALUES ('excuse', 'excuse', '原谅', 1700000000)",
      );
      await dbA.customStatement(
        'INSERT INTO study_progress (book_id, lesson_id, last_sentence_seq, last_position_ms, completed) VALUES (1, 1, 6, 0, 0)',
      );
      final SyncService svcA = SyncService(db: dbA, prefs: prefsA, api: api);
      final SyncSummary sumA = await svcA.syncNow(
        serverUrl: baseUrl,
        token: reg.token,
      );
      expect(sumA.pushed, 2);
      expect(sumA.pulled, 2);
      expect(sumA.rev, greaterThan(0));

      // 设备 B：独立偏好存储（重置 mock 单例，模拟另一台设备），登录同一账号拉取 A 的数据
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefsB = await SharedPreferences.getInstance();
      final AppDatabase dbB = AppDatabase(NativeDatabase.memory());
      addTearDown(dbB.close);
      final SyncAuthResult login = await api.login(baseUrl, username, 'pass1234');
      final SyncService svcB = SyncService(db: dbB, prefs: prefsB, api: api);
      final SyncSummary sumB = await svcB.syncNow(
        serverUrl: baseUrl,
        token: login.token,
      );
      expect(sumB.pushed, 0);
      expect(sumB.pulled, 2);
      final List<dynamic> words = await dbB
          .customSelect('SELECT * FROM wordbook')
          .get();
      expect(words.length, 1);
      expect((words.single as dynamic).data['meaning_cn'], '原谅');
      final List<dynamic> progress = await dbB
          .customSelect('SELECT * FROM study_progress')
          .get();
      expect((progress.single as dynamic).data['last_sentence_seq'], 6);

      // 注销账号后令牌失效
      await api.deleteAccount(baseUrl, login.token, 'pass1234');
      await expectLater(
        api.pull(baseUrl, login.token, since: 0),
        throwsA(
          isA<SyncException>().having((SyncException e) => e.statusCode, 'status', 401),
        ),
      );
    },
    skip: baseUrl == null ? '未设置 NCE_E2E_URL，跳过真实服务端端到端测试' : false,
  );
}
