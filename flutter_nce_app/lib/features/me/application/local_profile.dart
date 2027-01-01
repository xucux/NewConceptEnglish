import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/storage/storage_providers.dart';

/// 本地账户资料（无云端账号，仅保存昵称在本机）。
@immutable
class LocalProfile {
  const LocalProfile({this.nickname = kDefaultNickname});

  final String nickname;
}

final localProfileProvider =
    NotifierProvider<LocalProfileController, LocalProfile>(
      LocalProfileController.new,
    );

class LocalProfileController extends Notifier<LocalProfile> {
  SharedPreferences? _prefs;

  @override
  LocalProfile build() {
    try {
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      final String? saved = prefs.getString(kPrefNickname)?.trim();
      return LocalProfile(
        nickname: (saved == null || saved.isEmpty) ? kDefaultNickname : saved,
      );
    } catch (_) {
      _prefs = null;
      return const LocalProfile();
    }
  }

  Future<void> setNickname(String raw) async {
    final String name = raw.trim();
    final String normalized = name.isEmpty ? kDefaultNickname : name;
    state = LocalProfile(nickname: normalized);
    try {
      final SharedPreferences prefs =
          _prefs ?? ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      await prefs.setString(kPrefNickname, normalized);
    } catch (_) {
      // 测试/未初始化偏好存储时仅保留内存状态
    }
  }
}
