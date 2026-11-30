import 'dart:async';

import '../../../../core/clock/clock.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/events/domain_event.dart';
import '../entities/game_config.dart';
import '../entities/match_state.dart';
import '../entities/question.dart';
import '../entities/solo_result.dart';
import '../events/game_events.dart';
import '../repositories/question_repository.dart';
import '../scoring/scoring_strategy.dart';
import 'game_engine.dart';

/// Offline solo engine. Holds the answer keys locally, so it is only used
/// for modes that grant no XP, coins or leaderboard score (BRD 10.6).
///
/// Phase changes are driven by [tick], which compares the [Clock] with the
/// current deadline. In the app a periodic timer calls it; tests call it
/// directly after advancing a FakeClock.
class LocalGameEngine implements GameEngine {
  LocalGameEngine({
    required this._questions,
    required this._scoring,
    required this._clock,
    required this._events,
    required this.config,
    this.autoTick = true,
    this.tickInterval = const Duration(milliseconds: 100),
  });

  final QuestionRepository _questions;
  final ScoringStrategy _scoring;
  final Clock _clock;
  final EventBus _events;
  final GameConfig config;
  final bool autoTick;
  final Duration tickInterval;

  final _controller = StreamController<MatchState>.broadcast();
  MatchState _state = const MatchLoading();
  List<Question> _round = const [];
  final List<AnswerRecord> _records = [];
  Timer? _timer;
  bool _disposed = false;

  @override
  MatchState get current => _state;

  @override
  Stream<MatchState> get states => _controller.stream;

  @override
  Future<Result<void>> start() async {
    final result = await _questions.fetch(
      languageCode: config.languageCode,
      count: config.questionCount,
      category: config.category,
      difficulty: config.difficulty,
    );
    if (_disposed) return const Ok(null);
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value) when value.isEmpty:
        return const Err(RejectedFailure('no-questions'));
      case Ok(:final value):
        _round = value;
    }
    _records.clear();
    _emit(
      MatchCountdown(
        config: config,
        total: _round.length,
        endsAt: _clock.now().add(config.countdownDuration),
      ),
    );
    if (autoTick) {
      _timer = Timer.periodic(tickInterval, (_) => tick());
    }
    return const Ok(null);
  }

  /// Applies any time-based transition that is due.
  void tick() {
    if (_disposed) return;
    final now = _clock.now();
    switch (_state) {
      case MatchCountdown(:final endsAt) when !now.isBefore(endsAt):
        _beginQuestion(0);
      case final QuestionActive s when !now.isBefore(s.deadline):
        _resolve(s, selected: null, at: s.deadline);
      case final Reveal s when !now.isBefore(s.nextAt):
        s.isLast ? _finish() : _beginQuestion(s.index + 1);
      default:
        break;
    }
  }

  @override
  void submitAnswer(int optionIndex) {
    final s = _state;
    if (s is! QuestionActive) return;
    if (optionIndex < 0 || optionIndex >= s.question.options.length) return;
    final now = _clock.now();
    if (!now.isBefore(s.deadline)) return;
    _resolve(s, selected: optionIndex, at: now);
  }

  void _beginQuestion(int index) {
    final startedAt = _clock.now();
    _emit(
      QuestionActive(
        index: index,
        total: _round.length,
        question: _round[index].public,
        startedAt: startedAt,
        deadline: startedAt.add(config.questionDuration),
        score: _score,
        history: _history,
      ),
    );
  }

  void _resolve(
    QuestionActive s, {
    required int? selected,
    required DateTime at,
  }) {
    final question = _round[s.index];
    final elapsed = at.difference(s.startedAt);
    final outcome = selected == null
        ? RoundOutcome.timeout
        : selected == question.correctIndex
        ? RoundOutcome.correct
        : RoundOutcome.incorrect;
    final points = _scoring.pointsFor(
      correct: outcome == RoundOutcome.correct,
      elapsed: elapsed,
      limit: s.limit,
    );
    _records.add(
      AnswerRecord(
        questionId: question.id,
        outcome: outcome,
        points: points,
        responseTime: selected == null ? null : elapsed,
      ),
    );
    final now = _clock.now();
    _emit(
      Reveal(
        index: s.index,
        total: s.total,
        question: s.question,
        correctIndex: question.correctIndex,
        selectedIndex: selected,
        outcome: outcome,
        points: points,
        score: _score,
        responseTime: selected == null ? null : elapsed,
        explanation: question.explanation,
        revealedAt: now,
        nextAt: now.add(config.revealDuration),
        history: _history,
        limit: s.limit,
      ),
    );
    _events.emit(AnswerResolved(outcome: outcome, points: points));
  }

  void _finish() {
    _timer?.cancel();
    final result = SoloResult(config: config, records: _records);
    _emit(MatchFinished(result));
    _events.emit(SoloMatchFinished(result));
  }

  int get _score => _records.fold(0, (sum, r) => sum + r.points);

  List<RoundOutcome> get _history =>
      List.unmodifiable([for (final r in _records) r.outcome]);

  void _emit(MatchState s) {
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_controller.close());
  }
}
