import 'game_config.dart';
import 'match_standing.dart';
import 'question.dart';
import 'solo_result.dart';

enum RoundOutcome { correct, incorrect, timeout }

/// Every phase of a match. The UI switches on this exhaustively.
///
/// Times are absolute (from the engine's Clock) so the UI renders countdowns
/// from deadlines rather than counting ticks.
sealed class MatchState {
  const MatchState();
}

/// Questions are being loaded.
final class MatchLoading extends MatchState {
  const MatchLoading();
}

/// "Get ready" 3-2-1 before the first question.
final class MatchCountdown extends MatchState {
  const MatchCountdown({
    required this.config,
    required this.total,
    required this.endsAt,
  });

  final GameConfig config;
  final int total;
  final DateTime endsAt;
}

/// A question is on screen and the clock is running.
final class QuestionActive extends MatchState {
  const QuestionActive({
    required this.index,
    required this.total,
    required this.question,
    required this.startedAt,
    required this.deadline,
    required this.score,
    required this.history,
    this.selectedIndex,
    this.pendingSend = false,
    this.answeredCount,
    this.playerCount,
  });

  /// Multiplayer: the player's locked choice while waiting for the others.
  final int? selectedIndex;

  /// Multiplayer: the choice could not be sent yet (offline); retrying.
  final bool pendingSend;

  /// Multiplayer: how many players answered so far, and how many play.
  final int? answeredCount;
  final int? playerCount;

  /// Zero-based.
  final int index;
  final int total;
  final PublicQuestion question;
  final DateTime startedAt;
  final DateTime deadline;
  final int score;

  /// Outcomes of earlier rounds, for the progress bar.
  final List<RoundOutcome> history;

  Duration get limit => deadline.difference(startedAt);
}

/// The answer is revealed; the next question starts at [nextAt].
final class Reveal extends MatchState {
  const Reveal({
    required this.index,
    required this.total,
    required this.question,
    required this.correctIndex,
    required this.selectedIndex,
    required this.outcome,
    required this.points,
    required this.score,
    required this.responseTime,
    required this.explanation,
    required this.revealedAt,
    required this.nextAt,
    required this.history,
    required this.limit,
    this.correctCount,
    this.playerCount,
  });

  /// Multiplayer: how many players got this round right, out of how many.
  final int? correctCount;
  final int? playerCount;

  /// Time allowed for this question.
  final Duration limit;

  final int index;
  final int total;
  final PublicQuestion question;
  final int correctIndex;

  /// `null` on timeout.
  final int? selectedIndex;
  final RoundOutcome outcome;
  final int points;
  final int score;

  /// `null` on timeout.
  final Duration? responseTime;
  final String explanation;
  final DateTime revealedAt;
  final DateTime nextAt;

  /// Includes this round.
  final List<RoundOutcome> history;

  bool get isLast => index == total - 1;

  /// Time that was left when the round ended (frozen timer value).
  Duration get timeLeft =>
      responseTime == null ? Duration.zero : limit - responseTime!;
}

final class MatchFinished extends MatchState {
  const MatchFinished(this.result, {this.standings});

  /// The local player's own rounds.
  final SoloResult result;

  /// Multiplayer only: everyone's final ranking.
  final List<MatchStanding>? standings;
}
