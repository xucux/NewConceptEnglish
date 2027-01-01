// zip 安全校验：防 zip-slip（路径穿越）、解压炸弹与非法文件类型。

class ZipEntryMeta {
  const ZipEntryMeta({
    required this.name,
    required this.size,
    this.isDirectory = false,
  });

  final String name;
  final int size;
  final bool isDirectory;
}

class ZipLimits {
  const ZipLimits({
    this.maxEntries = 4000,
    this.maxEntryBytes = 600 * 1024 * 1024,
    this.maxTotalBytes = 2600 * 1024 * 1024,
    this.allowedExtensions = const <String>{
      '.json',
      '.mp3',
      '.lrc',
      // 随包封面（dataVersion ≥ 6）
      '.jpg',
      '.jpeg',
      '.png',
      '.webp',
    },
  });

  final int maxEntries;
  final int maxEntryBytes;
  final int maxTotalBytes;
  final Set<String> allowedExtensions;
}

class ZipValidator {
  const ZipValidator({this.limits = const ZipLimits()});

  final ZipLimits limits;

  /// 单个条目名是否安全；返回 null 表示安全，否则返回原因。
  static String? checkEntryName(String name) {
    if (name.isEmpty) return '存在空文件名条目';
    if (name.contains('\u0000')) return '文件名含非法字符: $name';
    if (name.contains('\\')) return '文件名含反斜杠: $name';
    if (name.startsWith('/')) return '存在绝对路径条目: $name';
    if (RegExp(r'^[A-Za-z]:').hasMatch(name)) return '存在盘符路径条目: $name';
    for (final String seg in name.split('/')) {
      if (seg == '..' || seg == '.') return '存在路径穿越条目: $name';
    }
    return null;
  }

  static String _ext(String name) {
    final int slash = name.lastIndexOf('/');
    final String base = slash >= 0 ? name.substring(slash + 1) : name;
    final int dot = base.lastIndexOf('.');
    return dot <= 0 ? '' : base.substring(dot).toLowerCase();
  }

  /// 校验整个压缩包条目列表；返回错误列表（空表示通过）。
  String rootKeyOf(List<ZipEntryMeta> entries) {
    for (final ZipEntryMeta e in entries) {
      final int slash = e.name.indexOf('/');
      if (slash > 0) return e.name.substring(0, slash);
    }
    return '';
  }

  List<String> validate(List<ZipEntryMeta> entries) {
    final List<String> errors = <String>[];
    if (entries.isEmpty) return <String>['压缩包为空'];

    if (entries.length > limits.maxEntries) {
      errors.add('条目数 ${entries.length} 超过上限 ${limits.maxEntries}');
    }

    int totalBytes = 0;
    int packJsonCount = 0;
    String? rootKey;

    for (final ZipEntryMeta e in entries) {
      final String? nameError = checkEntryName(e.name);
      if (nameError != null) {
        errors.add(nameError);
        continue;
      }
      if (e.isDirectory) continue;

      final List<String> segs = e.name.split('/');
      if (segs.length < 2) {
        errors.add('存在根目录文件（应为 <册目录>/...）: ${e.name}');
        continue;
      }
      rootKey ??= segs[0];
      if (segs[0] != rootKey) {
        errors.add('压缩包内存在多个根目录: $rootKey / ${segs[0]}');
        break;
      }
      if (e.size < 0 || e.size > limits.maxEntryBytes) {
        errors.add('条目过大: ${e.name}（${e.size} 字节）');
      }
      totalBytes += e.size < 0 ? 0 : e.size;
      if (!limits.allowedExtensions.contains(_ext(e.name))) {
        errors.add('不支持的文件类型: ${e.name}');
      }
      if (segs.length == 2 && segs[1] == 'pack.json') {
        packJsonCount++;
      }
    }

    if (totalBytes > limits.maxTotalBytes) {
      errors.add(
        '解压后总大小 ${(totalBytes / 1048576).toStringAsFixed(0)}MB '
        '超过上限 ${limits.maxTotalBytes ~/ 1048576}MB',
      );
    }
    if (packJsonCount != 1) {
      errors.add('应且仅应包含一个 <册目录>/pack.json（实际 $packJsonCount 个）');
    }
    return errors;
  }
}
