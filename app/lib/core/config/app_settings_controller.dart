import 'dart:async';

import 'package:get/get.dart';

import '../ui/material.dart';
import 'settings_store.dart';

/// App-wide settings: language, theme mode, sound, music and haptics.
///
/// Values load synchronously from [SettingsStore] at construction and are
/// saved on every change. Arabic switches both the strings and the text
/// direction (RTL) through the locale.
class AppSettingsController extends GetxController {
  AppSettingsController({
    SettingsStore? store,
    Locale? deviceLocale,
    Locale? initialLocale,
    ThemeMode? initialThemeMode,
  }) : _store = store ?? MemorySettingsStore(),
       locale =
           (initialLocale ??
                   _localeFrom(store?.languageCode) ??
                   resolveInitial(deviceLocale))
               .obs,
       themeMode =
           (initialThemeMode ?? _themeFrom(store?.themeMode) ?? ThemeMode.dark)
               .obs,
       soundEnabled = (store?.sound ?? true).obs,
       musicEnabled = (store?.music ?? false).obs,
       hapticsEnabled = (store?.haptics ?? true).obs;

  static const supportedLanguageCodes = ['en', 'ar'];

  final SettingsStore _store;
  final Rx<Locale> locale;
  final Rx<ThemeMode> themeMode;
  final RxBool soundEnabled;
  final RxBool musicEnabled;
  final RxBool hapticsEnabled;

  bool get isArabic => locale.value.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();
    // GetMaterialApp prefers Get.locale over its `locale` argument, so keep
    // them in sync. MindRushApp rebuilds on the change; no app-wide
    // reassemble (Get.updateLocale) is needed.
    Get.locale = locale.value;
    ever<Locale>(locale, (l) => Get.locale = l);
  }

  void setLocale(Locale value) {
    if (!supportedLanguageCodes.contains(value.languageCode)) return;
    locale.value = value;
    unawaited(_store.setLanguageCode(value.languageCode));
  }

  void toggleLanguage() => setLocale(Locale(isArabic ? 'en' : 'ar'));

  void toggleThemeMode() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    unawaited(_store.setThemeMode(themeMode.value.name));
  }

  void setSound({required bool enabled}) {
    soundEnabled.value = enabled;
    unawaited(_store.setSound(enabled: enabled));
  }

  void setMusic({required bool enabled}) {
    musicEnabled.value = enabled;
    unawaited(_store.setMusic(enabled: enabled));
  }

  void setHaptics({required bool enabled}) {
    hapticsEnabled.value = enabled;
    unawaited(_store.setHaptics(enabled: enabled));
  }

  /// Picks Arabic when the device prefers it, otherwise English.
  static Locale resolveInitial(Locale? device) =>
      device?.languageCode == 'ar' ? const Locale('ar') : const Locale('en');

  static Locale? _localeFrom(String? code) =>
      supportedLanguageCodes.contains(code) ? Locale(code!) : null;

  static ThemeMode? _themeFrom(String? name) => switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => null,
  };
}
