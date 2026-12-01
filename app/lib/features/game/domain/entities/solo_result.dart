import 'game_config.dart';
import 'match_state.dart';

/// One answered (or timed-out) question.
class AnswerRecord {
  const AnswerRecord({
    required this.questionId,
    required this.outcome,
    required this.points,
    this.responseTime,
  });

  final String questionId;
  final RoundOutcome outcome;
  final int points;

  /// `null` on timeout.
  final Duration? responseTime;
}

/// Summary of a finished solo session.
class SoloResult {
  SoloResult({required this.config, required List<AnswerRecord> records})
    : records = List.unmodifiable(records);

  final GameConfig config;
  final List<AnswerRecord> records;

  int get total => records.length;

  int get score => records.fold(0, (sum, r) => sum + r.points);

  int get correctCount =>
      records.where((r) => r.outcome == RoundOutcome.correct).length;

  /// Average over questions the player actually answered.
  Duration? get averageResponseTime {
    final times = [
      for (final r in records)
        if (r.responseTime != null) r.responseTime!,
    ];
    if (times.isEmpty) return null;
    final micros =
        times.fold<int>(0, (sum, d) => sum + d.inMicroseconds) ~/ times.length;
    return Duration(microseconds: micros);
  }

  /// Longest run of consecutive correct answers.
  int get bestStreak {
    var best = 0;
    var run = 0;
    for (final r in records) {
      run = r.outcome == RoundOutcome.correct ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best;
  }
}
