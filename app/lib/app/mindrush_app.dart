import 'package:get/get.dart';

import '../core/clock/clock.dart';
import '../core/config/app_settings_controller.dart';
import '../core/l10n/delegates.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../core/ui/material.dart';
import '../features/game/domain/repositories/question_repository.dart';
import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class MindRushApp extends StatelessWidget {
  const MindRushApp({
    required this.settings,
    this.clock,
    this.questions,
    super.key,
  });

  final AppSettingsController settings;

  /// Test overrides.
  final Clock? clock;
  final QuestionRepository? questions;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final arabic = settings.isArabic;
      return GetMaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        initialBinding: InitialBinding(
          settings: settings,
          clock: clock,
          questions: questions,
        ),
        initialRoute: AppRoutes.shell,
        getPages: AppPages.pages,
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
