import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/storage/storage_providers.dart';

/// 本地账户资料（未登录/未开启云端托管时使用；登录后以云端账号资料为准）。
@immutable
class LocalProfile {
  const LocalProfile({
    this.nickname = kDefaultNickname,
    this.avatarDataUrl,
  });

  final String nickname;
  final String? avatarDataUrl;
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
      final String? avatar = prefs.getString(kPrefAvatar);
      return LocalProfile(
        nickname: (saved == null || saved.isEmpty) ? kDefaultNickname : saved,
        avatarDataUrl: (avatar == null || !avatar.startsWith('data:image/'))
            ? null
            : avatar,
      );
    } catch (_) {
      _prefs = null;
      return const LocalProfile();
    }
  }

  Future<void> setNickname(String raw) async {
    final String name = raw.trim();
    final String normalized = name.isEmpty ? kDefaultNickname : name;
    state = LocalProfile(
      nickname: normalized,
      avatarDataUrl: state.avatarDataUrl,
    );
    await _write((SharedPreferences prefs) =>
        prefs.setString(kPrefNickname, normalized));
  }

  /// 设置或清除本地头像（data URL）；传 null 恢复内置 SVG 头像。
  Future<void> setAvatar(String? dataUrl) async {
    final String? normalized =
        (dataUrl == null || !dataUrl.startsWith('data:image/')) ? null : dataUrl;
    state = LocalProfile(nickname: state.nickname, avatarDataUrl: normalized);
    await _write((SharedPreferences prefs) async {
      if (normalized == null) {
        await prefs.remove(kPrefAvatar);
      } else {
        await prefs.setString(kPrefAvatar, normalized);
      }
    });
  }

  Future<void> _write(Future<dynamic> Function(SharedPreferences) write) async {
    try {
      final SharedPreferences prefs =
          _prefs ?? ref.read(sharedPreferencesProvider);
      _prefs = prefs;
      await write(prefs);
    } catch (_) {
      // 测试/未初始化偏好存储时仅保留内存状态
    }
  }
}
