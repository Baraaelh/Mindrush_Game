import '../../../shared/widgets/mr_avatar.dart';
import '../../rewards/domain/progression.dart';

class PlayerStats {
  const PlayerStats({this.gamesPlayed = 0, this.wins = 0, this.bestScore = 0});

  final int gamesPlayed;
  final int wins;
  final int bestScore;
}

/// The player's profile document (`users/{uid}`, BRD 10.4).
///
/// The player edits [displayName], [avatar], [frame] and [locale]. XP, coins, stats
/// and the daily counters change only together with a reward document, as
/// firestore.rules require (M5).
class PlayerProfile {
  const PlayerProfile({
    required this.uid,
    required this.displayName,
    required this.avatar,
    this.totalXp = 0,
    this.coins = 0,
    this.stats = const PlayerStats(),
    this.locale,
    this.daily = const DailyStreak(),
    this.today = const DayProgress(),
    this.frame = FrameKey.none,
    this.unlocked = const [],
  });

  final String uid;
  final String displayName;
  final AvatarKey avatar;

  /// All XP ever earned; the level is derived from it.
  final int totalXp;
  final int coins;
  final PlayerStats stats;
  final String? locale;
  final DailyStreak daily;

  /// Mission counters of the day stored; use [DayProgress.forDay] to read.
  final DayProgress today;

  final FrameKey frame;

  /// Shop item ids bought with coins (`avatar:nova`, `frame:gold`).
  final List<String> unlocked;

  LevelProgress get progress => Leveling.fromTotal(totalXp);
  int get level => progress.level;

  /// XP earned within the current level.
  int get xp => progress.xpIntoLevel;

  PlayerProfile copyWith({
    String? displayName,
    AvatarKey? avatar,
    String? locale,
    FrameKey? frame,
    int? coins,
    List<String>? unlocked,
  }) => PlayerProfile(
    uid: uid,
    displayName: displayName ?? this.displayName,
    avatar: avatar ?? this.avatar,
    totalXp: totalXp,
    coins: coins ?? this.coins,
    stats: stats,
    locale: locale ?? this.locale,
    daily: daily,
    today: today,
    frame: frame ?? this.frame,
    unlocked: unlocked ?? this.unlocked,
  );
}

/// XP needed to finish [level] (BRD 7).
int xpForLevel(int level) => Leveling.xpForLevel(level);
