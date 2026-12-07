import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/leaderboard/domain/leaderboard.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/rewards/domain/progression.dart';
import 'package:mindrush/features/rewards/domain/progression_repository.dart';
import 'package:mindrush/features/rewards/domain/reward_planner.dart';

import 'fakes.dart';

/// Applies [RewardPlanner] plans to an [InMemoryProfileRepository], like the
/// Firestore repository does, and records claims for assertions.
class InMemoryProgressionRepository implements ProgressionRepository {
  InMemoryProgressionRepository({
    required this.profiles,
    required this.uid,
    required this.clock,
    this.leaderboard,
  });

  final InMemoryProfileRepository profiles;
  final String? Function() uid;
  final Clock clock;
  final FakeLeaderboardRepository? leaderboard;
  final claimed = <String>{};
  final matches = <MatchOutcome>[];
  Failure? nextFailure;
  int _nonce = 0;

  @override
  Future<Result<RewardGrant>> claimMatch(MatchOutcome outcome) {
    matches.add(outcome);
    return _claim(
      (p, today) => RewardPlanner.match(
        p,
        outcome,
        today: today,
        nonce: 'nonce${_nonce++}',
      ),
    );
  }

  @override
  Future<Result<RewardGrant>> claimDaily() =>
      _claim((p, today) => RewardPlanner.daily(p, today: today));

  @override
  Future<Result<RewardGrant>> claimMission(String missionId) =>
      _claim((p, today) => RewardPlanner.mission(p, missionId, today: today));

  Future<Result<RewardGrant>> _claim(
    RewardPlan? Function(PlayerProfile p, int today) planFor,
  ) async {
    final f = nextFailure;
    nextFailure = null;
    if (f != null) return Err(f);
    final id = uid();
    final p = id == null ? null : profiles.docs[id];
    if (p == null) return const Err(UnauthenticatedFailure());
    final plan = planFor(p, GameCalendar.dayOf(clock.now()));
    if (plan == null || claimed.contains(plan.rewardId)) {
      return const Err(RejectedFailure('already-claimed'));
    }
    claimed.add(plan.rewardId);
    final next = PlayerProfile(
      uid: p.uid,
      displayName: p.displayName,
      avatar: p.avatar,
      locale: p.locale,
      totalXp: p.totalXp + plan.xp,
      coins: p.coins + plan.coins,
      stats: plan.stats ?? p.stats,
      today: plan.today ?? p.today,
      daily: plan.daily ?? p.daily,
    );
    profiles.put(next);
    if (plan.isMatch) leaderboard?.add(next, plan.score);
    return Ok(RewardPlanner.grantFor(p, plan));
  }
}

class FakeLeaderboardRepository implements LeaderboardRepository {
  FakeLeaderboardRepository({List<LeaderboardEntry>? weekly, this.myUid})
    : weekly = [...?weekly],
      allTime = [...?weekly];

  final List<LeaderboardEntry> weekly;
  final List<LeaderboardEntry> allTime;
  final String? myUid;
  Failure? nextFailure;
  int loads = 0;

  void add(PlayerProfile p, int score) {
    for (final list in [weekly, allTime]) {
      final i = list.indexWhere((e) => e.uid == p.uid);
      final before = i >= 0 ? list[i].score : 0;
      final e = LeaderboardEntry(
        uid: p.uid,
        name: p.displayName,
        avatar: p.avatar,
        totalXp: p.totalXp,
        score: before + score,
      );
      if (i >= 0) {
        list[i] = e;
      } else {
        list.add(e);
      }
    }
  }

  @override
  Future<Result<LeaderboardView>> load(
    LeaderboardPeriod period, {
    int limit = 50,
  }) async {
    loads++;
    final f = nextFailure;
    nextFailure = null;
    if (f != null) return Err(f);
    final list = [...(period == LeaderboardPeriod.weekly ? weekly : allTime)]
      ..sort((a, b) => b.score.compareTo(a.score));
    final index = list.indexWhere((e) => e.uid == myUid);
    return Ok(
      LeaderboardView(
        top: list.take(limit).toList(),
        me: index >= 0 ? list[index] : null,
        myRank: index >= 0 ? index + 1 : null,
      ),
    );
  }

  @override
  Future<void> syncProfile(PlayerProfile profile) async {}
}
