import 'package:shared_preferences/shared_preferences.dart';

import '../domain/playback_options.dart';
import '../domain/playback_preferences.dart';

/// 播放偏好持久化接口。
abstract interface class PlaybackPrefsStore {
  PlaybackPreferences load();

  Future<void> save(PlaybackPreferences prefs);
}

/// SharedPreferences 实现（同步 load，App 启动时已预加载 SharedPreferences 实例）。
class SharedPrefsPlaybackStore implements PlaybackPrefsStore {
  SharedPrefsPlaybackStore(this._prefs);

  final SharedPreferences _prefs;

  static const String kPronunciation = 'playback.pronunciation';
  static const String kReadingMode = 'playback.readingMode';
  static const String kAfterPlaybackMode = 'playback.afterPlaybackMode';
  static const String kAutoFollowMode = 'playback.autoFollowMode';
  static const String kTextDisplayMode = 'playback.textDisplayMode';
  static const String kFontSize = 'playback.fontSize';
  static const String kSpeed = 'playback.speed';
  static const String kPreRollMs = 'playback.preRollMs';
  static const String kSmartCalibrate = 'playback.smartCalibrate';

  @override
  PlaybackPreferences load() {
    const PlaybackPreferences defaults = PlaybackPreferences();
    final double rawFontSize =
        _prefs.getDouble(kFontSize) ?? defaults.fontSize;
    final double fontSize = rawFontSize.clamp(
      PlaybackPreferences.minFontSize,
      PlaybackPreferences.maxFontSize,
    );
    final double rawSpeed = _prefs.getDouble(kSpeed) ?? defaults.speed;
    final double speed = PlaybackPreferences.speedOptions.contains(rawSpeed)
        ? rawSpeed
        : defaults.speed;
    final int rawPreRoll = _prefs.getInt(kPreRollMs) ?? defaults.preRollMs;
    final int preRollMs = PlaybackPreferences.preRollOptions.contains(rawPreRoll)
        ? rawPreRoll
        : defaults.preRollMs;
    return PlaybackPreferences(
      pronunciation: _enumByName(
        Pronunciation.values,
        _prefs.getString(kPronunciation),
        defaults.pronunciation,
      ),
      readingMode: _enumByName(
        ReadingMode.values,
        _prefs.getString(kReadingMode),
        defaults.readingMode,
      ),
      afterPlaybackMode: _enumByName(
        AfterPlaybackMode.values,
        _prefs.getString(kAfterPlaybackMode),
        defaults.afterPlaybackMode,
      ),
      autoFollowMode: _enumByName(
        AutoFollowMode.values,
        _prefs.getString(kAutoFollowMode),
        defaults.autoFollowMode,
      ),
      textDisplayMode: _enumByName(
        TextDisplayMode.values,
        _prefs.getString(kTextDisplayMode),
        defaults.textDisplayMode,
      ),
      fontSize: fontSize,
      speed: speed,
      preRollMs: preRollMs,
      smartCalibrate:
          _prefs.getBool(kSmartCalibrate) ?? defaults.smartCalibrate,
    );
  }

  @override
  Future<void> save(PlaybackPreferences prefs) async {
    await _prefs.setString(kPronunciation, prefs.pronunciation.name);
    await _prefs.setString(kReadingMode, prefs.readingMode.name);
    await _prefs.setString(kAfterPlaybackMode, prefs.afterPlaybackMode.name);
    await _prefs.setString(kAutoFollowMode, prefs.autoFollowMode.name);
    await _prefs.setString(kTextDisplayMode, prefs.textDisplayMode.name);
    await _prefs.setDouble(kFontSize, prefs.fontSize);
    await _prefs.setDouble(kSpeed, prefs.speed);
    await _prefs.setInt(kPreRollMs, prefs.preRollMs);
    await _prefs.setBool(kSmartCalibrate, prefs.smartCalibrate);
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    String? name,
    T fallback,
  ) {
    if (name == null) return fallback;
    for (final T v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}

/// 内存实现（测试/预览用）。
class MemoryPlaybackPrefsStore implements PlaybackPrefsStore {
  MemoryPlaybackPrefsStore([PlaybackPreferences? initial])
    : _prefs = initial ?? const PlaybackPreferences();

  PlaybackPreferences _prefs;

  @override
  PlaybackPreferences load() => _prefs;

  @override
  Future<void> save(PlaybackPreferences prefs) async {
    _prefs = prefs;
  }
}
