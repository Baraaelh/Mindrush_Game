import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/l10n/delegates.dart';
import 'package:mindrush/core/l10n/generated/app_localizations.dart';
import 'package:mindrush/core/theme/app_theme.dart';
import 'package:mindrush/core/ui/material.dart';

/// Pumps [child] inside a themed, localized MaterialApp.
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.dark,
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: AppTheme.build(
        brightness: brightness,
        arabic: locale.languageCode == 'ar',
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
