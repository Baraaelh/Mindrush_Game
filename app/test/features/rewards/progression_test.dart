import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/rewards/domain/progression.dart';
import 'package:mindrush/features/rewards/domain/reward_planner.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

PlayerProfile profile({
  int totalXp = 0,
  int coins = 0,
  DailyStreak daily = const DailyStreak(),
  DayProgress today = const DayProgress(),
  PlayerStats stats = const PlayerStats(),
}) => PlayerProfile(
  uid: 'u1',
  displayName: 'Lina',
  avatar: AvatarKey.orbit,
  totalXp: totalXp,
  coins: coins,
  daily: daily,
  today: today,
  stats: stats,
);

const solo = MatchOutcome(
  kind: MatchKind.solo,
  score: 900,
  correct: 8,
  questions: 10,
  bestStreak: 4,
);

void main() {
  group('Leveling', () {
    test('level 1 needs 500 XP, then 250 more per level', () {
      expect(Leveling.fromTotal(0).level, 1);
      expect(Leveling.fromTotal(499).level, 1);
      final l2 = Leveling.fromTotal(500);
      expect(l2.level, 2);
      expect(l2.xpIntoLevel, 0);
      expect(l2.xpForLevel, 750);
      expect(Leveling.fromTotal(500 + 750 + 10).level, 3);
      expect(Leveling.fromTotal(500 + 750 + 10).xpIntoLevel, 10);
    });

    test('stops at the top level', () {
      expect(Leveling.fromTotal(1 << 40).level, Leveling.maxLevel);
    });
  });

  group('GameCalendar', () {
    test('weeks start on Monday (UTC)', () {
      final sunday = DateTime.utc(2026, 12, 6, 23, 59);
      final monday = DateTime.utc(2026, 12, 7);
      expect(GameCalendar.weekOf(monday), GameCalendar.weekOf(sunday) + 1);
      expect(
        GameCalendar.nextWeekStart(DateTime.utc(2026, 12, 9, 15)),
        DateTime.utc(2026, 12, 14),
      );
      expect(
        GameCalendar.nextDayStart(DateTime.utc(2026, 12, 9, 15)),
        DateTime.utc(2026, 12, 10),
      );
    });
  });

  group('match rewards', () {
    test('XP for taking part and each correct answer; coins per correct', () {
      expect(solo.xp, 10 + 5 * 8);
      expect(solo.coins, 16);
    });

    test('a perfect match and a room win add bonuses', () {
      const perfect = MatchOutcome(
        kind: MatchKind.solo,
        score: 1400,
        correct: 10,
        questions: 10,
        bestStreak: 10,
      );
      expect(perfect.xp, 10 + 50 + 20);
      const win = MatchOutcome(
        kind: MatchKind.room,
        score: 700,
        correct: 4,
        questions: 5,
        bestStreak: 3,
        won: true,
        roomId: 'r1',
        matchNo: 2,
      );
      expect(win.xp, 10 + 20 + 20);
      expect(win.coins, 8 + 10);
    });

    test('the plan updates stats and today\'s counters', () {
      final plan = RewardPlanner.match(
        profile(stats: const PlayerStats(gamesPlayed: 2, bestScore: 1200)),
        solo,
        today: 100,
        nonce: 'abc',
      );
      expect(plan.rewardId, 'm_abc');
      expect(plan.stats!.gamesPlayed, 3);
      expect(plan.stats!.bestScore, 1200);
      expect(plan.today!.day, 100);
      expect(plan.today!.correct, 8);
      expect(plan.today!.games, 1);
      expect(plan.today!.matchXp, 50);
    });

    test('match XP stops at the daily cap', () {
      final plan = RewardPlanner.match(
        profile(today: const DayProgress(day: 100, matchXp: 1980)),
        solo,
        today: 100,
        nonce: 'abc',
      );
      expect(plan.xp, 20);
      expect(plan.today!.matchXp, RewardRules.dailyMatchXpCap);
    });

    test('yesterday\'s counters start again from zero', () {
      final plan = RewardPlanner.match(
        profile(today: const DayProgress(day: 99, correct: 40, matchXp: 2000)),
        solo,
        today: 100,
        nonce: 'abc',
      );
      expect(plan.xp, 50);
      expect(plan.today!.correct, 8);
    });

    test('room rewards use a fixed id, so they are claimed once', () {
      const o = MatchOutcome(
        kind: MatchKind.room,
        score: 300,
        correct: 2,
        questions: 5,
        bestStreak: 1,
        roomId: 'r1',
        matchNo: 3,
      );
      expect(
        RewardPlanner.match(profile(), o, today: 1, nonce: 'x').rewardId,
        'r_r1_3',
      );
    });
  });

  group('daily reward', () {
    test('a 7-day cycle that resets after a missed day', () {
      expect(const DailyStreak().coinsFor(100), 20);
      expect(const DailyStreak(day: 99, streak: 3).coinsFor(100), 50);
      expect(const DailyStreak(day: 99, streak: 7).nextStreak(100), 1);
      expect(const DailyStreak(day: 97, streak: 5).nextStreak(100), 1);
    });

    test('once a day', () {
      final p = profile(daily: const DailyStreak(day: 100, streak: 2));
      expect(RewardPlanner.daily(p, today: 100), isNull);
      final next = RewardPlanner.daily(p, today: 101)!;
      expect(next.coins, 40);
      expect(next.daily!.streak, 3);
      expect(next.rewardId, 'd_101');
    });

    test('shows the day to claim, or the one claimed', () {
      const d = DailyStreak(day: 100, streak: 4);
      expect(d.shownDay(100), 4);
      expect(d.shownDay(101), 5);
    });
  });

  group('missions', () {
    test('claimable once when done today', () {
      final p = profile(today: const DayProgress(day: 100, correct: 15));
      final plan = RewardPlanner.mission(p, 'correct15', today: 100)!;
      expect(plan.xp, 50);
      expect(plan.coins, 30);
      expect(plan.rewardId, 'q_100_correct15');
      expect(plan.today!.claimed, ['correct15']);
      final claimed = profile(today: plan.today!);
      expect(RewardPlanner.mission(claimed, 'correct15', today: 100), isNull);
    });

    test('not when unfinished, unknown or from another day', () {
      final p = profile(today: const DayProgress(day: 100, games: 2));
      expect(RewardPlanner.mission(p, 'play3', today: 100), isNull);
      expect(RewardPlanner.mission(p, 'nope', today: 100), isNull);
      final old = profile(today: const DayProgress(day: 99, games: 3));
      expect(RewardPlanner.mission(old, 'play3', today: 100), isNull);
    });
  });

  test('a grant reports a level up', () {
    final p = profile(totalXp: 480);
    final plan = RewardPlanner.match(p, solo, today: 1, nonce: 'n');
    final grant = RewardPlanner.grantFor(p, plan);
    expect(grant.before.level, 1);
    expect(grant.after.level, 2);
    expect(grant.leveledUp, isTrue);
  });
}
