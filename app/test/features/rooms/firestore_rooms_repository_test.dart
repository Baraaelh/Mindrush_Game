import 'dart:io';
import 'dart:math';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/features/game/data/repositories/asset_question_repository.dart';
import 'package:mindrush/features/game/domain/entities/category.dart';
import 'package:mindrush/features/rooms/data/firestore_rooms_repository.dart';
import 'package:mindrush/features/rooms/domain/room.dart';
import 'package:mindrush/features/rooms/domain/room_logic.dart';
import 'package:mindrush/features/rooms/domain/rooms_repository.dart';

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreRoomsRepository repo;
  late AssetQuestionRepository bank;
  var me = 'alice';

  const fast = RoomSettings(
    questionCount: 5,
    category: Category.science,
    maxPlayers: 2,
    questionDuration: Duration(milliseconds: 300),
    revealDuration: Duration(milliseconds: 50),
    countdownDuration: Duration(milliseconds: 50),
  );

  Future<Map<String, dynamic>> room(String id) async =>
      (await db.collection('rooms').doc(id).get()).data()!;

  /// Whoever is [me] waits for the deadline and advances.
  Future<void> advance(String id) async {
    for (var i = 0; i < 40; i++) {
      final r = await room(id);
      final res = (await repo.advance(
        id,
        expectedVersion: r['stateVersion'] as int,
      )).valueOrNull!;
      if (res.advanced) return;
      await Future<void>.delayed(
        res.retryAfter ?? const Duration(milliseconds: 50),
      );
    }
    fail('never advanced');
  }

  Future<int> correctFor(String id) async {
    final r = await room(id);
    final item = PlanItem.fromMap(
      (r['plan'] as List)[r['round'] as int] as Map,
    );
    final q = (await bank.all('en')).firstWhere((q) => q.id == item.id);
    return RoomLogic.correctIndexFor(q, item);
  }

  Future<void> answer(String id, String uid, int option) async {
    me = uid;
    final r = await room(id);
    final res = await repo.submitAnswer(
      roomId: id,
      round: r['round'] as int,
      optionIndex: option,
      clientElapsed: const Duration(milliseconds: 100),
      clientActionId: '$uid-${r['round']}',
    );
    expect(res.isOk, isTrue, reason: '${res.failureOrNull}');
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    bank = AssetQuestionRepository(bundle: _FileBundle(), random: Random(1));
    me = 'alice';
    repo = FirestoreRoomsRepository(
      bank: bank,
      uid: () => me,
      firestore: db,
      random: Random(7),
    );
    await db.collection('users').doc('alice').set({
      'displayName': 'Alice',
      'avatarKey': 'wave',
    });
    await db.collection('users').doc('bob').set({
      'displayName': 'Bob',
      'avatarKey': 'peak',
    });
  });

  Future<RoomRef> lobbyWithBob() async {
    final ref = (await repo.create(fast, languageCode: 'en')).valueOrNull!;
    me = 'bob';
    expect((await repo.join(ref.code.toLowerCase())).isOk, isTrue);
    return ref;
  }

  test('create and join; join errors', () async {
    final ref = await lobbyWithBob();
    final r = await room(ref.roomId);
    expect(r['memberUids'], ['alice', 'bob']);
    expect(r['memberCount'], 2);
    expect(r['phase'], 'lobby');

    me = 'carol';
    expect((await repo.join('ZZZZZZ')).failureOrNull, isA<RejectedFailure>());
    final full = (await repo.join(ref.code)).failureOrNull as RejectedFailure;
    expect(full.code, RoomErrorCodes.full);
    me = 'bob';
    expect(
      (await repo.join(ref.code)).isOk,
      isTrue,
      reason: 'rejoining is harmless',
    );
  });

  test('start rules: host only, everyone ready', () async {
    final ref = await lobbyWithBob();
    me = 'alice';
    expect(
      ((await repo.start(ref.roomId)).failureOrNull as RejectedFailure).code,
      RoomErrorCodes.notReady,
    );
    me = 'bob';
    await repo.setReady(ref.roomId, ready: true);
    expect(
      ((await repo.start(ref.roomId)).failureOrNull as RejectedFailure).code,
      RoomErrorCodes.notHost,
    );
    me = 'alice';
    expect((await repo.start(ref.roomId)).isOk, isTrue);
    final r = await room(ref.roomId);
    expect(r['phase'], 'countdown');
    expect((r['plan'] as List), hasLength(5));
    expect(r['matchNo'], 1);
  });

  test('full match: reveals, scores, standings, rematch', () async {
    final ref = await lobbyWithBob();
    final id = ref.roomId;
    await repo.setReady(id, ready: true);
    me = 'alice';
    await repo.start(id);
    await advance(id);

    for (var round = 0; round < 5; round++) {
      var r = await room(id);
      expect(r['phase'], 'question');
      expect(r['round'], round);
      expect((r['question'] as Map)['category'], 'science');
      expect((r['question'] as Map).containsKey('correctIndex'), isFalse);
      final correct = await correctFor(id);
      await answer(id, 'alice', correct);
      r = await room(id);
      expect(r['phase'], 'question', reason: 'waits for Bob');
      expect(r['answeredCount'], 1);
      await answer(id, 'bob', round.isEven ? correct : (correct + 1) % 4);
      r = await room(id);
      expect(r['phase'], 'reveal');
      final results = (r['reveal'] as Map)['results'] as Map;
      expect((results['alice'] as Map)['correct'], isTrue);
      expect((results['bob'] as Map)['correct'], round.isEven);
      me = 'alice';
      await advance(id);
    }

    final r = await room(id);
    expect(r['phase'], 'finished');
    final standings = r['standings'] as List;
    expect((standings.first as Map)['uid'], 'alice');
    expect((standings.first as Map)['correctCount'], 5);
    expect((standings.last as Map)['correctCount'], 3);

    me = 'bob';
    expect(
      ((await repo.rematch(id)).failureOrNull as RejectedFailure).code,
      RoomErrorCodes.notHost,
    );
    me = 'alice';
    expect((await repo.rematch(id)).isOk, isTrue);
    expect((await room(id))['phase'], 'lobby');
  });

  test('timeouts, duplicate and late answers', () async {
    final ref = await lobbyWithBob();
    final id = ref.roomId;
    await repo.setReady(id, ready: true);
    me = 'alice';
    await repo.start(id);
    await advance(id);

    final early = (await repo.advance(
      id,
      expectedVersion: (await room(id))['stateVersion'] as int,
    )).valueOrNull!;
    expect(early.advanced, isFalse);
    expect(early.retryAfter, isNotNull);

    await answer(id, 'alice', 0);
    await answer(id, 'alice', 1); // retry: ignored
    expect((await room(id))['answeredCount'], 1);

    me = 'bob';
    await advance(id); // Bob never answers; deadline + grace passes
    final r = await room(id);
    expect(r['phase'], 'reveal');
    final bob = ((r['reveal'] as Map)['results'] as Map)['bob'] as Map;
    expect(bob, {'optionIndex': null, 'correct': false, 'points': 0});

    final late = await repo.submitAnswer(
      roomId: id,
      round: 0,
      optionIndex: 0,
      clientElapsed: Duration.zero,
      clientActionId: 'late',
    );
    expect(
      (late.failureOrNull as RejectedFailure).code,
      RoomErrorCodes.lateSubmission,
    );
  });

  test('leaving: host passes on; last one deletes the room', () async {
    final ref = await lobbyWithBob();
    me = 'alice';
    await repo.leave(ref.roomId);
    final r = await room(ref.roomId);
    expect(r['hostUid'], 'bob');
    expect(r['memberUids'], ['bob']);
    me = 'bob';
    await repo.leave(ref.roomId);
    expect(
      (await db.collection('rooms').doc(ref.roomId).get()).exists,
      isFalse,
    );
    expect(
      (await db.collection('roomCodes').doc(ref.code).get()).exists,
      isFalse,
    );
  });

  test('presence: heartbeat, and a silent host is replaced', () async {
    final ref = await lobbyWithBob();
    final aliceDoc = db.doc('rooms/${ref.roomId}/members/alice');
    expect((await repo.heartbeat(ref.roomId)).isOk, isTrue);
    expect(
      (await db.doc('rooms/${ref.roomId}/members/bob').get())['lastSeen'],
      isNotNull,
    );

    // Alice is still here: nothing happens.
    expect((await repo.removeStale(ref.roomId, ['alice'])).isOk, isTrue);
    expect((await room(ref.roomId))['hostUid'], 'alice');

    // Alice went silent two minutes ago: Bob takes over.
    final old = DateTime.now().toUtc().subtract(const Duration(minutes: 2));
    await aliceDoc.update({'lastSeen': old, 'joinedAt': old});
    expect((await repo.removeStale(ref.roomId, ['alice'])).isOk, isTrue);
    final r = await room(ref.roomId);
    expect(r['hostUid'], 'bob');
    expect(r['memberUids'], ['bob']);
    expect(r['memberCount'], 1);
    expect((await aliceDoc.get()).exists, isFalse);
  });

  test('response time is clamped against server time', () {
    expect(
      RoomLogic.responseMs(
        clientElapsedMs: 3000,
        serverElapsedMs: 4000,
        limitMs: 15000,
      ),
      3000,
    );
    expect(
      RoomLogic.responseMs(
        clientElapsedMs: 0,
        serverElapsedMs: 10000,
        limitMs: 15000,
      ),
      8500,
    );
    expect(
      RoomLogic.responseMs(
        clientElapsedMs: 99999,
        serverElapsedMs: null,
        limitMs: 15000,
      ),
      15000,
    );
  });
}
