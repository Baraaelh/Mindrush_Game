import 'package:get/get.dart';

import '../core/audio/audio_controller.dart';
import '../core/config/app_settings_controller.dart';
import '../core/l10n/delegates.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/ui/material.dart';
import 'app_services.dart';
import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class MindRushApp extends StatelessWidget {
  const MindRushApp({
    required this.settings,
    required this.services,
    this.navigateOnSession = true,
    super.key,
  });

  final AppSettingsController settings;
  final AppServices services;

  /// Tests can turn off session-driven navigation.
  final bool navigateOnSession;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final arabic = settings.isArabic;
      return GetMaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        initialBinding: InitialBinding(
          settings: settings,
          services: services,
          navigate: navigateOnSession,
        ),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        routingCallback: (routing) {
          if (Get.isRegistered<AudioController>()) {
            Get.find<AudioController>().onRoute(routing?.current);
          }
        },
        locale: settings.locale.value,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        themeMode: settings.themeMode.value,
        theme: AppTheme.build(brightness: Brightness.light, arabic: arabic),
        darkTheme: AppTheme.build(brightness: Brightness.dark, arabic: arabic),
      );
    });
  }
}
