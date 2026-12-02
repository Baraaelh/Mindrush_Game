import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/auth/domain/app_user.dart';
import 'package:mindrush/features/auth/presentation/session_controller.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late InMemoryProfileRepository profiles;
  late SessionController session;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  SessionController make({AppUser? signedIn}) {
    auth = FakeAuthRepository(signedIn: signedIn);
    profiles = InMemoryProfileRepository();
    return session = SessionController(
      auth: auth,
      profiles: profiles,
      settings: AppSettingsController(),
      navigate: false,
    )..onInit();
  }

  tearDown(() => session.onClose());

  test('no user: signed out', () async {
    make();
    await settle();
    expect(session.status.value, SessionStatus.signedOut);
  });

  test('guest sign-in creates a level-1 profile and becomes ready', () async {
    make();
    await settle();
    await session.signInAsGuest();
    await settle();
    expect(session.status.value, SessionStatus.ready);
    final p = session.profile.value!;
    expect(p.level, 1);
    expect(p.xp, 0);
    expect(p.coins, 0);
    expect(p.displayName, startsWith('Player '));
    expect(p.locale, 'en');
  });

  test('Google sign-in uses the Google name', () async {
    make();
    await settle();
    await session.signInWithGoogle();
    await settle();
    expect(session.profile.value!.displayName, 'Rania Mansour');
  });

  test('profile creation failure, then retry', () async {
    make(signedIn: signedInGuest);
    profiles.nextFailure = const NetworkFailure();
    await settle();
    await settle();
    expect(session.status.value, SessionStatus.failed);

    session.retry();
    await settle();
    await settle();
    expect(session.status.value, SessionStatus.ready);
  });

  test('linking Google keeps the same profile', () async {
    make(signedIn: signedInGuest);
    await settle();
    await settle();
    await session.updateProfile(displayName: 'Guest Hero');
    await settle();
    final r = await session.linkGoogle();
    await settle();
    expect(r.isOk, isTrue);
    expect(session.user.value!.isGuest, isFalse);
    expect(session.profile.value!.displayName, 'Guest Hero');
    expect(profiles.docs, hasLength(1));
  });

  test('delete removes the profile and signs out', () async {
    make(signedIn: signedInGuest);
    await settle();
    await settle();
    final r = await session.deleteAccount();
    await settle();
    expect(r.isOk, isTrue);
    expect(profiles.docs, isEmpty);
    expect(session.status.value, SessionStatus.signedOut);
  });

  test('delete stops if the profile cannot be removed', () async {
    make(signedIn: signedInGuest);
    await settle();
    await settle();
    profiles.nextFailure = const NetworkFailure();
    final r = await session.deleteAccount();
    expect(r, isA<Err<void>>());
    expect(auth.currentUser, isNotNull);
  });
}
