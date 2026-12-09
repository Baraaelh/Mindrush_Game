import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/audio/audio_controller.dart';
import '../../../core/audio/sounds.dart';
import '../../../core/events/domain_event.dart';
import '../domain/entities/match_state.dart';
import '../domain/events/game_events.dart';

/// Turns game events into sound and haptic feedback (BRD 10.6, domain events
/// + facade). Respects the Sound effects and Haptics settings.
class GameFeedbackService {
  GameFeedbackService(
    EventBus events, {
    required this._hapticsEnabled,
    this._audio,
  }) {
    _sub = events.on<AnswerResolved>().listen(_onAnswer);
  }

  final bool Function() _hapticsEnabled;
  final AudioController? _audio;
  late final StreamSubscription<AnswerResolved> _sub;

  void _onAnswer(AnswerResolved e) {
    _audio?.play(switch (e.outcome) {
      RoundOutcome.correct => Sfx.correct,
      RoundOutcome.incorrect => Sfx.wrong,
      RoundOutcome.timeout => Sfx.timeout,
    });
    if (!_hapticsEnabled()) return;
    unawaited(
      e.outcome == RoundOutcome.correct
          ? HapticFeedback.lightImpact()
          : HapticFeedback.heavyImpact(),
    );
  }

  Future<void> dispose() => _sub.cancel();
}
