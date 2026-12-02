import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Firebase Authentication with anonymous (guest) and Google sign-in.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({fb.FirebaseAuth? auth, GoogleSignIn? google})
    : _auth = auth ?? fb.FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleInit;

  @override
  Stream<AppUser?> authStateChanges() => _auth.userChanges().map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<Result<AppUser>> signInAsGuest() => _run(() async {
    final cred = await _auth.signInAnonymously();
    return _map(cred.user)!;
  });

  @override
  Future<Result<AppUser>> signInWithGoogle() => _run(() async {
    final credential = await _googleCredential();
    final cred = await _auth.signInWithCredential(credential);
    return _map(cred.user)!;
  });

  @override
  Future<Result<AppUser>> linkGoogle() => _run(() async {
    final user = _auth.currentUser;
    if (user == null) throw fb.FirebaseAuthException(code: 'no-current-user');
    final credential = await _googleCredential();
    final cred = await user.linkWithCredential(credential);
    await cred.user?.reload();
    return _map(_auth.currentUser ?? cred.user)!;
  });

  @override
  Future<Result<void>> signOut() => _run(() async {
    if (_isGoogle(_auth.currentUser)) {
      await _ensureGoogle();
      await _google.signOut();
    }
    await _auth.signOut();
  });

  @override
  Future<Result<void>> deleteAccount() => _run(() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on fb.FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login' || !_isGoogle(user)) rethrow;
      // Google accounts can confirm again in place, then retry.
      await user.reauthenticateWithCredential(await _googleCredential());
      await user.delete();
    }
    if (_isGoogle(user)) await _google.signOut();
  });

  Future<void> _ensureGoogle() => _googleInit ??= _google.initialize();

  Future<fb.AuthCredential> _googleCredential() async {
    await _ensureGoogle();
    final account = await _google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'Google returned no ID token',
      );
    }
    return fb.GoogleAuthProvider.credential(idToken: idToken);
  }

  static bool _isGoogle(fb.User? user) =>
      user?.providerData.any((p) => p.providerId == 'google.com') ?? false;

  static AppUser? _map(fb.User? user) {
    if (user == null) return null;
    final google = user.providerData
        .where((p) => p.providerId == 'google.com')
        .firstOrNull;
    return AppUser(
      uid: user.uid,
      provider: google != null ? AuthProvider.google : AuthProvider.anonymous,
      email: google?.email ?? user.email,
      displayName: google?.displayName ?? user.displayName,
    );
  }

  /// Maps platform exceptions to typed failures.
  static Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on GoogleSignInException catch (e, st) {
      return switch (e.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => const Err(
          RejectedFailure(AuthErrorCodes.cancelled),
        ),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on fb.FirebaseAuthException catch (e, st) {
      return switch (e.code) {
        'network-request-failed' => const Err(NetworkFailure()),
        'credential-already-in-use' ||
        'email-already-in-use' ||
        'account-exists-with-different-credential' => const Err(
          RejectedFailure(AuthErrorCodes.credentialInUse),
        ),
        'operation-not-allowed' => const Err(
          RejectedFailure(AuthErrorCodes.providerDisabled),
        ),
        'requires-recent-login' => const Err(
          RejectedFailure(AuthErrorCodes.requiresRecentLogin),
        ),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }
  }
}
