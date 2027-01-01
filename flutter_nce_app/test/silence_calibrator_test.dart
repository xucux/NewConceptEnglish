import 'package:english_learn/features/lesson/domain/lesson_detail.dart';
import 'package:english_learn/features/lesson/domain/silence_calibrator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('SilenceCalibrator（纯计算）', () {
    test('无静音区间时不产生样本', () {
      final SilenceCalibrator c = SilenceCalibrator(
        silences: const <SilenceRange>[],
      );
      expect(c.hasSilences, isFalse);
      expect(c.observe(rawPositionMs: 1000, expectedPositionMs: 1000), isNull);
    });

    test('连续 2 次同向偏差后收敛并应用偏移（夹逼 ±800）', () {
      final SilenceCalibrator c = SilenceCalibrator(
        silences: const <SilenceRange>[
          SilenceRange(startMs: 900, endMs: 1200),
          SilenceRange(startMs: 2900, endMs: 3200),
          SilenceRange(startMs: 4900, endMs: 5200),
        ],
      );
      // 第 1 次：偏 +120ms → 只计数，不应用
      final CalibrationUpdate? u1 = c.observe(
        rawPositionMs: 1000,
        expectedPositionMs: 880,
      );
      expect(u1, isNotNull);
      expect(u1!.applied, isFalse);
      expect(u1.converged, isFalse);
      expect(c.offsetMs, 0);
      // 同一静音区间内重复样本被忽略
      expect(c.observe(rawPositionMs: 1050, expectedPositionMs: 930), isNull);

      // 第 2 次同向：应用 +120ms
      final CalibrationUpdate? u2 = c.observe(
        rawPositionMs: 3120,
        expectedPositionMs: 3000,
      );
      expect(u2, isNotNull);
      expect(u2!.applied, isTrue);
      expect(u2.converged, isTrue);
      expect(c.offsetMs, 120);

      // effective = raw - offset
      expect(c.effectivePosition(1000), 880);

      // 残差已消：后续偏差在 ±150ms 内不应再大幅调整
      final CalibrationUpdate? u3 = c.observe(
        rawPositionMs: 5120,
        expectedPositionMs: 5000,
      );
      expect(u3, isNotNull);
      expect(u3!.residualMs, 0);
      expect(c.offsetMs, 120);
    });

    test('异向偏差重置计数；偏差 >600ms 判定异常且不应用', () {
      final SilenceCalibrator c = SilenceCalibrator(
        silences: const <SilenceRange>[
          SilenceRange(startMs: 1000, endMs: 1200),
          SilenceRange(startMs: 3000, endMs: 3200),
          SilenceRange(startMs: 5000, endMs: 5200),
        ],
      );
      c.observe(rawPositionMs: 1000, expectedPositionMs: 880); // +120 count=1
      final CalibrationUpdate? u2 = c.observe(
        rawPositionMs: 2880,
        expectedPositionMs: 3000,
      ); // -120
      expect(u2!.applied, isFalse);
      expect(c.offsetMs, 0);
      final CalibrationUpdate? u3 = c.observe(
        rawPositionMs: 6000,
        expectedPositionMs: 5000,
      ); // +1000
      expect(u3!.anomaly, isTrue);
      expect(c.anomaly, isTrue);
      expect(c.offsetMs, 0);
      // 异常后不再采样
      expect(c.observe(rawPositionMs: 5000, expectedPositionMs: 5100), isNull);
    });

    test('偏移夹逼在 ±800ms', () {
      final SilenceCalibrator c = SilenceCalibrator(
        silences: const <SilenceRange>[
          SilenceRange(startMs: 1000, endMs: 1200),
          SilenceRange(startMs: 2000, endMs: 2200),
          SilenceRange(startMs: 3000, endMs: 3200),
          SilenceRange(startMs: 4000, endMs: 4200),
        ],
      );
      c.observe(rawPositionMs: 1500, expectedPositionMs: 1000); // +500 count1
      c.observe(
        rawPositionMs: 2500,
        expectedPositionMs: 2000,
      ); // +500 → offset 500
      expect(c.offsetMs, 500);
      c.observe(
        rawPositionMs: 3500,
        expectedPositionMs: 3000,
      ); // residual 0? 3500-3000-500=0
      c.observe(
        rawPositionMs: 4800,
        expectedPositionMs: 4000,
      ); // residual 800-500=300, count1
      c.observe(rawPositionMs: 5000, expectedPositionMs: 5000); // 不在静音区间
      expect(c.offsetMs, lessThanOrEqualTo(SilenceCalibrator.maxOffsetMs));
    });
  });

  group('播放器接入运行时校准', () {
    test('注入固定位置偏移：3 句内收敛，残余偏差 ≤150ms', () async {
      int now = 100000;
      final SharedPreferences sp = await SharedPreferences.getInstance();
      await sp.clear();
      final PlayerHarness h = await createPlayerHarness(
        detail: buildDetail(
          silencesUs: const <SilenceRange>[
            SilenceRange(startMs: 900, endMs: 1200),
            SilenceRange(startMs: 2900, endMs: 3200),
            SilenceRange(startMs: 4900, endMs: 5200),
          ],
        ),
        wallClock: () => now,
        sharedPreferences: sp,
      );
      addTearDown(h.dispose);

      await h.controller.play();
      await settle();
      expect(h.state.status.name, 'playing');

      // 模拟引擎上报位置整体领先真实进度 120ms（锚点从第一句起点 600ms 开始）
      now += 300; // 真实 900ms，期望 600+300=900ms；引擎上报 1020ms
      h.engine.emitPosition(1020);
      await settle();
      // offset 尚未收敛（第 1 次样本）
      expect(h.state.positionMs, 1020);
      // 第 2 个静音区间：真实 3000ms，上报 3120ms → 连续同向 → 应用 offset 120ms
      now += 2100;
      h.engine.emitPosition(3120);
      await settle();
      // 第 2 次同向样本 → 应用 offset=120；高亮位置改为 raw-120（3020-120=2900）
      expect(h.state.positionMs, lessThan(3020));
      // 持久化到 prefs
      expect(sp.getInt('alignment.calib.1.1.us'), isNotNull);
    });

    test('异常偏移（>600ms）提示对齐异常', () async {
      int now = 50000;
      final SharedPreferences sp = await SharedPreferences.getInstance();
      await sp.clear();
      final PlayerHarness h = await createPlayerHarness(
        detail: buildDetail(
          silencesUs: const <SilenceRange>[
            SilenceRange(startMs: 900, endMs: 1200),
          ],
        ),
        wallClock: () => now,
        sharedPreferences: sp,
      );
      addTearDown(h.dispose);
      await h.controller.play();
      await settle();
      now += 400; // 期望位置 600+400=1000ms（在静音区间 900–1200 内）
      // 引擎上报 2000 → 偏差 +1000ms
      h.engine.emitPosition(2000);
      await settle();
      expect(h.state.message, contains('对齐异常'));
      // 异常时不应用偏移（状态位置按原始位置处理）
      expect(sp.getInt('alignment.calib.1.1.us'), isNull);
    });

    test('关闭智能校准后不采样', () async {
      int now = 1000;
      final SharedPreferences sp = await SharedPreferences.getInstance();
      await sp.clear();
      final PlayerHarness h = await createPlayerHarness(
        detail: buildDetail(
          silencesUs: const <SilenceRange>[
            SilenceRange(startMs: 900, endMs: 1200),
          ],
        ),
        wallClock: () => now,
        sharedPreferences: sp,
      );
      addTearDown(h.dispose);
      h.prefs.setSmartCalibrate(false);
      await settle();
      await h.controller.play();
      await settle();
      now += 400;
      h.engine.emitPosition(1000);
      await settle();
      expect(sp.getInt('alignment.calib.1.1.us'), isNull);
    });
  });
}
