import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/game/presentation/game_page.dart';
import 'package:mindrush/features/home/presentation/home_page.dart';
import 'package:mindrush/features/rooms/domain/room.dart';
import 'package:mindrush/features/rooms/presentation/lobby_page.dart';
import 'package:mindrush/features/rooms/presentation/match_results_page.dart';
import 'package:mindrush/features/rooms/presentation/room_session_controller.dart';

import '../../helpers/fake_rooms.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeClock clock;
  late FakeRoomsRepository rooms;

  setUp(() {
    clock = FakeClock(DateTime.utc(2026));
    rooms = FakeRoomsRepository(
      clock: clock,
      myUid: signedInGuest.uid,
      myName: 'Me',
    );
  });
  tearDown(Get.reset);

  Future<void> launch(WidgetTester t) async {
    t.view.physicalSize = const Size(390 * 3, 900 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MindRushApp(
        settings: AppSettingsController(),
        services: fakeServices(
          auth: FakeAuthRepository(signedIn: signedInGuest),
          clock: clock,
          rooms: rooms,
        ),
      ),
    );
    await step(t, const Duration(milliseconds: 600));
  }

  testWidgets('host: create, invite, play a match, see results, rematch', (
    t,
  ) async {
    await launch(t);
    expect(find.byType(HomePage), findsOneWidget);

    await t.tap(find.text('Private Room'));
    await step(t);
    await t.tap(find.text('Create Room'));
    await step(t);

    await t.tap(find.text('5'));
    await t.pump();
    await t.tap(find.text('Create room').last);
    await step(t);
    expect(find.text('Invite your friends'), findsOneWidget);
    final roomId = rooms.rooms.keys.single;
    final code = rooms.rooms[roomId]!.code;
    expect(rooms.rooms[roomId]!.settings.questionCount, 5);

    await t.tap(find.text('Go to lobby'));
    await step(t);
    expect(find.byType(LobbyPage), findsOneWidget);
    expect(find.text(code), findsOneWidget);
    expect(find.text('Invite at least one friend to start'), findsOneWidget);

    rooms.botJoin(code, 'bob', 'Bob');
    await step(t);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Waiting for 1 player to get ready'), findsOneWidget);

    rooms.botReady(roomId, 'bob');
    await step(t);
    expect(find.text('Everyone\'s ready · 2/6'), findsOneWidget);

    await t.tap(find.text('Start match'));
    await step(t);
    expect(find.byType(GamePage), findsOneWidget);
    expect(find.text('Get ready'), findsOneWidget);

    await advance(t, clock, const Duration(seconds: 3));
    expect(find.text('Room question 1'), findsOneWidget);

    // Answer; Bob hasn't yet: locked and waiting.
    await t.tap(find.text('B0'));
    await step(t);
    expect(find.text('Answer locked'), findsOneWidget);
    expect(find.textContaining('1 of 2 answered'), findsOneWidget);

    rooms.botAnswer(roomId, 'bob', 3);
    await step(t);
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('1 of 2 got it right'), findsOneWidget);

    // Remaining rounds: nobody answers, deadlines pass.
    for (var round = 1; round < 5; round++) {
      await advance(t, clock, const Duration(seconds: 3));
      expect(find.text('Room question ${round + 1}'), findsOneWidget);
      await advance(t, clock, const Duration(seconds: 16));
      expect(find.text("Time's up"), findsOneWidget);
    }
    await advance(t, clock, const Duration(seconds: 3));
    expect(find.byType(MatchResultsPage), findsOneWidget);
    expect(find.text('Match Results'), findsOneWidget);
    expect(find.text('1st of 2'), findsOneWidget);

    await t.tap(find.text('Rematch'));
    await step(t);
    expect(find.byType(LobbyPage), findsOneWidget);
    expect(rooms.rooms[roomId]!.phase, RoomPhase.lobby);
    // Closing the session stops its presence heartbeat.
    await Get.delete<RoomSessionController>(force: true);
  });

  testWidgets('guest: join errors, then join, ready, and leave', (t) async {
    final roomId = rooms.seedRoom(code: 'ABCD23', maxPlayers: 2);
    await launch(t);
    await t.tap(find.text('Private Room'));
    await step(t);
    await t.tap(find.text('Join Room'));
    await step(t);

    await t.enterText(find.byType(TextField), 'zzzz99');
    await t.pump();
    await t.tap(find.text('Join room').last);
    await step(t);
    expect(find.text('No room found with this code'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'abcd23');
    await t.pump();
    await t.tap(find.text('Join room').last);
    await step(t);
    expect(find.byType(LobbyPage), findsOneWidget);
    expect(find.text('Rania'), findsOneWidget);
    expect(
      find.text('The match starts when the host taps Start'),
      findsOneWidget,
    );

    await t.tap(find.text("I'm ready"));
    await step(t);
    expect(rooms.members[roomId]![signedInGuest.uid]!.ready, isTrue);
    expect(find.text('Waiting for Rania to start…'), findsOneWidget);

    await t.tap(find.text('Leave room'));
    await step(t);
    expect(find.byType(HomePage), findsOneWidget);
    expect(rooms.members[roomId]!.containsKey(signedInGuest.uid), isFalse);
    await step(t, const Duration(seconds: 1)); // session disposal timer
  });

  testWidgets('full room shows its error', (t) async {
    final roomId = rooms.seedRoom(code: 'FXQQ22', maxPlayers: 2);
    rooms.botJoin('FXQQ22', 'x', 'X');
    expect(rooms.members[roomId], hasLength(2));
    await launch(t);
    await t.tap(find.text('Private Room'));
    await step(t);
    await t.tap(find.text('Join Room'));
    await step(t);
    await t.enterText(find.byType(TextField), 'FXQQ22');
    await t.pump();
    await t.tap(find.text('Join room').last);
    await step(t);
    expect(find.text('This room is full'), findsOneWidget);
  });
}

Future<void> step(
  WidgetTester t, [
  Duration d = const Duration(milliseconds: 500),
]) async {
  for (
    var left = d;
    left > Duration.zero;
    left -= const Duration(milliseconds: 100)
  ) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Moves the fake clock and the test's fake timers forward together.
Future<void> advance(WidgetTester t, FakeClock clock, Duration d) async {
  const s = Duration(milliseconds: 100);
  for (var left = d; left > Duration.zero; left -= s) {
    clock.advance(s);
    await t.pump(s);
  }
  // Let jittered advance requests and their snapshots land.
  await step(t, const Duration(milliseconds: 400));
}
