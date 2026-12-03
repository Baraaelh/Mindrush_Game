import '../../../core/errors/result.dart';
import 'app_user.dart';

/// Stable failure codes carried by RejectedFailure from auth operations.
abstract final class AuthErrorCodes {
  static const cancelled = 'sign-in-cancelled';
  static const credentialInUse = 'credential-already-in-use';
  static const providerDisabled = 'provider-disabled';
  static const requiresRecentLogin = 'requires-recent-login';

  /// Web only: the browser blocked the Google sign-in popup.
  static const popupBlocked = 'popup-blocked';
}

abstract interface class AuthRepository {
  /// Emits the current user immediately, then on every change.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<Result<AppUser>> signInAsGuest();

  Future<Result<AppUser>> signInWithGoogle();

  /// Upgrades the current guest account to Google, keeping the same uid and
  /// profile. Fails with [AuthErrorCodes.credentialInUse] when that Google
  /// account already belongs to another MindRush account.
  Future<Result<AppUser>> linkGoogle();

  Future<Result<void>> signOut();

  /// Deletes the auth account. May ask the user to confirm with Google again.
  Future<Result<void>> deleteAccount();
}
