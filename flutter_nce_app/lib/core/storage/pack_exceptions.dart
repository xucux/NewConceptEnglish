/// 资源包/网络相关错误。
class PackException implements Exception {
  const PackException(this.code, this.message);

  /// 见 [PackErrorCode]。
  final String code;

  /// 面向用户的中文说明。
  final String message;

  @override
  String toString() => message;
}

abstract final class PackErrorCode {
  static const String zipUnsafe = 'zip_unsafe';
  static const String zipCorrupt = 'zip_corrupt';
  static const String invalidPack = 'invalid_pack';
  static const String shaMismatch = 'sha_mismatch';
  static const String downloadFailed = 'download_failed';
  static const String io = 'io';
}
