import 'dart:math';

import '../../game/domain/entities/category.dart';
import '../../game/domain/entities/match_standing.dart';
import '../../game/domain/entities/question.dart';
import '../../game/domain/scoring/scoring_strategy.dart';

/// One planned round: a bank question and the order its options are shown.
class PlanItem {
  const PlanItem({required this.id, required this.order});

  final String id;

  /// `order[k]` is the bank index of the option shown at position k.
  final List<int> order;

  Map<String, Object> toMap() => {'id': id, 'order': order};

  static PlanItem fromMap(Map<Object?, Object?> m) => PlanItem(
    id: m['id']! as String,
    order: [for (final i in m['order']! as List) (i as num).toInt()],
  );
}

/// Pure match rules shared by every device in a room (free-plan rooms have
/// no server; whichever member advances the match applies these).
abstract final class RoomLogic {
  static const scoring = StandardScoring();

  /// Answers up to this long after the deadline still count.
  static const acceptGrace = Duration(milliseconds: 800);

  /// How much faster than the server saw a client may claim to have been.
  static const latencyCredit = Duration(milliseconds: 1500);

  static List<PlanItem> makePlan(
    List<Question> bank,
    int count,
    Category? category,
    Random random,
  ) {
    final pool = [
      for (final q in bank)
        if (category == null || q.public.category == category) q,
    ]..shuffle(random);
    return [
      for (final q in pool.take(count))
        PlanItem(id: q.id, order: [0, 1, 2, 3]..shuffle(random)),
    ];
  }

  static PublicQuestion publicFor(Question q, PlanItem item) => PublicQuestion(
    id: q.id,
    category: q.public.category,
    difficulty: q.public.difficulty,
    prompt: q.public.prompt,
    options: [for (final i in item.order) q.public.options[i]],
  );

  /// Position of the correct answer as shown to players.
  static int correctIndexFor(Question q, PlanItem item) =>
      item.order.indexOf(q.correctIndex);

  /// Client-measured time, clamped: never faster than the server saw minus a
  /// latency allowance, never longer than the question.
  static int responseMs({
    required int clientElapsedMs,
    required int? serverElapsedMs,
    required int limitMs,
  }) {
    final floor = serverElapsedMs == null
        ? 0
        : max(0, serverElapsedMs - latencyCredit.inMilliseconds);
    return clientElapsedMs.clamp(floor, limitMs);
  }

  static int points({
    required bool correct,
    required int responseMs,
    required int limitMs,
  }) => scoring.pointsFor(
    correct: correct,
    elapsed: Duration(milliseconds: responseMs),
    limit: Duration(milliseconds: limitMs),
  );

  /// BRD 7 tie-break: score, correct answers, total time, join order.
  static List<MatchStanding> rank(List<RankInput> members) {
    final sorted = [...members]
      ..sort(
        (a, b) => b.score != a.score
            ? b.score.compareTo(a.score)
            : b.correctCount != a.correctCount
            ? b.correctCount.compareTo(a.correctCount)
            : a.totalResponseMs != b.totalResponseMs
            ? a.totalResponseMs.compareTo(b.totalResponseMs)
            : a.joinedAtMs.compareTo(b.joinedAtMs),
      );
    final out = <MatchStanding>[];
    for (final (i, m) in sorted.indexed) {
      final prev = i == 0 ? null : sorted[i - 1];
      final tied =
          prev != null &&
          prev.score == m.score &&
          prev.correctCount == m.correctCount &&
          prev.totalResponseMs == m.totalResponseMs;
      out.add(
        MatchStanding(
          uid: m.uid,
          displayName: m.displayName,
          avatarKey: m.avatarKey,
          score: m.score,
          correctCount: m.correctCount,
          rank: tied ? out[i - 1].rank : i + 1,
        ),
      );
    }
    return out;
  }

  static const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String code(Random random) => String.fromCharCodes(
    List.generate(
      6,
      (_) => _alphabet.codeUnitAt(random.nextInt(_alphabet.length)),
    ),
  );
}

class RankInput {
  const RankInput({
    required this.uid,
    required this.displayName,
    required this.avatarKey,
    required this.score,
    required this.correctCount,
    required this.totalResponseMs,
    required this.joinedAtMs,
  });

  final String uid;
  final String displayName;
  final String avatarKey;
  final int score;
  final int correctCount;
  final int totalResponseMs;
  final int joinedAtMs;
}
