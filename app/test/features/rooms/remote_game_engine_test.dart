import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/events/domain_event.dart';
import 'package:mindrush/features/game/domain/entities/match_state.dart';
import 'package:mindrush/features/game/domain/events/game_events.dart';
import 'package:mindrush/features/rooms/domain/remote_game_engine.dart';
import 'package:mindrush/features/rooms/domain/room.dart';

import '../../helpers/fake_rooms.dart';

void main() {
  late FakeClock clock;
  late FakeRoomsRepository repo;
  late RemoteGameEngine engine;
  late String roomId;
  late EventBus bus;

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// Advances time, ticks, and lets the engine's jittered calls complete.
  Future<void> pass(Duration d) async {
    await settle(); // deliver pending room snapshots first
    clock.advance(d);
    engine.tick();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await settle();
  }

  setUp(() async {
    clock = FakeClock(DateTime.utc(2026));
    bus = EventBus();
    repo = FakeRoomsRepository(clock: clock, myUid: 'me');
    final ref = (await repo.create(
      const RoomSettings(questionCount: 2),
      languageCode: 'en',
    )).valueOrNull!;
    roomId = ref.roomId;
    repo
      ..botJoin(ref.code, 'bob', 'Bob')
      ..botReady(roomId, 'bob');
    engine = RemoteGameEngine(
      rooms: repo,
      clock: clock,
      events: bus,
      roomId: roomId,
      myUid: 'me',
      autoTick: false,
    );
    await engine.start();
    await settle();
  });

  tearDown(() => engine.dispose());

  test('countdown then question, driven by advance requests', () async {
    repo.botStart(roomId, 'me');
    await settle();
    expect(engine.current, isA<MatchCountdown>());

    await pass(const Duration(seconds: 1));
    expect(engine.current, isA<MatchCountdown>(), reason: 'not due yet');

    await pass(const Duration(seconds: 2));
    final q = engine.current as QuestionActive;
    expect(q.index, 0);
    expect(q.total, 2);
    expect(q.playerCount, 2);
    expect(q.selectedIndex, isNull);
  });

  test('answering locks the choice and waits for the others', () async {
    repo.botStart(roomId, 'me');
    await pass(const Duration(seconds: 3));
    clock.advance(const Duration(seconds: 2));
    engine.submitAnswer(1);
    engine.submitAnswer(3); // ignored
    await settle();
    final q = engine.current as QuestionActive;
    expect(q.selectedIndex, 1);
    expect(q.answeredCount, 1);
    expect(repo.submitCalls, 1);
    expect(repo.answers[roomId]![0]!['me']!.correct, isTrue);
  });

  test('reveal shows result, round stats and emits feedback once', () async {
    final events = <AnswerResolved>[];
    bus.on<AnswerResolved>().listen(events.add);
    repo.botStart(roomId, 'me');
    await pass(const Duration(seconds: 3));
    clock.advance(const Duration(seconds: 3));
    engine.submitAnswer(1);
    await settle();
    repo.botAnswer(roomId, 'bob', 2);
    await settle();

    final r = engine.current as Reveal;
    expect(r.outcome, RoundOutcome.correct);
    expect(r.selectedIndex, 1);
    expect(r.correctIndex, 1);
    expect(r.points, 140); // 12 s left of 15
    expect(r.score, 140);
    expect(r.correctCount, 1);
    expect(r.playerCount, 2);
    expect(r.responseTime, const Duration(seconds: 3));
    expect(events, hasLength(1));
  });

  test('nobody answers: deadline passes, round revealed as timeout', () async {
    repo.botStart(roomId, 'me');
    await pass(const Duration(seconds: 3));
    await pass(const Duration(seconds: 15));
    expect(
      engine.current,
      isA<QuestionActive>(),
      reason: 'inside the grace period',
    );
    await pass(const Duration(seconds: 1));
    final r = engine.current as Reveal;
    expect(r.outcome, RoundOutcome.timeout);
    expect(r.selectedIndex, isNull);
  });

  test('offline answer is kept as pending and retried', () async {
    repo.botStart(roomId, 'me');
    await pass(const Duration(seconds: 3));
    repo.nextFailure = const NetworkFailure();
    engine.submitAnswer(1);
    await settle();
    var q = engine.current as QuestionActive;
    expect(q.selectedIndex, 1);
    expect(q.pendingSend, isTrue);

    await pass(const Duration(seconds: 2));
    q = engine.current as QuestionActive;
    expect(q.pendingSend, isFalse);
    expect(repo.submitCalls, 2);
    expect(repo.answers[roomId]![0]!.containsKey('me'), isTrue);
  });

  test('full match ends with standings and own record', () async {
    repo.botStart(roomId, 'me');
    await pass(const Duration(seconds: 3));
    for (var round = 0; round < 2; round++) {
      engine.submitAnswer(1);
      await settle();
      repo.botAnswer(roomId, 'bob', 0);
      await settle();
      await pass(const Duration(seconds: 3));
    }
    final f = engine.current as MatchFinished;
    expect(f.standings!.first.uid, 'me');
    expect(f.result.correctCount, 2);
    expect(f.result.total, 2);
  });

  test('room deleted: roomLost completes', () async {
    var lost = false;
    unawaited(engine.roomLost.then((_) => lost = true));
    repo
      ..botLeave(roomId, 'bob')
      ..botLeave(roomId, 'me');
    await settle();
    expect(lost, isTrue);
  });
}
