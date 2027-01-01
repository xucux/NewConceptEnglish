import 'dart:math' as math;
import 'dart:typed_data';

import 'shadowing_scorer.dart';

/// 将 16k 单声道 16-bit PCM 原始字节封装为标准 WAV（44 字节 RIFF 头）。
///
/// 流式录音（`record` 的 PCM 流）只产出裸 PCM，需要转成 WAV 后
/// 才能交给 `sherpa_onnx` 离线识别与 [analyzePcm16Wav]。
Uint8List encodePcm16Wav(Uint8List pcm, {int sampleRate = 16000}) {
  final int dataLen = pcm.length;
  final ByteData header = ByteData(44);
  void ascii(int off, String s) {
    for (int i = 0; i < s.length; i++) {
      header.setUint8(off + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + dataLen, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little); // byte rate
  header.setUint16(32, 2, Endian.little); // block align
  header.setUint16(34, 16, Endian.little); // bits per sample
  ascii(36, 'data');
  header.setUint32(40, dataLen, Endian.little);

  final Uint8List out = Uint8List(44 + dataLen);
  out.setRange(0, 44, header.buffer.asUint8List());
  out.setRange(44, 44 + dataLen, pcm);
  return out;
}

/// 由 16k 单声道 16-bit PCM wav 字节计算录音统计（静音占比 / 停顿次数 / 电平）。
///
/// 算法：20ms 帧 RMS → 底噪取 10 分位 → 能量阈值 = max(底噪×2.5, 峰值×0.08, 0.006)；
/// 高于阈值为发声帧；统计发声帧累计时长、句内 ≥250ms 的静音段数（前后各裁掉 150ms 容忍）
/// 以及全程 RMS。
AudioStats analyzePcm16Wav(
  Uint8List bytes, {
  int sampleRate = 16000,
  int frameMs = 20,
}) {
  if (bytes.length <= 44) {
    return const AudioStats(durationMs: 0, activeMs: 0, pauseCount: 0, rms: 0);
  }
  // 读取 data chunk（跳过 RIFF 头：通常是 44 字节，但兼容额外块）
  int offset = 12;
  int dataStart = 44;
  int dataLen = bytes.length - 44;
  while (offset + 8 <= bytes.length) {
    final String id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final int size =
        bytes[offset + 4] |
        (bytes[offset + 5] << 8) |
        (bytes[offset + 6] << 16) |
        (bytes[offset + 7] << 24);
    if (id == 'data') {
      dataStart = offset + 8;
      dataLen = math.min(size, bytes.length - dataStart);
      break;
    }
    offset += 8 + size + (size.isOdd ? 1 : 0);
  }
  if (dataLen <= 1) {
    return const AudioStats(durationMs: 0, activeMs: 0, pauseCount: 0, rms: 0);
  }
  final ByteData bd = ByteData.sublistView(
    bytes,
    dataStart,
    dataStart + dataLen,
  );
  final int sampleCount = dataLen ~/ 2;
  final int frameSamples = sampleRate * frameMs ~/ 1000;
  final int frameCount = sampleCount ~/ frameSamples;
  if (frameCount == 0) {
    return const AudioStats(durationMs: 0, activeMs: 0, pauseCount: 0, rms: 0);
  }
  final List<double> rmsList = List<double>.filled(frameCount, 0);
  double sumSq = 0;
  for (int f = 0; f < frameCount; f++) {
    double acc = 0;
    final int base = f * frameSamples * 2;
    for (int i = 0; i < frameSamples; i++) {
      final int s = bd.getInt16(base + i * 2, Endian.little);
      final double v = s / 32768.0;
      acc += v * v;
    }
    sumSq += acc;
    rmsList[f] = math.sqrt(acc / frameSamples);
  }
  final double overallRms = math.sqrt(sumSq / (frameSamples * frameCount));

  final List<double> sorted = List<double>.from(rmsList)..sort();
  final double noise =
      sorted[(sorted.length * 0.10).floor().clamp(0, sorted.length - 1)];
  final double peak = sorted.last;
  final double thresh = math.max(math.max(noise * 2.5, peak * 0.08), 0.006);
  final List<bool> active = rmsList.map((double r) => r >= thresh).toList();

  final int totalMs = frameCount * frameMs;
  int activeFrames = 0;
  for (final bool a in active) {
    if (a) activeFrames++;
  }
  // 停顿：首末发声帧之间的静音段，时长 ≥ 250ms
  int first = active.indexOf(true);
  int last = active.lastIndexOf(true);
  int pauses = 0;
  if (first >= 0 && last > first) {
    int gap = 0;
    for (int i = first; i <= last; i++) {
      if (!active[i]) {
        gap++;
      } else {
        if (gap * frameMs >= 250) pauses++;
        gap = 0;
      }
    }
  }
  return AudioStats(
    durationMs: totalMs,
    activeMs: activeFrames * frameMs,
    pauseCount: pauses,
    rms: double.parse(overallRms.toStringAsFixed(4)),
  );
}
