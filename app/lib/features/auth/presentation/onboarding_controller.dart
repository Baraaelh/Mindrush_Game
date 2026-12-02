import 'package:get/get.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/auth_repository.dart';
import 'session_controller.dart';

enum OnboardingBusy { none, guest, google }

enum OnboardingNotice {
  none,
  googleCancelled,
  googleFailed,
  guestFailed,
  providerDisabled,
  popupBlocked,
}

/// Sign-in buttons. On success SessionController takes over and navigates.
class OnboardingController extends GetxController {
  OnboardingController({required this._session});

  final SessionController _session;

  final busy = OnboardingBusy.none.obs;
  final notice = OnboardingNotice.none.obs;

  Future<void> playAsGuest() async {
    if (busy.value != OnboardingBusy.none) return;
    busy.value = OnboardingBusy.guest;
    notice.value = OnboardingNotice.none;
    final r = await _session.signInAsGuest();
    busy.value = OnboardingBusy.none;
    if (r case Err(:final failure)) {
      notice.value = _isDisabled(failure)
          ? OnboardingNotice.providerDisabled
          : OnboardingNotice.guestFailed;
    }
  }

  Future<void> continueWithGoogle() async {
    if (busy.value != OnboardingBusy.none) return;
    busy.value = OnboardingBusy.google;
    notice.value = OnboardingNotice.none;
    final r = await _session.signInWithGoogle();
    busy.value = OnboardingBusy.none;
    if (r case Err(:final failure)) {
      notice.value = switch (failure) {
        RejectedFailure(code: AuthErrorCodes.cancelled) =>
          OnboardingNotice.googleCancelled,
        RejectedFailure(code: AuthErrorCodes.popupBlocked) =>
          OnboardingNotice.popupBlocked,
        _ when _isDisabled(failure) => OnboardingNotice.providerDisabled,
        _ => OnboardingNotice.googleFailed,
      };
    }
  }

  static bool _isDisabled(Failure f) =>
      f is RejectedFailure && f.code == AuthErrorCodes.providerDisabled;
}
