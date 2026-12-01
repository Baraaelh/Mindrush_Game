import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/events/domain_event.dart';
import 'package:mindrush/features/game/domain/engine/local_game_engine.dart';
import 'package:mindrush/features/game/domain/entities/game_config.dart';
import 'package:mindrush/features/game/domain/entities/match_state.dart';
import 'package:mindrush/features/game/domain/events/game_events.dart';
import 'package:mindrush/features/game/domain/scoring/scoring_strategy.dart';

import 'fakes.dart';

void main() {
  late FakeClock clock;
  late EventBus bus;

  LocalGameEngine engine({int questions = 3}) => LocalGameEngine(
    questions: FakeQuestionRepository([
      for (var i = 0; i < questions; i++) fakeQuestion(i),
    ]),
    scoring: const StandardScoring(),
    clock: clock,
    events: bus,
    config: const GameConfig(languageCode: 'en', questionCount: 3),
    autoTick: false,
  );

  void advance(LocalGameEngine e, Duration d) {
    clock.advance(d);
    e.tick();
  }

  setUp(() {
    clock = FakeClock(DateTime.utc(2026));
    bus = EventBus();
  });

  test('countdown, then question with server-style deadline', () async {
    final e = engine();
    expect((await e.start()).isOk, isTrue);
    expect(e.current, isA<MatchCountdown>());

    advance(e, const Duration(seconds: 2));
    expect(e.current, isA<MatchCountdown>());

    advance(e, const Duration(seconds: 1));
    final q = e.current as QuestionActive;
    expect(q.index, 0);
    expect(q.total, 3);
    expect(q.deadline.difference(q.startedAt), const Duration(seconds: 15));
  });

  test('correct answer scores with speed bonus and emits an event', () async {
    final e = engine();
    final events = <AnswerResolved>[];
    bus.on<AnswerResolved>().listen(events.add);
    await e.start();
    advance(e, const Duration(seconds: 3));

    clock.advance(const Duration(milliseconds: 7500));
    e.submitAnswer(1);

    final r = e.current as Reveal;
    expect(r.outcome, RoundOutcome.correct);
    expect(r.points, 125);
    expect(r.score, 125);
    expect(r.correctIndex, 1);
    expect(r.selectedIndex, 1);
    expect(r.responseTime, const Duration(milliseconds: 7500));
    expect(events.single.outcome, RoundOutcome.correct);
  });

  test('wrong answer scores 0 and reveals the correct option', () async {
    final e = engine();
    await e.start();
    advance(e, const Duration(seconds: 3));
    e.submitAnswer(3);
    final r = e.current as Reveal;
    expect(r.outcome, RoundOutcome.incorrect);
    expect(r.points, 0);
    expect(r.correctIndex, 1);
  });

  test('second answer and late answers are ignored', () async {
    final e = engine();
    await e.start();
    advance(e, const Duration(seconds: 3));
    e.submitAnswer(3);
    e.submitAnswer(1);
    expect((e.current as Reveal).outcome, RoundOutcome.incorrect);

    // Next question; then let the deadline pass without ticking.
    advance(e, const Duration(seconds: 3));
    expect(e.current, isA<QuestionActive>());
    clock.advance(const Duration(seconds: 15));
    e.submitAnswer(1);
    expect(e.current, isA<QuestionActive>(), reason: 'late answer rejected');
    e.tick();
    expect((e.current as Reveal).outcome, RoundOutcome.timeout);
  });

  test('timeout reveals with no selection', () async {
    final e = engine();
    await e.start();
    advance(e, const Duration(seconds: 3));
    advance(e, const Duration(seconds: 15));
    final r = e.current as Reveal;
    expect(r.outcome, RoundOutcome.timeout);
    expect(r.selectedIndex, isNull);
    expect(r.responseTime, isNull);
  });

  test('full match produces a result with stats', () async {
    final e = engine();
    SoloMatchFinished? finished;
    bus.on<SoloMatchFinished>().listen((ev) => finished = ev);
    await e.start();
    advance(e, const Duration(seconds: 3));

    // Q1 correct after 3 s, Q2 correct after 6 s, Q3 timeout.
    clock.advance(const Duration(seconds: 3));
    e.submitAnswer(1);
    advance(e, const Duration(seconds: 3));
    clock.advance(const Duration(seconds: 6));
    e.submitAnswer(1);
    advance(e, const Duration(seconds: 3));
    advance(e, const Duration(seconds: 15));
    expect((e.current as Reveal).isLast, isTrue);
    advance(e, const Duration(seconds: 3));

    final result = (e.current as MatchFinished).result;
    expect(result.total, 3);
    expect(result.correctCount, 2);
    expect(result.score, 140 + 130);
    expect(result.bestStreak, 2);
    expect(result.averageResponseTime, const Duration(milliseconds: 4500));
    expect(finished?.result.score, result.score);
  });

  test('empty question set fails to start', () async {
    final e = engine(questions: 0);
    final r = await e.start();
    expect(r.failureOrNull, isA<RejectedFailure>());
  });
}
