import 'package:shared_preferences/shared_preferences.dart';

/// Local, non-sensitive preferences (BRD FR-14: persisted on the device).
abstract interface class SettingsStore {
  String? get languageCode;
  String? get themeMode;
  bool? get sound;
  bool? get music;
  bool? get haptics;

  Future<void> setLanguageCode(String value);
  Future<void> setThemeMode(String value);
  Future<void> setSound({required bool enabled});
  Future<void> setMusic({required bool enabled});
  Future<void> setHaptics({required bool enabled});
}

class PrefsSettingsStore implements SettingsStore {
  PrefsSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kLanguage = 'settings.language';
  static const _kTheme = 'settings.themeMode';
  static const _kSound = 'settings.sound';
  static const _kMusic = 'settings.music';
  static const _kHaptics = 'settings.haptics';

  @override
  String? get languageCode => _prefs.getString(_kLanguage);
  @override
  String? get themeMode => _prefs.getString(_kTheme);
  @override
  bool? get sound => _prefs.getBool(_kSound);
  @override
  bool? get music => _prefs.getBool(_kMusic);
  @override
  bool? get haptics => _prefs.getBool(_kHaptics);

  @override
  Future<void> setLanguageCode(String value) =>
      _prefs.setString(_kLanguage, value);
  @override
  Future<void> setThemeMode(String value) => _prefs.setString(_kTheme, value);
  @override
  Future<void> setSound({required bool enabled}) =>
      _prefs.setBool(_kSound, enabled);
  @override
  Future<void> setMusic({required bool enabled}) =>
      _prefs.setBool(_kMusic, enabled);
  @override
  Future<void> setHaptics({required bool enabled}) =>
      _prefs.setBool(_kHaptics, enabled);
}

/// Non-persistent store for tests and previews.
class MemorySettingsStore implements SettingsStore {
  @override
  String? languageCode;
  @override
  String? themeMode;
  @override
  bool? sound;
  @override
  bool? music;
  @override
  bool? haptics;

  @override
  Future<void> setLanguageCode(String value) async => languageCode = value;
  @override
  Future<void> setThemeMode(String value) async => themeMode = value;
  @override
  Future<void> setSound({required bool enabled}) async => sound = enabled;
  @override
  Future<void> setMusic({required bool enabled}) async => music = enabled;
  @override
  Future<void> setHaptics({required bool enabled}) async => haptics = enabled;
}
