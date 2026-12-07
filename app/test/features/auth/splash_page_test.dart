import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/l10n/delegates.dart';
import 'package:mindrush/core/l10n/generated/app_localizations.dart';
import 'package:mindrush/core/theme/app_theme.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/auth/presentation/session_controller.dart';
import 'package:mindrush/features/auth/presentation/splash_page.dart';
import 'package:mindrush/shared/widgets/brand_mark.dart';

import '../../helpers/fakes.dart';

void main() {
  tearDown(Get.reset);

  for (final lang in ['en', 'ar']) {
    testWidgets('splash content is horizontally centered ($lang)', (t) async {
      Get.put(
        SessionController(
          auth: FakeAuthRepository(),
          profiles: InMemoryProfileRepository(),
          settings: AppSettingsController(),
          navigate: false,
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          theme: AppTheme.build(
            brightness: Brightness.dark,
            arabic: lang == 'ar',
          ),
          home: const SplashPage(),
        ),
      );
      await t.pump();
      final screen = t.getSize(find.byType(SplashPage));
      final mark = t.getCenter(find.byType(BrandMark));
      expect(mark.dx, moreOrLessEquals(screen.width / 2, epsilon: 0.5));
      final bar = t.getCenter(find.byType(LinearProgressIndicator));
      expect(bar.dx, moreOrLessEquals(screen.width / 2, epsilon: 0.5));
    });
  }
}
