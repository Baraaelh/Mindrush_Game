/// Turns one answer into points. Swappable per mode (BRD 10.6, Strategy).
abstract interface class ScoringStrategy {
  int pointsFor({
    required bool correct,
    required Duration elapsed,
    required Duration limit,
  });
}

/// BRD section 7: 100 points for a correct answer plus a 0-50 speed bonus
/// proportional to the time left. Wrong or unanswered: 0. No negatives.
class StandardScoring implements ScoringStrategy {
  const StandardScoring({this.base = 100, this.maxSpeedBonus = 50});

  final int base;
  final int maxSpeedBonus;

  @override
  int pointsFor({
    required bool correct,
    required Duration elapsed,
    required Duration limit,
  }) {
    if (!correct || limit <= Duration.zero) return 0;
    final left = (limit - elapsed).inMicroseconds.clamp(
      0,
      limit.inMicroseconds,
    );
    final bonus = (maxSpeedBonus * left / limit.inMicroseconds).round();
    return base + bonus;
  }
}
