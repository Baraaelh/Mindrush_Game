import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/events/domain_event.dart';
import '../domain/entities/match_state.dart';
import '../domain/events/game_events.dart';

/// Turns game events into haptic feedback (BRD 10.6, domain events + facade).
/// Sound joins here later; both will respect the user's settings (M3).
class GameFeedbackService {
  GameFeedbackService(EventBus events) {
    _sub = events.on<AnswerResolved>().listen(_onAnswer);
  }

  late final StreamSubscription<AnswerResolved> _sub;

  void _onAnswer(AnswerResolved e) {
    unawaited(
      e.outcome == RoundOutcome.correct
          ? HapticFeedback.lightImpact()
          : HapticFeedback.heavyImpact(),
    );
  }

  Future<void> dispose() => _sub.cancel();
}
