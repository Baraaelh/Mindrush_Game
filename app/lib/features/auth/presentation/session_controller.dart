import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/config/app_settings_controller.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../leaderboard/domain/leaderboard.dart';
import '../../profile/domain/display_name.dart';
import '../../profile/domain/player_profile.dart';
import '../../profile/domain/profile_repository.dart';
import '../../shop/domain/cosmetics.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

enum SessionStatus { starting, signedOut, preparingProfile, ready, failed }

/// Who is signed in and their profile, for the whole app.
///
/// Follows auth state, creates the starting profile on first sign-in, and
/// routes between onboarding and the app shell.
class SessionController extends GetxController {
  SessionController({
    required this._auth,
    required this._profiles,
    required this._settings,
    this.navigate = true,
    this.leaderboard,
    Random? random,
  }) : _random = random ?? Random();

  /// Gets the new name or avatar after a profile edit.
  final LeaderboardRepository? leaderboard;

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final AppSettingsController _settings;
  final Random _random;

  /// Tests can turn off route changes.
  final bool navigate;

  final status = SessionStatus.starting.obs;
  final user = Rxn<AppUser>();
  final profile = Rxn<PlayerProfile>();

  /// True right after a guest account got a generated name, so the app can
  /// ask the player what to call them. The UI resets it once handled.
  final askForName = false.obs;
  bool _newGuest = false;

  StreamSubscription<AppUser?>? _authSub;
  StreamSubscription<PlayerProfile?>? _profileSub;
  bool _creating = false;

  /// Pauses automatic profile creation while an account is being deleted.
  bool _deleting = false;

  @override
  void onInit() {
    super.onInit();
    if (navigate) ever<SessionStatus>(status, _route);
    _authSub = _auth.authStateChanges().listen(
      _onUser,
      onError: (Object _) => status.value = SessionStatus.failed,
    );
  }

  void _onUser(AppUser? u) {
    if (u?.uid != user.value?.uid) _deleting = false;
    final sameAccount = u != null && u.uid == user.value?.uid;
    user.value = u;
    if (sameAccount && _profileSub != null) return; // e.g. guest linked Google
    unawaited(_profileSub?.cancel());
    _profileSub = null;
    if (u == null) {
      profile.value = null;
      status.value = SessionStatus.signedOut;
      return;
    }
    status.value = SessionStatus.preparingProfile;
    _profileSub = _profiles.watch(u.uid).listen((p) {
      if (p != null) {
        profile.value = p;
        status.value = SessionStatus.ready;
      } else if (!_deleting) {
        unawaited(_createProfile(u));
      }
    }, onError: (Object _) => status.value = SessionStatus.failed);
  }

  Future<void> _createProfile(AppUser u) async {
    if (_creating) return;
    _creating = true;
    final result = await _profiles.create(
      u.uid,
      displayName: DisplayName.fromProvider(
        u.displayName,
        _random,
        _settings.isArabic ? 'لاعب' : 'Player',
      ),
      avatar:
          Cosmetics.freeAvatars[_random.nextInt(Cosmetics.freeAvatars.length)],
      locale: _settings.locale.value.languageCode,
    );
    _creating = false;
    if (result is Err) {
      status.value = SessionStatus.failed;
    } else if (_newGuest) {
      _newGuest = false;
      askForName.value = true;
    }
  }

  /// Retries after [SessionStatus.failed].
  void retry() {
    final u = user.value;
    unawaited(_profileSub?.cancel());
    _profileSub = null;
    user.value = null;
    _onUser(u);
  }

  Future<Result<AppUser>> signInAsGuest() {
    _newGuest = true;
    return _auth.signInAsGuest();
  }

  Future<Result<AppUser>> signInWithGoogle() => _auth.signInWithGoogle();
  Future<Result<AppUser>> linkGoogle() => _auth.linkGoogle();
  Future<Result<void>> signOut() => _auth.signOut();

  /// Removes the profile document, then the auth account. Profile creation
  /// is paused meanwhile; if deleting the auth account fails, the user is
  /// still signed in and gets a fresh profile, so they are never stuck.
  Future<Result<void>> deleteAccount() async {
    final uid = user.value?.uid;
    if (uid == null) return const Ok(null);
    _deleting = true;
    final removed = await _profiles.delete(uid);
    if (removed is Err) {
      _deleting = false;
      return removed;
    }
    final result = await _auth.deleteAccount();
    if (result is Err) {
      // Still signed in: restore a profile so the app keeps working.
      _deleting = false;
      final current = user.value;
      if (current != null) unawaited(_createProfile(current));
    }
    // On success the pause ends when auth reports the account is gone.
    return result;
  }

  Future<Result<void>> updateProfile({
    String? displayName,
    AvatarKey? avatar,
    FrameKey? frame,
  }) async {
    final uid = user.value!.uid;
    final r = await _profiles.update(
      uid,
      displayName: displayName,
      avatar: avatar,
      frame: frame,
    );
    final p = profile.value;
    if (r is Ok && p != null && leaderboard != null) {
      unawaited(
        leaderboard!.syncProfile(
          p.copyWith(displayName: displayName, avatar: avatar, frame: frame),
        ),
      );
    }
    return r;
  }

  void _route(SessionStatus s) {
    final route = Get.currentRoute;
    switch (s) {
      case SessionStatus.signedOut:
        if (route != AppRoutes.onboarding) {
          unawaited(Get.offAllNamed<void>(AppRoutes.onboarding));
        }
      case SessionStatus.ready:
        if (route == AppRoutes.splash || route == AppRoutes.onboarding) {
          unawaited(Get.offAllNamed<void>(AppRoutes.shell));
        }
      case SessionStatus.starting ||
          SessionStatus.preparingProfile ||
          SessionStatus.failed:
        break;
    }
  }

  @override
  void onClose() {
    unawaited(_authSub?.cancel());
    unawaited(_profileSub?.cancel());
    super.onClose();
  }
}
