import 'dart:math' as math;

/// Progression rules (BRD 7, M5). The same numbers are enforced by
/// firebase/firestore.rules, so change both together.
///
/// Without a backend (free plan) the client writes rewards itself; the rules
/// cap every write, rate-limit matches and make claims idempotent.
abstract final class RewardRules {
  static const xpParticipation = 10;
  static const xpPerCorrect = 5;
  static const xpPerfectBonus = 20;
  static const xpWinBonus = 20;
  static const coinsPerCorrect = 2;
  static const coinsWinBonus = 10;

  /// Most questions a match can have (rooms allow up to 20).
  static const maxCorrect = 20;
  static const maxPointsPerQuestion = 150;

  /// XP from matches per day; missions and the daily reward come on top.
  static const dailyMatchXpCap = 2000;

  /// Shortest gap between two match rewards.
  static const minMatchGap = Duration(seconds: 20);

  /// Coins for day 1..7 of the daily-reward streak.
  static const dailyCoins = [20, 30, 40, 50, 60, 80, 150];
}

/// Level curve: finishing [level] costs 500 + (level - 1) * 250 XP.
abstract final class Leveling {
  static const maxLevel = 100;

  static int xpForLevel(int level) => 500 + (level - 1) * 250;

  static LevelProgress fromTotal(int totalXp) {
    var level = 1;
    var left = math.max(0, totalXp);
    while (level < maxLevel && left >= xpForLevel(level)) {
      left -= xpForLevel(level);
      level++;
    }
    return LevelProgress(
      level: level,
      xpIntoLevel: left,
      xpForLevel: xpForLevel(level),
    );
  }
}

class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForLevel,
  });

  final int level;
  final int xpIntoLevel;
  final int xpForLevel;
}

/// Day and week numbers in UTC, as the rules compute them from
/// `request.time`. Weeks start on Monday.
abstract final class GameCalendar {
  static const _dayMs = 86400000;

  static int dayOf(DateTime t) => t.toUtc().millisecondsSinceEpoch ~/ _dayMs;

  /// 1 Jan 1970 was a Thursday, so +3 makes weeks start on Monday.
  static int weekOf(DateTime t) => (dayOf(t) + 3) ~/ 7;

  static DateTime startOfDay(int day) =>
      DateTime.fromMillisecondsSinceEpoch(day * _dayMs, isUtc: true);

  static DateTime nextDayStart(DateTime t) => startOfDay(dayOf(t) + 1);

  static DateTime nextWeekStart(DateTime t) =>
      startOfDay((weekOf(t) + 1) * 7 - 3);

  static String weeklyBoardId(DateTime t) => 'w${weekOf(t)}';
}

enum MatchKind { solo, room }

/// What a finished match reports for rewards.
class MatchOutcome {
  const MatchOutcome({
    required this.kind,
    required this.score,
    required this.correct,
    required this.questions,
    required this.bestStreak,
    this.won = false,
    this.roomId,
    this.matchNo,
  });

  final MatchKind kind;
  final int score;
  final int correct;
  final int questions;
  final int bestStreak;

  /// Rank 1 in a room with at least two players.
  final bool won;
  final String? roomId;
  final int? matchNo;

  bool get perfect => questions >= 5 && correct == questions;

  int get xp =>
      RewardRules.xpParticipation +
      RewardRules.xpPerCorrect * correct +
      (perfect ? RewardRules.xpPerfectBonus : 0) +
      (won ? RewardRules.xpWinBonus : 0);

  int get coins =>
      RewardRules.coinsPerCorrect * correct +
      (won ? RewardRules.coinsWinBonus : 0);
}

/// A daily mission. The set is the same every day for now.
enum MissionMetric { correct, games, streak, roomWins }

class Mission {
  const Mission({
    required this.id,
    required this.metric,
    required this.target,
    required this.xp,
    required this.coins,
  });

  final String id;
  final MissionMetric metric;
  final int target;
  final int xp;
  final int coins;

  static const catalog = [
    Mission(
      id: 'correct15',
      metric: MissionMetric.correct,
      target: 15,
      xp: 50,
      coins: 30,
    ),
    Mission(
      id: 'play3',
      metric: MissionMetric.games,
      target: 3,
      xp: 40,
      coins: 20,
    ),
    Mission(
      id: 'streak5',
      metric: MissionMetric.streak,
      target: 5,
      xp: 60,
      coins: 40,
    ),
    Mission(
      id: 'roomWin1',
      metric: MissionMetric.roomWins,
      target: 1,
      xp: 80,
      coins: 50,
    ),
  ];

  static Mission? byId(String id) {
    for (final m in catalog) {
      if (m.id == id) return m;
    }
    return null;
  }
}

/// Today's counters (`users/{uid}.missions`). Counters of an older day read
/// as zero.
class DayProgress {
  const DayProgress({
    this.day = -1,
    this.correct = 0,
    this.games = 0,
    this.streak = 0,
    this.roomWins = 0,
    this.matchXp = 0,
    this.claimed = const [],
  });

  final int day;
  final int correct;
  final int games;

  /// Best run of correct answers in one match today.
  final int streak;
  final int roomWins;

  /// XP from matches today, limited by [RewardRules.dailyMatchXpCap].
  final int matchXp;
  final List<String> claimed;

  DayProgress forDay(int today) =>
      day == today ? this : DayProgress(day: today);

  int valueOf(MissionMetric metric) => switch (metric) {
    MissionMetric.correct => correct,
    MissionMetric.games => games,
    MissionMetric.streak => streak,
    MissionMetric.roomWins => roomWins,
  };

  bool isDone(Mission m) => valueOf(m.metric) >= m.target;
  bool isClaimed(Mission m) => claimed.contains(m.id);
  bool canClaim(Mission m) => isDone(m) && !isClaimed(m);

  /// XP this match may still add today.
  int xpRoom() => math.max(0, RewardRules.dailyMatchXpCap - matchXp);

  DayProgress after(MatchOutcome o, {required int xp}) => DayProgress(
    day: day,
    correct: correct + o.correct,
    games: games + 1,
    streak: math.max(streak, o.bestStreak),
    roomWins: roomWins + (o.kind == MatchKind.room && o.won ? 1 : 0),
    matchXp: matchXp + xp,
    claimed: claimed,
  );

  DayProgress withClaimed(String missionId) => DayProgress(
    day: day,
    correct: correct,
    games: games,
    streak: streak,
    roomWins: roomWins,
    matchXp: matchXp,
    claimed: [...claimed, missionId],
  );

  Map<String, Object> toMap() => {
    'day': day,
    'correct': correct,
    'games': games,
    'streak': streak,
    'roomWins': roomWins,
    'matchXp': matchXp,
    'claimed': claimed,
  };
}

/// Daily-reward streak (`users/{uid}.daily`): the last day claimed and its
/// place in the 7-day cycle.
class DailyStreak {
  const DailyStreak({this.day = -1, this.streak = 0});

  final int day;
  final int streak;

  bool canClaim(int today) => day < today;

  /// Streak value a claim today would set (1..7).
  int nextStreak(int today) => day == today - 1 ? streak % 7 + 1 : 1;

  /// The day of the cycle to show: tomorrow's claim if one is due, else the
  /// one already claimed.
  int shownDay(int today) => canClaim(today) ? nextStreak(today) : streak;

  int coinsFor(int today) => RewardRules.dailyCoins[nextStreak(today) - 1];
}

/// Reward document ids. Fixed ids make claims idempotent: a reward document
/// can be created once and never changed.
abstract final class RewardIds {
  static String room(String roomId, int matchNo) => 'r_${roomId}_$matchNo';
  static String solo(String nonce) => 'm_$nonce';
  static String daily(int day) => 'd_$day';
  static String mission(int day, String missionId) => 'q_${day}_$missionId';
}
