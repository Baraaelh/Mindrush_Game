import '../../../../core/events/domain_event.dart';
import '../entities/match_state.dart';
import '../entities/solo_result.dart';

/// A round ended (answered or timed out).
class AnswerResolved extends DomainEvent {
  const AnswerResolved({required this.outcome, required this.points});
  final RoundOutcome outcome;
  final int points;
}

class SoloMatchFinished extends DomainEvent {
  const SoloMatchFinished(this.result);
  final SoloResult result;
}
