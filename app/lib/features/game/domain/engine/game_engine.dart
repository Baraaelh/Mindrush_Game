import '../../../../core/errors/result.dart';
import '../entities/match_state.dart';

/// Runs one match. Implementations: [LocalGameEngine] (offline practice, no
/// rewards) and, from M4, a server-authoritative remote engine. Controllers
/// only see this interface (BRD 10.6, Strategy).
abstract interface class GameEngine {
  MatchState get current;
  Stream<MatchState> get states;

  /// Loads questions and starts the countdown.
  Future<Result<void>> start();

  /// Answers the active question. Ignored outside [QuestionActive], after the
  /// deadline, or when an answer was already given.
  void submitAnswer(int optionIndex);

  void dispose();
}
