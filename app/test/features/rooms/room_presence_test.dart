import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/features/rooms/domain/room.dart';
import 'package:mindrush/features/rooms/presentation/room_session_controller.dart';

import '../../helpers/fake_rooms.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 9, 12);

  RoomMember m(String uid, int joinedSec, {int? seenSec}) => RoomMember(
    uid: uid,
    displayName: uid,
    avatarKey: 'wave',
    joinedAt: t0.add(Duration(seconds: joinedSec)),
    ready: true,
    lastSeen: seenSec == null ? null : t0.add(Duration(seconds: seenSec)),
  );

  group('RoomPresence.toRemove', () {
    final now = t0.add(const Duration(minutes: 3));
    const fresh = 170;

    test('nothing to do while everyone is here', () {
      expect(
        RoomPresence.toRemove(
          members: [
            m('host', 0, seenSec: fresh),
            m('me', 5, seenSec: fresh),
          ],
          hostUid: 'host',
          myUid: 'me',
          now: now,
        ),
        isEmpty,
      );
    });

    test('the earliest active member replaces a silent host', () {
      final members = [
        m('host', 0, seenSec: 10),
        m('me', 5, seenSec: fresh),
        m('later', 9, seenSec: fresh),
      ];
      expect(
        RoomPresence.toRemove(
          members: members,
          hostUid: 'host',
          myUid: 'me',
          now: now,
        ),
        ['host'],
      );
      expect(
        RoomPresence.toRemove(
          members: members,
          hostUid: 'host',
          myUid: 'later',
          now: now,
        ),
        isEmpty,
      );
    });

    test('only the host removes a silent player', () {
      final members = [
        m('host', 0, seenSec: fresh),
        m('me', 5, seenSec: fresh),
        m('gone', 9),
      ];
      expect(
        RoomPresence.toRemove(
          members: members,
          hostUid: 'host',
          myUid: 'host',
          now: now,
        ),
        ['gone'],
      );
      expect(
        RoomPresence.toRemove(
          members: members,
          hostUid: 'host',
          myUid: 'me',
          now: now,
        ),
        isEmpty,
      );
    });

    test('a host missing from the members is replaced too', () {
      expect(
        RoomPresence.toRemove(
          members: [
            m('me', 5, seenSec: fresh),
            m('gone', 9),
          ],
          hostUid: 'host',
          myUid: 'me',
          now: now,
        ),
        ['gone'],
      );
    });
  });

  group('room session', () {
    late FakeClock clock;
    late FakeRoomsRepository rooms;
    late String roomId;

    setUp(() {
      clock = FakeClock(t0);
      rooms = FakeRoomsRepository(clock: clock, myUid: 'me');
      roomId = rooms.seedRoom(code: 'ROOM22');
    });
    tearDown(Get.reset);

    Future<RoomSessionController> open() async {
      final c = Get.put(
        RoomSessionController(
          rooms: rooms,
          roomId: roomId,
          myUid: 'me',
          navigate: false,
          clock: clock,
        ),
      );
      await pumpEventQueue();
      return c;
    }

    Future<void> twoMinutesLater({required List<String> active}) async {
      clock.advance(const Duration(minutes: 2));
      rooms.setLastSeen(roomId, active, clock.now());
      await pumpEventQueue();
    }

    test('sends a heartbeat when it opens', () async {
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'me', 'Me');
      await open();
      expect(rooms.heartbeats, 1);
    });

    test('takes over from a host who went silent', () async {
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'me', 'Me');
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'carol', 'Carol');
      final c = await open();
      expect(c.isHost, isFalse);

      await twoMinutesLater(active: ['me', 'carol']);

      expect(rooms.removed, ['host-bot']);
      expect(rooms.rooms[roomId]!.hostUid, 'me');
      expect(c.isHost, isTrue);
      expect(c.members.map((m) => m.uid), ['me', 'carol']);
    });

    test('leaves the handover to the earliest member', () async {
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'carol', 'Carol');
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'me', 'Me');
      final c = await open();

      await twoMinutesLater(active: ['me', 'carol']);

      expect(rooms.removed, isEmpty);
      expect(c.isHost, isFalse);
    });

    test('keeps a host who is still here', () async {
      clock.advance(const Duration(seconds: 1));
      rooms.botJoin('ROOM22', 'me', 'Me');
      final c = await open();

      await twoMinutesLater(active: ['me', 'host-bot']);

      expect(rooms.removed, isEmpty);
      expect(c.isHost, isFalse);
    });
  });
}
