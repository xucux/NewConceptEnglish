import 'package:english_learn/core/storage/zip_safety.dart';
import 'package:flutter_test/flutter_test.dart';

ZipEntryMeta _f(String name, [int size = 100]) =>
    ZipEntryMeta(name: name, size: size);

void main() {
  const ZipValidator validator = ZipValidator();

  test('合法资源包条目通过校验', () {
    final List<String> errors = validator.validate(<ZipEntryMeta>[
      _f('NCE1/pack.json', 1024),
      _f('NCE1/audio/us/l001.mp3', 800000),
      _f('NCE1/audio/uk/l001.mp3', 700000),
    ]);
    expect(errors, isEmpty);
    expect(
      validator.rootKeyOf(<ZipEntryMeta>[
        ZipEntryMeta(name: 'NCE1/', size: 0, isDirectory: true),
        _f('NCE1/pack.json'),
      ]),
      'NCE1',
    );
  });

  test('拒绝 zip-slip 路径穿越与绝对路径', () {
    for (final String bad in <String>[
      '../evil.txt',
      'NCE1/../../evil.txt',
      '/etc/passwd',
      'NCE1\\..\\evil.txt',
      'C:/windows/evil.txt',
    ]) {
      expect(ZipValidator.checkEntryName(bad), isNotNull, reason: bad);
    }
    final List<String> errors = validator.validate(<ZipEntryMeta>[
      _f('NCE1/pack.json'),
      _f('NCE1/../../evil.txt'),
    ]);
    expect(errors.any((String e) => e.contains('路径穿越')), isTrue);
  });

  test('拒绝不支持的扩展名与根目录文件', () {
    final List<String> errors = validator.validate(<ZipEntryMeta>[
      _f('NCE1/pack.json'),
      _f('NCE1/audio/us/l001.mp3'),
      _f('NCE1/run.sh'),
      _f('loose.txt'),
    ]);
    expect(errors.any((String e) => e.contains('不支持的文件类型')), isTrue);
    expect(errors.any((String e) => e.contains('根目录文件')), isTrue);
  });

  test('拒绝缺少或重复的 pack.json', () {
    final List<String> noPack = validator.validate(<ZipEntryMeta>[
      _f('NCE1/audio/us/l001.mp3'),
    ]);
    expect(noPack.any((String e) => e.contains('pack.json')), isTrue);

    final List<String> twoPack = validator.validate(<ZipEntryMeta>[
      _f('NCE1/pack.json'),
      _f('NCE2/pack.json'),
    ]);
    expect(twoPack, isNotEmpty);
  });

  test('拒绝超限的条目数 / 单条大小 / 总大小', () {
    const ZipValidator small = ZipValidator(
      limits: ZipLimits(
        maxEntries: 4,
        maxEntryBytes: 1000,
        maxTotalBytes: 1500,
      ),
    );
    final List<String> errors = small.validate(<ZipEntryMeta>[
      _f('NCE1/pack.json', 200),
      _f('NCE1/audio/us/l001.mp3', 2000),
      _f('NCE1/audio/us/l002.mp3', 900),
      _f('NCE1/audio/uk/l001.mp3', 900),
      _f('NCE1/audio/uk/l002.mp3', 900),
    ]);
    expect(errors.any((String e) => e.contains('条目数')), isTrue);
    expect(errors.any((String e) => e.contains('条目过大')), isTrue);
    expect(errors.any((String e) => e.contains('解压后总大小')), isTrue);
  });
}
