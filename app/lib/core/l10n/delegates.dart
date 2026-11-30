// Localization delegates for GetMaterialApp.
//
// flutter_localizations' Material/Cupertino delegates are deprecated in
// favour of material_ui/cupertino_ui, but GetMaterialApp still uses the
// framework's Material types (see core/ui/material.dart), so these are the
// matching delegates until GetX supports material_ui.
// ignore_for_file: deprecated_member_use
import 'package:flutter_localizations/flutter_localizations.dart';

import '../ui/material.dart';
import 'generated/app_localizations.dart';

const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
