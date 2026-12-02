import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_services.dart';
import 'app/mindrush_app.dart';
import 'app/setup_required_app.dart';
import 'core/config/app_settings_controller.dart';
import 'core/config/settings_store.dart';
import 'core/ui/material.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = AppSettingsController(
    store: PrefsSettingsStore(prefs),
    deviceLocale: PlatformDispatcher.instance.locale,
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on Object catch (error) {
    runApp(SetupRequiredApp(error: error));
    return;
  }

  final info = await PackageInfo.fromPlatform();
  runApp(
    MindRushApp(
      settings: settings,
      services: AppServices.production(prefs, appVersion: info.version),
    ),
  );
}
