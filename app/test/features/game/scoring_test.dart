import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/game/domain/scoring/scoring_strategy.dart';

void main() {
  const s = StandardScoring();
  const limit = Duration(seconds: 15);

  test('wrong or unanswered scores 0', () {
    expect(
      s.pointsFor(correct: false, elapsed: Duration.zero, limit: limit),
      0,
    );
  });

  test('instant correct answer gets the full bonus', () {
    expect(
      s.pointsFor(correct: true, elapsed: Duration.zero, limit: limit),
      150,
    );
  });

  test('bonus scales with time left', () {
    // 7.5 s left of 15 -> half bonus.
    expect(
      s.pointsFor(
        correct: true,
        elapsed: const Duration(milliseconds: 7500),
        limit: limit,
      ),
      125,
    );
  });

  test('answer at the deadline gets the base only, never negative', () {
    expect(s.pointsFor(correct: true, elapsed: limit, limit: limit), 100);
    expect(
      s.pointsFor(
        correct: true,
        elapsed: const Duration(seconds: 20),
        limit: limit,
      ),
      100,
    );
  });
}
