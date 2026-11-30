import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/ui/material.dart';

void main() {
  test('toggles language and theme', () {
    final s = AppSettingsController();
    expect(s.isArabic, isFalse);
    s.toggleLanguage();
    expect(s.locale.value, const Locale('ar'));
    expect(s.isArabic, isTrue);
    expect(s.themeMode.value, ThemeMode.dark);
    s.toggleThemeMode();
    expect(s.themeMode.value, ThemeMode.light);
  });

  test('rejects unsupported locales', () {
    final s = AppSettingsController()..setLocale(const Locale('fr'));
    expect(s.locale.value, const Locale('en'));
  });

  test('resolves initial locale from device', () {
    expect(
      AppSettingsController.resolveInitial(const Locale('ar', 'SA')),
      const Locale('ar'),
    );
    expect(
      AppSettingsController.resolveInitial(const Locale('de')),
      const Locale('en'),
    );
    expect(AppSettingsController.resolveInitial(null), const Locale('en'));
  });
}
