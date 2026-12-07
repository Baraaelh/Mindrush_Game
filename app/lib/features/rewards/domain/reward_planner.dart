import 'dart:math' as math;

import '../../profile/domain/player_profile.dart';
import 'progression.dart';

/// What a claim pays and how the profile changes. Firestore and in-memory
/// repositories both apply plans from [RewardPlanner], so the numbers stay
/// the same everywhere (and match firestore.rules).
class RewardPlan {
  const RewardPlan({
    required this.rewardId,
    required this.kind,
    required this.xp,
    required this.coins,
    required this.details,
    this.stats,
    this.today,
    this.daily,
    this.score = 0,
  });

  final String rewardId;

  /// `solo`, `room`, `daily` or `mission`.
  final String kind;
  final int xp;
  final int coins;

  /// Extra reward-document fields (score, correct, missionId, ...).
  final Map<String, Object> details;

  /// New values, or null when the claim leaves them alone.
  final PlayerStats? stats;
  final DayProgress? today;
  final DailyStreak? daily;

  /// Leaderboard points this claim adds (matches only).
  final int score;

  bool get isMatch => kind == 'solo' || kind == 'room';
}

/// The result shown to the player.
class RewardGrant {
  const RewardGrant({
    required this.xp,
    required this.coins,
    required this.before,
    required this.after,
  });

  final int xp;
  final int coins;
  final LevelProgress before;
  final LevelProgress after;

  bool get leveledUp => after.level > before.level;
}

abstract final class RewardPlanner {
  /// The day counters are kept on, never earlier than the stored day (the
  /// rules reject going back).
  static int _day(PlayerProfile p, int today) => math.max(today, p.today.day);

  static RewardPlan match(
    PlayerProfile p,
    MatchOutcome o, {
    required int today,
    required String nonce,
  }) {
    final base = p.today.forDay(_day(p, today));
    final xp = math.min(o.xp, base.xpRoom());
    return RewardPlan(
      rewardId: o.kind == MatchKind.room
          ? RewardIds.room(o.roomId!, o.matchNo!)
          : RewardIds.solo(nonce),
      kind: o.kind.name,
      xp: xp,
      coins: o.coins,
      score: o.score,
      details: {
        'score': o.score,
        'correct': o.correct,
        'questions': o.questions,
        'bestStreak': o.bestStreak,
        'won': o.won,
        if (o.roomId != null) 'roomId': o.roomId!,
        if (o.matchNo != null) 'matchNo': o.matchNo!,
      },
      stats: PlayerStats(
        gamesPlayed: p.stats.gamesPlayed + 1,
        wins: p.stats.wins + (o.won ? 1 : 0),
        bestScore: math.max(p.stats.bestScore, o.score),
      ),
      today: base.after(o, xp: xp),
    );
  }

  /// Null when today's reward was already claimed.
  static RewardPlan? daily(PlayerProfile p, {required int today}) {
    if (!p.daily.canClaim(today)) return null;
    final streak = p.daily.nextStreak(today);
    return RewardPlan(
      rewardId: RewardIds.daily(today),
      kind: 'daily',
      xp: 0,
      coins: RewardRules.dailyCoins[streak - 1],
      details: const {},
      daily: DailyStreak(day: today, streak: streak),
    );
  }

  /// Null unless the mission is done today and not yet claimed.
  static RewardPlan? mission(
    PlayerProfile p,
    String missionId, {
    required int today,
  }) {
    final m = Mission.byId(missionId);
    final progress = p.today;
    if (m == null || progress.day != _day(p, today)) return null;
    if (!progress.canClaim(m)) return null;
    return RewardPlan(
      rewardId: RewardIds.mission(progress.day, m.id),
      kind: 'mission',
      xp: m.xp,
      coins: m.coins,
      details: {'missionId': m.id},
      today: progress.withClaimed(m.id),
    );
  }

  static RewardGrant grantFor(PlayerProfile p, RewardPlan plan) => RewardGrant(
    xp: plan.xp,
    coins: plan.coins,
    before: p.progress,
    after: Leveling.fromTotal(p.totalXp + plan.xp),
  );
}
