/// One player's final place in a multiplayer match.
class MatchStanding {
  const MatchStanding({
    required this.uid,
    required this.displayName,
    required this.avatarKey,
    required this.score,
    required this.correctCount,
    required this.rank,
  });

  final String uid;
  final String displayName;
  final String avatarKey;
  final int score;
  final int correctCount;
  final int rank;
}
