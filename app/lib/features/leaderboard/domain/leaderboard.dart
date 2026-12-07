import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../profile/domain/player_profile.dart';
import '../../rewards/domain/progression.dart';

enum LeaderboardPeriod { weekly, allTime }

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.uid,
    required this.name,
    required this.avatar,
    required this.totalXp,
    required this.score,
    this.frame = FrameKey.none,
  });

  final String uid;
  final String name;
  final AvatarKey avatar;
  final FrameKey frame;
  final int totalXp;
  final int score;

  int get level => Leveling.fromTotal(totalXp).level;
}

class LeaderboardView {
  const LeaderboardView({required this.top, this.me, this.myRank});

  /// Best first.
  final List<LeaderboardEntry> top;

  /// The player's own entry, when they have a score in this period.
  final LeaderboardEntry? me;
  final int? myRank;

  bool get isEmpty => top.isEmpty;
}

abstract interface class LeaderboardRepository {
  Future<Result<LeaderboardView>> load(
    LeaderboardPeriod period, {
    int limit = 50,
  });

  /// Copies a new name or avatar to the player's entry, if they have one.
  Future<void> syncProfile(PlayerProfile profile);
}
