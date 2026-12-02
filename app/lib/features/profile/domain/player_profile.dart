import '../../../shared/widgets/mr_avatar.dart';

class PlayerStats {
  const PlayerStats({this.gamesPlayed = 0, this.wins = 0, this.bestScore = 0});

  final int gamesPlayed;
  final int wins;
  final int bestScore;
}

/// The player's profile document (`users/{uid}`, BRD 10.4).
///
/// Level, XP, coins and stats are written by trusted backend code only
/// (from M5); the client can change [displayName], [avatar] and [locale].
class PlayerProfile {
  const PlayerProfile({
    required this.uid,
    required this.displayName,
    required this.avatar,
    this.level = 1,
    this.xp = 0,
    this.coins = 0,
    this.stats = const PlayerStats(),
    this.locale,
  });

  final String uid;
  final String displayName;
  final AvatarKey avatar;
  final int level;

  /// XP earned within the current level.
  final int xp;
  final int coins;
  final PlayerStats stats;
  final String? locale;

  PlayerProfile copyWith({
    String? displayName,
    AvatarKey? avatar,
    String? locale,
  }) => PlayerProfile(
    uid: uid,
    displayName: displayName ?? this.displayName,
    avatar: avatar ?? this.avatar,
    level: level,
    xp: xp,
    coins: coins,
    stats: stats,
    locale: locale ?? this.locale,
  );
}

/// XP needed to finish [level]. Product tuning value (BRD 7); the backend
/// uses the same curve when it grants XP (M5).
int xpForLevel(int level) => 500 + (level - 1) * 250;
