import '../../../core/errors/result.dart';
import 'progression.dart';
import 'reward_planner.dart';

/// Claims rewards for the signed-in player. Each claim writes the reward
/// once; repeating a claim fails with `RejectedFailure('already-claimed')`.
abstract interface class ProgressionRepository {
  /// XP, coins, stats, mission counters and leaderboard score of a match.
  Future<Result<RewardGrant>> claimMatch(MatchOutcome outcome);

  Future<Result<RewardGrant>> claimDaily();

  Future<Result<RewardGrant>> claimMission(String missionId);
}
