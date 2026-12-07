import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/auth/domain/auth_repository.dart';
import 'package:mindrush/features/auth/presentation/onboarding_page.dart';
import 'package:mindrush/features/home/presentation/home_page.dart';

import '../../helpers/fakes.dart';

void main() {
  tearDown(Get.reset);

  Future<(FakeAuthRepository, InMemoryProfileRepository)> launch(
    WidgetTester t, {
    bool signedIn = false,
    AppSettingsController? settings,
  }) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final auth = FakeAuthRepository(signedIn: signedIn ? signedInGuest : null);
    final profiles = InMemoryProfileRepository();
    await t.pumpWidget(
      MindRushApp(
        settings: settings ?? AppSettingsController(),
        services: fakeServices(auth: auth, profiles: profiles),
      ),
    );
    await settle(t);
    return (auth, profiles);
  }

  testWidgets('new user: onboarding, play as guest, lands on Home', (t) async {
    final (_, profiles) = await launch(t);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await t.tap(find.text('Play as Guest'));
    await settle(t);

    expect(find.byType(HomePage), findsOneWidget);
    // New guests are asked for a nickname once.
    expect(find.text('What should we call you?'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'ab');
    await t.pump();
    expect(find.text('Use 3–16 letters, numbers or spaces.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Lina 7');
    await t.pump();
    await t.tap(find.text('Save'));
    await settle(t);
    expect(profiles.docs.values.single.displayName, 'Lina 7');
    expect(find.text('Lina 7'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
  });

  testWidgets('Google cancelled and Google failed show messages', (t) async {
    final (auth, _) = await launch(t);

    auth.nextFailure = const RejectedFailure(AuthErrorCodes.cancelled);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.text('Sign-in cancelled'), findsOneWidget);

    auth.nextFailure = const NetworkFailure();
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.text("Couldn't sign in with Google"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await t.tap(find.text('Try again'));
    await settle(t);
    expect(find.byType(HomePage), findsOneWidget);
    expect(
      find.text('What should we call you?'),
      findsNothing,
      reason: 'Google gives a name',
    );
  });

  testWidgets('blocked popup (web) explains what to do', (t) async {
    final (auth, _) = await launch(t);
    auth.nextFailure = const RejectedFailure(AuthErrorCodes.popupBlocked);
    await t.tap(find.text('Continue with Google'));
    await settle(t);
    expect(find.text('Sign-in window blocked'), findsOneWidget);
  });

  testWidgets('edit nickname validates and saves', (t) async {
    final (_, profiles) = await launch(t, signedIn: true);
    await t.tap(find.text('Profile'));
    await settle(t);

    await t.tap(find.byTooltip('Edit nickname'));
    await settle(t);
    await t.enterText(find.byType(TextField), 'ab');
    await t.pump();
    expect(find.text('Use 3–16 letters, numbers or spaces.'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'يوسف ناصر');
    await t.pump();
    await t.tap(find.text('Save'));
    await settle(t);
    expect(profiles.docs.values.single.displayName, 'يوسف ناصر');
    expect(find.text('يوسف ناصر'), findsOneWidget);
  });

  testWidgets('guest sign-out asks first, then returns to onboarding', (
    t,
  ) async {
    await launch(t, signedIn: true);
    await t.tap(find.text('Profile'));
    await settle(t);
    await t.tap(find.byTooltip('Settings'));
    await settle(t);

    await t.tap(find.text('Sign out'));
    await settle(t);
    expect(find.text('Sign out of the guest account?'), findsOneWidget);
    await t.tap(find.text('Sign out').last);
    await settle(t);
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets(
    'delete account confirms, removes profile, returns to onboarding',
    (t) async {
      final (_, profiles) = await launch(t, signedIn: true);
      await t.tap(find.text('Profile'));
      await settle(t);
      await t.tap(find.byTooltip('Settings'));
      await settle(t);

      await t.ensureVisible(find.text('Delete account'));
      await t.tap(find.text('Delete account'));
      await settle(t);
      expect(find.text('Delete your account?'), findsOneWidget);
      await t.tap(find.text('Keep my account'));
      await settle(t);
      expect(profiles.docs, hasLength(1));

      await t.tap(find.text('Delete account'));
      await settle(t);
      await t.tap(find.text('Delete account').last);
      await settle(t);
      expect(profiles.docs, isEmpty);
      expect(find.byType(OnboardingPage), findsOneWidget);
    },
  );

  testWidgets('language sheet switches the app to Arabic', (t) async {
    await launch(t, signedIn: true);
    await t.tap(find.text('Profile'));
    await settle(t);
    await t.tap(find.byTooltip('Settings'));
    await settle(t);

    await t.tap(find.text('Language'));
    await settle(t);
    await t.tap(find.text('العربية'));
    await t.pump();
    await t.tap(find.text('Done'));
    await settle(t);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}

/// Pumps until no frames are pending, without hanging on endless animations.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 20; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
