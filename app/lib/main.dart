import 'dart:ui' show PlatformDispatcher;

import 'app/mindrush_app.dart';
import 'core/config/app_settings_controller.dart';
import 'core/ui/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettingsController(
    initialLocale: AppSettingsController.resolveInitial(
      PlatformDispatcher.instance.locale,
    ),
  );
  runApp(MindRushApp(settings: settings));
}
