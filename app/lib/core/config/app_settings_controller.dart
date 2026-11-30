import 'package:get/get.dart';

import '../ui/material.dart';

/// App-wide presentation settings: language and theme mode.
///
/// Arabic switches both the strings and the text direction (RTL) through the
/// locale. Persistence is added with the Settings feature (M3); for now the
/// initial values come from the constructor.
class AppSettingsController extends GetxController {
  AppSettingsController({
    Locale initialLocale = const Locale('en'),
    ThemeMode initialThemeMode = ThemeMode.dark,
  }) : locale = initialLocale.obs,
       themeMode = initialThemeMode.obs;

  static const supportedLanguageCodes = ['en', 'ar'];

  final Rx<Locale> locale;
  final Rx<ThemeMode> themeMode;

  bool get isArabic => locale.value.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();
    // GetMaterialApp only reads its `locale` argument once; later changes must
    // go through Get.updateLocale so strings and text direction update.
    ever<Locale>(locale, Get.updateLocale);
  }

  void setLocale(Locale value) {
    if (!supportedLanguageCodes.contains(value.languageCode)) return;
    locale.value = value;
  }

  void toggleLanguage() => setLocale(Locale(isArabic ? 'en' : 'ar'));

  void toggleThemeMode() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  /// Picks Arabic when the device prefers it, otherwise English.
  static Locale resolveInitial(Locale? device) =>
      device?.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
}
