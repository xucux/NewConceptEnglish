import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/storage/storage_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 播放偏好（发音/阅读模式/字号等）在首帧前同步可读，避免课文页初始化时二次切换。
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  _registerBundledFontLicenses();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const NceApp(),
    ),
  );
}

/// 随包分发的开源字体许可证 → 系统「开源许可」页。
///
/// - LXGW WenKai Lite、Noto Sans SC、Noto Serif SC、Smiley Sans：SIL OFL 1.1
/// - Alibaba PuHuiTi 3.0：阿里巴巴普惠体免费商用法律声明（未修改原字体文件）
const List<(String title, String asset)> _bundledFontLicenses =
    <(String, String)>[
      ('LXGW WenKai Lite', 'assets/fonts/licenses/OFL-LXGWWenKai.txt'),
      ('Alibaba PuHuiTi 3.0', 'assets/fonts/licenses/LICENSE-AlibabaPuHuiTi.txt'),
      ('Noto Sans SC', 'assets/fonts/licenses/OFL-NotoSansSC.txt'),
      ('Noto Serif SC', 'assets/fonts/licenses/OFL-NotoSerifSC.txt'),
      ('Smiley Sans', 'assets/fonts/licenses/OFL-SmileySans.txt'),
    ];

void _registerBundledFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (String title, String asset) in _bundledFontLicenses) {
      final String license = await rootBundle.loadString(asset);
      yield LicenseEntryWithLineBreaks(<String>[title], license);
    }
  });
}
