import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/core/audio/audio_backend.dart';
import 'package:mindrush/core/audio/audio_controller.dart';
import 'package:mindrush/core/audio/sounds.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/events/domain_event.dart';
import 'package:mindrush/features/game/data/repositories/local_report_repository.dart';
import 'package:mindrush/features/game/domain/engine/local_game_engine.dart';
import 'package:mindrush/features/game/domain/entities/game_config.dart';
import 'package:mindrush/features/game/domain/scoring/scoring_strategy.dart';
import 'package:mindrush/features/game/presentation/game_controller.dart';
import 'package:mindrush/features/game/presentation/game_feedback_service.dart';

import '../../features/game/fakes.dart';

void main() {
  late FakeClock clock;
  late EventBus bus;
  late SilentAudioBackend backend;
  late AudioController audio;
  late LocalGameEngine engine;
  late GameController game;

  Future<void> setUpGame(WidgetTester t) async {
    clock = FakeClock(DateTime.utc(2026));
    bus = EventBus();
    backend = SilentAudioBackend();
    audio = AudioController(backend, sound: true.obs, music: false.obs);
    engine = LocalGameEngine(
      questions: FakeQuestionRepository([
        for (var i = 0; i < 3; i++) fakeQuestion(i),
      ]),
      scoring: const StandardScoring(),
      clock: clock,
      events: bus,
      config: const GameConfig(languageCode: 'en', questionCount: 3),
      autoTick: false,
    );
    game = GameController(
      engine: engine,
      reports: LocalReportRepository(),
      clock: clock,
      navigateOnFinish: false,
      audio: audio,
    )..onInit();
    await t.pump();
  }

  /// Advances game time in 100 ms frames, like the real frame timer.
  Future<void> run(WidgetTester t, Duration d) async {
    for (var i = 0; i < d.inMilliseconds ~/ 100; i++) {
      clock.advance(const Duration(milliseconds: 100));
      engine.tick();
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> done(WidgetTester t) async {
    game.onClose();
    await audio.dispose();
    await t.pump();
  }

  testWidgets('3-2-1 beeps, then go when the first question starts', (t) async {
    await setUpGame(t);
    await run(t, const Duration(seconds: 3));
    expect(backend.sfx, [Sfx.countdown, Sfx.countdown, Sfx.countdown, Sfx.go]);
    await done(t);
  });

  testWidgets('ticks in the last 5 seconds of an unanswered question', (
    t,
  ) async {
    await setUpGame(t);
    await run(t, const Duration(seconds: 3)); // countdown
    backend.sfx.clear();
    await run(t, const Duration(seconds: 15)); // runs out
    expect(backend.sfx.where((s) => s == Sfx.tick), hasLength(5));
    await done(t);
  });

  testWidgets('no ticks after answering', (t) async {
    await setUpGame(t);
    await run(t, const Duration(seconds: 3));
    backend.sfx.clear();
    await run(t, const Duration(seconds: 2));
    game.select(1);
    await run(t, const Duration(seconds: 1));
    expect(backend.sfx, isNot(contains(Sfx.tick)));
    await done(t);
  });

  testWidgets('answers play correct, wrong and timeout sounds', (t) async {
    await setUpGame(t);
    final feedback = GameFeedbackService(
      bus,
      hapticsEnabled: () => false,
      audio: audio,
    );
    await run(t, const Duration(seconds: 3));
    backend.sfx.clear();
    game.select(1); // fakeQuestion: index 1 is correct
    expect(backend.sfx.last, Sfx.correct);
    await run(t, const Duration(seconds: 4)); // reveal, next question
    game.select(0);
    expect(backend.sfx.last, Sfx.wrong);
    await run(t, const Duration(seconds: 20));
    expect(backend.sfx, contains(Sfx.timeout));
    unawaited(feedback.dispose());
    await done(t);
  });
}
