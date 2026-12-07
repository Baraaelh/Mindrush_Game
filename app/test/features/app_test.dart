import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/app/routes/app_routes.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/gallery/presentation/gallery_page.dart';

import '../helpers/fakes.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('shell shows tabs and switches to Arabic RTL', (t) async {
    final settings = AppSettingsController();
    await t.pumpWidget(
      MindRushApp(
        settings: settings,
        services: fakeServices(
          auth: FakeAuthRepository(signedIn: signedInGuest),
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    settings.toggleLanguage();
    await t.pumpAndSettle();

    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('المتصدرون'), findsOneWidget);
    final dir = Directionality.of(t.element(find.text('المتصدرون')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('opens the component gallery', (t) async {
    await t.pumpWidget(
      MindRushApp(
        settings: AppSettingsController(),
        services: fakeServices(
          auth: FakeAuthRepository(signedIn: signedInGuest),
        ),
      ),
    );
    await t.pumpAndSettle();

    // Debug builds link the gallery at the bottom of Settings.
    unawaited(Get.toNamed<void>(AppRoutes.settings));
    await t.pumpAndSettle();
    final link = find.text('Component gallery');
    await t.scrollUntilVisible(link, 200);
    await t.ensureVisible(link);
    await t.pumpAndSettle();
    await t.tap(link);
    await t.pumpAndSettle();

    expect(find.byType(GalleryPage), findsOneWidget);
    expect(find.text('Components'), findsOneWidget);
  });
}
