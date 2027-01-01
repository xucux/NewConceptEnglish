import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';

/// 头像选择/压缩异常（message 可直接展示给用户）。
class AvatarException implements Exception {
  const AvatarException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 选取本地图片 → 居中裁成正方形 → 缩放为 192×192 PNG data URL。
/// 客户端先压缩再上传，避免大图超出服务端 512KB 限制；无需新增图片处理依赖。
Future<String?> pickAvatarDataUrl() async {
  final PlatformFile? picked = await FilePicker.pickFile(
    dialogTitle: '选择头像图片',
    type: FileType.image,
  );
  if (picked == null) return null;

  final Uint8List bytes;
  try {
    bytes = await picked.readAsBytes();
  } catch (_) {
    throw const AvatarException('读取图片失败，请重新选择');
  }
  if (bytes.isEmpty) {
    throw const AvatarException('图片内容为空，请重新选择');
  }

  ui.Image? source;
  try {
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    source = frame.image;
    if (source.width <= 0 || source.height <= 0) {
      throw const AvatarException('无法解析图片，请换一张试试');
    }
    final String dataUrl = await _encodeSquarePng(source, 192);
    // 极端高噪图片即使缩到 192 仍可能偏大，再降一档保证 < 512KB
    if (dataUrl.length > 480 * 1024) {
      return _encodeSquarePng(source, 128);
    }
    return dataUrl;
  } on AvatarException {
    rethrow;
  } catch (_) {
    throw const AvatarException('图片解码失败，请选择 JPEG/PNG/WebP 图片');
  } finally {
    source?.dispose();
  }
}

Future<String> _encodeSquarePng(ui.Image source, int target) async {
  final int side = source.width < source.height ? source.width : source.height;
  final double dx = (source.width - side) / 2;
  final double dy = (source.height - side) / 2;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final ui.Canvas canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    source,
    ui.Rect.fromLTWH(dx, dy, side.toDouble(), side.toDouble()),
    ui.Rect.fromLTWH(0, 0, target.toDouble(), target.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final ui.Image cropped = await recorder.endRecording().toImage(target, target);
  try {
    final ByteData? encoded = await cropped.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (encoded == null) {
      throw const AvatarException('图片压缩失败，请换一张试试');
    }
    return 'data:image/png;base64,${base64Encode(encoded.buffer.asUint8List())}';
  } finally {
    cropped.dispose();
  }
}
