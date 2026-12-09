import '../../../core/audio/audio_controller.dart';
import '../../../core/audio/sounds.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/progression.dart';
import '../domain/progression_repository.dart';
import '../domain/reward_planner.dart';

/// Where the rewards of a finished match stand, for the results screens.
sealed class RewardStatus {
  const RewardStatus();
}

final class RewardSaving extends RewardStatus {
  const RewardSaving();
}

final class RewardGranted extends RewardStatus {
  const RewardGranted(this.grant, {this.capped = false});

  final RewardGrant grant;

  /// Today's match-XP limit cut this reward.
  final bool capped;
}

final class RewardOffline extends RewardStatus {
  const RewardOffline();
}

final class RewardFailed extends RewardStatus {
  const RewardFailed();
}

/// Claims a match and maps the result for display.
Future<RewardStatus> claimMatchReward(
  ProgressionRepository repo,
  MatchOutcome outcome,
) async {
  final r = await repo.claimMatch(outcome);
  if (r case Ok(:final value) when value.leveledUp) Sounds.play(Sfx.levelUp);
  return switch (r) {
    Ok(:final value) => RewardGranted(value, capped: value.xp < outcome.xp),
    Err(failure: NetworkFailure()) => const RewardOffline(),
    Err() => const RewardFailed(),
  };
}
