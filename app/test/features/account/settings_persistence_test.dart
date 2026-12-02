import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/config/settings_store.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('changes are saved and restored on next start', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    AppSettingsController(store: PrefsSettingsStore(prefs))
      ..setLocale(const Locale('ar'))
      ..setHaptics(enabled: false)
      ..setMusic(enabled: true)
      ..toggleThemeMode();
    await Future<void>.delayed(Duration.zero);

    final restored = AppSettingsController(
      store: PrefsSettingsStore(prefs),
      deviceLocale: const Locale('en'),
    );
    expect(restored.locale.value, const Locale('ar'));
    expect(restored.hapticsEnabled.value, isFalse);
    expect(restored.musicEnabled.value, isTrue);
    expect(restored.soundEnabled.value, isTrue);
    expect(restored.themeMode.value, ThemeMode.light);
  });

  test('first start follows the device language', () {
    final s = AppSettingsController(
      store: MemorySettingsStore(),
      deviceLocale: const Locale('ar', 'EG'),
    );
    expect(s.locale.value, const Locale('ar'));
  });
}
