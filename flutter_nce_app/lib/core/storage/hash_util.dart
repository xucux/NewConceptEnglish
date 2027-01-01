import 'dart:io';

import 'package:crypto/crypto.dart';

/// 流式计算文件 sha256（不把整包读进内存）。
Future<String> sha256File(File file) async {
  final Digest digest = await sha256.bind(file.openRead()).first;
  return digest.toString();
}
