import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/events/domain_event.dart';
import '../domain/entities/match_state.dart';
import '../domain/events/game_events.dart';

/// Turns game events into haptic feedback (BRD 10.6, domain events + facade).
/// Sound joins here later. Respects the Haptics setting.
class GameFeedbackService {
  GameFeedbackService(EventBus events, {required this._hapticsEnabled}) {
    _sub = events.on<AnswerResolved>().listen(_onAnswer);
  }

  final bool Function() _hapticsEnabled;
  late final StreamSubscription<AnswerResolved> _sub;

  void _onAnswer(AnswerResolved e) {
    if (!_hapticsEnabled()) return;
    unawaited(
      e.outcome == RoundOutcome.correct
          ? HapticFeedback.lightImpact()
          : HapticFeedback.heavyImpact(),
    );
  }

  Future<void> dispose() => _sub.cancel();
}
