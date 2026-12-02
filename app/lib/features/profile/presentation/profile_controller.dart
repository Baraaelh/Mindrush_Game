import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/display_name.dart';

enum ProfileMessage { none, saved, saveFailed, linked, linkFailed }

enum LinkOutcome { linked, cancelled, inUse, failed }

class ProfileController extends GetxController {
  ProfileController({required this.session});

  final SessionController session;

  final editingName = false.obs;
  final draftName = ''.obs;
  final saving = false.obs;
  final linking = false.obs;

  bool get draftValid =>
      DisplayName.isValid(DisplayName.normalize(draftName.value));

  void startEditing() {
    draftName.value = session.profile.value?.displayName ?? '';
    editingName.value = true;
  }

  void cancelEditing() => editingName.value = false;

  /// Returns null on success, or the failure.
  Future<Failure?> saveName() async {
    final name = DisplayName.normalize(draftName.value);
    if (!DisplayName.isValid(name)) {
      return const RejectedFailure('invalid-name');
    }
    saving.value = true;
    final r = await session.updateProfile(displayName: name);
    saving.value = false;
    if (r is Ok) editingName.value = false;
    return r.failureOrNull;
  }

  Future<Failure?> setAvatar(AvatarKey avatar) async =>
      (await session.updateProfile(avatar: avatar)).failureOrNull;

  Future<LinkOutcome> linkGoogle() async {
    if (linking.value) return LinkOutcome.failed;
    linking.value = true;
    final r = await session.linkGoogle();
    linking.value = false;
    return switch (r) {
      Ok() => LinkOutcome.linked,
      Err(failure: RejectedFailure(code: AuthErrorCodes.cancelled)) =>
        LinkOutcome.cancelled,
      Err(failure: RejectedFailure(code: AuthErrorCodes.credentialInUse)) =>
        LinkOutcome.inUse,
      Err() => LinkOutcome.failed,
    };
  }

  /// After [LinkOutcome.inUse]: leave the guest account for the existing one.
  Future<void> switchToGoogleAccount() async {
    final out = await session.signOut();
    if (out is Ok) unawaited(session.signInWithGoogle());
  }
}
