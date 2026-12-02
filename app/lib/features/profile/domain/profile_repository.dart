import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import 'player_profile.dart';

abstract interface class ProfileRepository {
  /// Emits null while the document does not exist.
  Stream<PlayerProfile?> watch(String uid);

  /// Creates the starting profile (level 1, 0 XP, 0 coins).
  Future<Result<void>> create(
    String uid, {
    required String displayName,
    required AvatarKey avatar,
    String? locale,
  });

  Future<Result<void>> update(
    String uid, {
    String? displayName,
    AvatarKey? avatar,
    String? locale,
  });

  Future<Result<void>> delete(String uid);
}
