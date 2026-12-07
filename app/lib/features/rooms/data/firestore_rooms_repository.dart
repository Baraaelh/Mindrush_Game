import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/clock/clock.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../game/domain/entities/category.dart';
import '../../game/domain/entities/question.dart';
import '../../game/domain/repositories/question_repository.dart';
import '../domain/room.dart';
import '../domain/room_logic.dart';
import '../domain/rooms_repository.dart';
import 'firebase_rooms_repository.dart';

/// Rooms on Cloud Firestore alone (works on the free Spark plan, no Cloud
/// Functions). Every change is a client transaction guarded by
/// `stateVersion`; deadlines use server timestamps, and firestore.rules
/// rejects answers after the deadline using the server's clock.
///
/// Any member can move the match on once a deadline passes, so a match never
/// depends on one device. Every device has the question bank, so the device
/// that reveals a round computes results from it.
class FirestoreRoomsRepository implements RoomsRepository {
  FirestoreRoomsRepository({
    required this._bank,
    required this._uid,
    FirebaseFirestore? firestore,
    Clock? clock,
    this.sync,
    Random? random,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _clock = clock ?? const SystemClock(),
       _random = random ?? Random.secure();

  final QuestionBank _bank;

  /// Current user's uid (read at call time: the user can change).
  final String? Function() _uid;
  final FirebaseFirestore _db;
  final Clock _clock;
  final ServerSyncedClock? sync;
  final Random _random;

  static const roomTtl = Duration(hours: 2);

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection('rooms');
  DocumentReference<Map<String, dynamic>> _room(String id) => _rooms.doc(id);
  DocumentReference<Map<String, dynamic>> _member(String roomId, String uid) =>
      _room(roomId).collection('members').doc(uid);
  DocumentReference<Map<String, dynamic>> _answer(
    String roomId,
    int matchNo,
    int round,
    String uid,
  ) => _room(roomId).collection('answers').doc('${matchNo}_${round}_$uid');
  DocumentReference<Map<String, dynamic>> _code(String code) =>
      _db.collection('roomCodes').doc(code);

  /// Server-corrected now.
  DateTime get _now => (sync ?? _clock).now();

  static Never _reject(String code) => throw _Rejection(code);

  Future<Result<T>> _run<T>(Future<T> Function(String uid) action) async {
    final uid = _uid();
    if (uid == null) return const Err(UnauthenticatedFailure());
    try {
      return Ok(await action(uid));
    } on _Rejection catch (e) {
      return Err(RejectedFailure(e.code));
    } on FirebaseException catch (e, st) {
      return switch (e.code) {
        'unavailable' || 'deadline-exceeded' => const Err(NetworkFailure()),
        'permission-denied' => const Err(RejectedFailure('permission-denied')),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }
  }

  Future<Map<String, Object>> _profile(String uid) async {
    try {
      final d =
          (await _db.collection('users').doc(uid).get()).data() ?? const {};
      return {
        'displayName': d['displayName'] is String
            ? d['displayName'] as String
            : 'Player',
        'avatarKey': d['avatarKey'] is String
            ? d['avatarKey'] as String
            : 'slash',
      };
    } on Object {
      return {'displayName': 'Player', 'avatarKey': 'slash'};
    }
  }

  Map<String, Object> _newMember(
    String uid,
    Map<String, Object> profile, {
    required bool ready,
  }) => {
    'uid': uid,
    ...profile,
    'joinedAt': FieldValue.serverTimestamp(),
    'lastSeen': FieldValue.serverTimestamp(),
    'ready': ready,
    'score': 0,
    'correctCount': 0,
    'totalResponseMs': 0,
    'answeredRound': -1,
  };

  /// Aligns the synced clock with the server: our member's `joinedAt` is the
  /// server time of a commit that happened between [sentAt] and [doneAt].
  Future<void> _syncClock(
    String roomId,
    String uid,
    DateTime sentAt,
    DateTime doneAt,
  ) async {
    final s = sync;
    if (s == null) return;
    try {
      final snap = await _member(
        roomId,
        uid,
      ).get(const GetOptions(source: Source.server));
      final joined = snap.data()?['joinedAt'];
      if (joined is Timestamp) {
        s.addSample(
          sentAt: sentAt,
          receivedAt: doneAt,
          serverTime: joined.toDate().toUtc(),
        );
      }
    } on Object {
      // Best effort; countdowns still work with the device clock.
    }
  }

  // ------------------------------------------------------------- lobby

  @override
  Future<Result<RoomRef>> create(
    RoomSettings s, {
    required String languageCode,
  }) => _run((uid) async {
    final profile = await _profile(uid);
    final ref = _rooms.doc();
    for (var attempt = 0; attempt < 8; attempt++) {
      final code = RoomLogic.code(_random);
      final sentAt = _clock.now();
      final ok = await _db.runTransaction<bool>((tx) async {
        if ((await tx.get(_code(code))).exists) return false;
        tx
          ..set(_code(code), {
            'roomId': ref.id,
            'createdAt': FieldValue.serverTimestamp(),
          })
          ..set(ref, {
            'code': code,
            'hostUid': uid,
            'phase': 'lobby',
            'stateVersion': 1,
            'languageCode': languageCode,
            'settings': {
              'questionCount': s.questionCount,
              'category': s.category?.key,
              'maxPlayers': s.maxPlayers,
              'questionDurationMs': s.questionDuration.inMilliseconds,
              'revealMs': s.revealDuration.inMilliseconds,
              'countdownMs': s.countdownDuration.inMilliseconds,
            },
            'memberCount': 1,
            'memberUids': [uid],
            'createdAt': FieldValue.serverTimestamp(),
            'matchNo': 0,
            'round': -1,
            'roundCount': s.questionCount,
            'answeredCount': 0,
          })
          ..set(_member(ref.id, uid), _newMember(uid, profile, ready: true));
        return true;
      });
      if (ok) {
        unawaited(_syncClock(ref.id, uid, sentAt, _clock.now()));
        return RoomRef(roomId: ref.id, code: code);
      }
    }
    throw StateError('Could not allocate a room code');
  });

  @override
  Future<Result<RoomRef>> join(String rawCode) => _run((uid) async {
    final code = rawCode.trim().toUpperCase();
    final codeSnap = await _code(code).get();
    if (!codeSnap.exists) _reject(RoomErrorCodes.notFound);
    final roomId = codeSnap.data()!['roomId'] as String;
    final profile = await _profile(uid);
    final sentAt = _clock.now();
    await _db.runTransaction<void>((tx) async {
      final roomSnap = await tx.get(_room(roomId));
      final me = await tx.get(_member(roomId, uid));
      final r = roomSnap.data();
      if (r == null) _reject(RoomErrorCodes.notFound);
      final created = r['createdAt'];
      if (created is Timestamp &&
          created.toDate().add(roomTtl).isBefore(_now)) {
        _reject(RoomErrorCodes.expired);
      }
      if (me.exists) return; // already in
      if (r['phase'] != 'lobby') _reject(RoomErrorCodes.alreadyStarted);
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      final max = (r['settings'] as Map)['maxPlayers'] as int;
      if (uids.length >= max) _reject(RoomErrorCodes.full);
      tx
        ..set(_member(roomId, uid), _newMember(uid, profile, ready: false))
        ..update(_room(roomId), {
          'memberUids': [...uids, uid],
          'memberCount': uids.length + 1,
          'stateVersion': (r['stateVersion'] as int) + 1,
        });
    });
    unawaited(_syncClock(roomId, uid, sentAt, _clock.now()));
    return RoomRef(roomId: roomId, code: code);
  });

  @override
  Future<Result<void>> setReady(String roomId, {required bool ready}) =>
      _run((uid) => _member(roomId, uid).update({'ready': ready}));

  @override
  Future<Result<void>> start(String roomId) => _run((uid) async {
    // Read outside the transaction: the bank is local and immutable.
    final pre = (await _room(roomId).get()).data();
    if (pre == null) _reject(RoomErrorCodes.notFound);
    final bank = await _bank.all(pre['languageCode'] as String? ?? 'en');
    await _db.runTransaction<void>((tx) async {
      final r = (await tx.get(_room(roomId))).data();
      if (r == null) _reject(RoomErrorCodes.notFound);
      if (r['hostUid'] != uid) _reject(RoomErrorCodes.notHost);
      if (r['phase'] != 'lobby') _reject('wrong-phase');
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      if (uids.length < RoomSettings.minPlayers) {
        _reject(RoomErrorCodes.tooFewPlayers);
      }
      final members = [
        for (final u in uids)
          (await tx.get(_member(roomId, u))).data() ?? const {},
      ];
      if (members.any((m) => m['uid'] != uid && m['ready'] != true)) {
        _reject(RoomErrorCodes.notReady);
      }
      final settings = r['settings'] as Map;
      final plan = RoomLogic.makePlan(
        bank,
        settings['questionCount'] as int,
        _category(settings['category']),
        _random,
      );
      if (plan.isEmpty) _reject('no-questions');
      for (final u in uids) {
        tx.update(_member(roomId, u), {
          'score': 0,
          'correctCount': 0,
          'totalResponseMs': 0,
          'answeredRound': -1,
        });
      }
      tx.update(_room(roomId), {
        'phase': 'countdown',
        'stateVersion': (r['stateVersion'] as int) + 1,
        'phaseStartedAt': FieldValue.serverTimestamp(),
        'matchNo': (r['matchNo'] as int? ?? 0) + 1,
        'plan': [for (final p in plan) p.toMap()],
        'round': -1,
        'roundCount': plan.length,
        'answeredCount': 0,
        'question': null,
        'reveal': null,
        'standings': null,
      });
    });
  });

  static Category? _category(Object? key) =>
      key is String ? Category.fromKey(key) : null;

  // ------------------------------------------------------------- match

  @override
  Future<Result<void>> submitAnswer({
    required String roomId,
    required int round,
    required int optionIndex,
    required Duration clientElapsed,
    required String clientActionId,
  }) => _run((uid) async {
    final pre = (await _room(roomId).get()).data();
    if (pre == null) _reject(RoomErrorCodes.notFound);
    final bank = await _bankMap(pre);
    await _db.runTransaction<void>((tx) async {
      final roomSnap = await tx.get(_room(roomId));
      final r = roomSnap.data();
      if (r == null) _reject(RoomErrorCodes.notFound);
      final matchNo = r['matchNo'] as int? ?? 0;
      final mine = await tx.get(_answer(roomId, matchNo, round, uid));
      if (mine.exists) return; // retry of an accepted answer
      if (r['phase'] != 'question' || r['round'] != round) {
        _reject(RoomErrorCodes.lateSubmission);
      }
      final deadline = _deadline(r);
      if (deadline != null &&
          _now.isAfter(deadline.add(RoomLogic.acceptGrace))) {
        _reject(RoomErrorCodes.lateSubmission);
      }
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      // Reads for a possible immediate reveal must come before writes.
      final others = <String, Map<String, dynamic>?>{
        for (final u in uids)
          if (u != uid)
            u: (await tx.get(_answer(roomId, matchNo, round, u))).data(),
      };
      final members = {
        for (final u in uids)
          u: (await tx.get(_member(roomId, u))).data() ?? const {},
      };

      final answer = <String, Object>{
        'uid': uid,
        'matchNo': matchNo,
        'round': round,
        'optionIndex': optionIndex,
        'clientElapsedMs': clientElapsed.inMilliseconds,
        'clientActionId': clientActionId,
        'submittedAt': FieldValue.serverTimestamp(),
      };
      tx.set(_answer(roomId, matchNo, round, uid), answer);
      final answered = others.values.where((a) => a != null).length + 1;
      if (answered >= uids.length) {
        _writeReveal(tx, roomId, r, bank, members, {...others, uid: answer});
      } else {
        tx.update(_room(roomId), {
          'answeredCount': answered,
          'stateVersion': (r['stateVersion'] as int) + 1,
        });
      }
      tx.update(_member(roomId, uid), {'answeredRound': round});
    });
  });

  @override
  Future<Result<AdvanceResult>> advance(
    String roomId, {
    required int expectedVersion,
  }) => _run((uid) async {
    final pre = (await _room(roomId).get()).data();
    if (pre == null) _reject(RoomErrorCodes.notFound);
    final bank = await _bankMap(pre);
    return _db.runTransaction<AdvanceResult>((tx) async {
      final r = (await tx.get(_room(roomId))).data();
      if (r == null) _reject(RoomErrorCodes.notFound);
      if (r['stateVersion'] != expectedVersion) {
        return const AdvanceResult(advanced: false);
      }
      final dueAt = _dueAt(r);
      if (dueAt == null) return const AdvanceResult(advanced: false);
      final now = _now;
      if (now.isBefore(dueAt)) {
        return AdvanceResult(
          advanced: false,
          retryAfter: dueAt.difference(now),
        );
      }
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      final matchNo = r['matchNo'] as int? ?? 0;
      final round = r['round'] as int? ?? -1;
      final phase = r['phase'];
      final members = {
        for (final u in uids)
          u: (await tx.get(_member(roomId, u))).data() ?? const {},
      };
      if (phase == 'question') {
        final answers = {
          for (final u in uids)
            u: (await tx.get(_answer(roomId, matchNo, round, u))).data(),
        };
        _writeReveal(tx, roomId, r, bank, members, answers);
      } else if (phase == 'countdown' ||
          (phase == 'reveal' && round + 1 < (r['roundCount'] as int))) {
        _writeQuestion(
          tx,
          roomId,
          r,
          bank,
          phase == 'countdown' ? 0 : round + 1,
        );
      } else if (phase == 'reveal') {
        _writeFinish(tx, roomId, r, members);
      }
      return const AdvanceResult(advanced: true);
    });
  });

  void _writeQuestion(
    Transaction tx,
    String roomId,
    Map<String, dynamic> r,
    Map<String, Question> bank,
    int index,
  ) {
    final item = PlanItem.fromMap((r['plan'] as List)[index] as Map);
    final q = bank[item.id]!;
    final pub = RoomLogic.publicFor(q, item);
    tx.update(_room(roomId), {
      'phase': 'question',
      'stateVersion': (r['stateVersion'] as int) + 1,
      'round': index,
      'question': {
        'id': pub.id,
        'prompt': pub.prompt,
        'options': pub.options,
        'category': pub.category.key,
        'difficulty': pub.difficulty.key,
      },
      'questionStartedAt': FieldValue.serverTimestamp(),
      'answeredCount': 0,
      'reveal': null,
    });
  }

  void _writeReveal(
    Transaction tx,
    String roomId,
    Map<String, dynamic> r,
    Map<String, Question> bank,
    Map<String, Map<String, dynamic>> members,
    Map<String, Map<String, dynamic>?> answers,
  ) {
    final round = r['round'] as int;
    final item = PlanItem.fromMap((r['plan'] as List)[round] as Map);
    final q = bank[item.id]!;
    final correctIndex = RoomLogic.correctIndexFor(q, item);
    final limit = (r['settings'] as Map)['questionDurationMs'] as int;
    final started = r['questionStartedAt'];
    final results = <String, Object>{};
    var correctCount = 0;
    for (final MapEntry(key: uid, value: m) in members.entries) {
      final a = answers[uid];
      final option = a?['optionIndex'] as int?;
      final correct = option == correctIndex;
      final submitted = a?['submittedAt'];
      final serverElapsed = started is Timestamp && submitted is Timestamp
          ? submitted.toDate().difference(started.toDate()).inMilliseconds
          : null;
      final ms = a == null
          ? limit
          : RoomLogic.responseMs(
              clientElapsedMs: (a['clientElapsedMs'] as num?)?.toInt() ?? limit,
              serverElapsedMs: serverElapsed,
              limitMs: limit,
            );
      final pts = a == null
          ? 0
          : RoomLogic.points(correct: correct, responseMs: ms, limitMs: limit);
      if (a != null && correct) correctCount++;
      results[uid] = {
        'optionIndex': option,
        'correct': a != null && correct,
        'points': pts,
      };
      tx.update(_member(roomId, uid), {
        'score': (m['score'] as int? ?? 0) + pts,
        'correctCount':
            (m['correctCount'] as int? ?? 0) + (a != null && correct ? 1 : 0),
        'totalResponseMs': (m['totalResponseMs'] as int? ?? 0) + ms,
      });
    }
    tx.update(_room(roomId), {
      'phase': 'reveal',
      'stateVersion': (r['stateVersion'] as int) + 1,
      'phaseStartedAt': FieldValue.serverTimestamp(),
      'reveal': {
        'correctIndex': correctIndex,
        'explanation': q.explanation,
        'correctCount': correctCount,
        'results': results,
      },
    });
  }

  void _writeFinish(
    Transaction tx,
    String roomId,
    Map<String, dynamic> r,
    Map<String, Map<String, dynamic>> members,
  ) {
    final standings = RoomLogic.rank([
      for (final m in members.values)
        RankInput(
          uid: m['uid'] as String? ?? '',
          displayName: m['displayName'] as String? ?? 'Player',
          avatarKey: m['avatarKey'] as String? ?? 'slash',
          score: m['score'] as int? ?? 0,
          correctCount: m['correctCount'] as int? ?? 0,
          totalResponseMs: m['totalResponseMs'] as int? ?? 0,
          joinedAtMs: _ms(m['joinedAt']) ?? 0,
        ),
    ]);
    tx.update(_room(roomId), {
      'phase': 'finished',
      'stateVersion': (r['stateVersion'] as int) + 1,
      'question': null,
      'standings': [
        for (final s in standings)
          {
            'uid': s.uid,
            'displayName': s.displayName,
            'avatarKey': s.avatarKey,
            'score': s.score,
            'correctCount': s.correctCount,
            'rank': s.rank,
          },
      ],
    });
  }

  // ------------------------------------------------------------- leave/rematch

  @override
  Future<Result<void>> leave(String roomId) => _run((uid) async {
    await _db.runTransaction<void>((tx) async {
      final r = (await tx.get(_room(roomId))).data();
      if (r == null) return;
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      if (!uids.contains(uid)) return;
      final rest = uids.where((u) => u != uid).toList();
      final members = {
        for (final u in rest)
          u: (await tx.get(_member(roomId, u))).data() ?? const {},
      };
      tx.delete(_member(roomId, uid));
      if (rest.isEmpty) {
        tx
          ..delete(_room(roomId))
          ..delete(_code(r['code'] as String));
        return;
      }
      final update = <String, Object?>{
        'memberUids': rest,
        'memberCount': rest.length,
        'stateVersion': (r['stateVersion'] as int) + 1,
      };
      if (r['hostUid'] == uid) {
        final next = rest.toList()
          ..sort(
            (a, b) => (_ms(members[a]?['joinedAt']) ?? 0).compareTo(
              _ms(members[b]?['joinedAt']) ?? 0,
            ),
          );
        update['hostUid'] = next.first;
      }
      tx.update(_room(roomId), update);
    });
  });

  @override
  Future<Result<void>> heartbeat(String roomId) => _run(
    (uid) =>
        _member(roomId, uid).update({'lastSeen': FieldValue.serverTimestamp()}),
  );

  /// One transaction: drops [uids] from the room and deletes their member
  /// docs; takes over as host if the host is among them. The rules accept
  /// it only for members silent longer than [RoomPresence.staleAfter].
  @override
  Future<Result<void>> removeStale(String roomId, List<String> uids) =>
      _run((uid) async {
        await _db.runTransaction<void>((tx) async {
          final r = (await tx.get(_room(roomId))).data();
          if (r == null) return;
          final members = [for (final u in r['memberUids'] as List) '$u'];
          if (!members.contains(uid)) _reject(RoomErrorCodes.notFound);
          final gone = <String>[];
          for (final u in uids) {
            if (u == uid || !members.contains(u)) continue;
            final m = (await tx.get(_member(roomId, u))).data();
            final seen = _ms(m?['lastSeen']) ?? _ms(m?['joinedAt']);
            final now = (sync ?? const SystemClock()).now().millisecondsSinceEpoch;
            if (m == null ||
                seen == null ||
                now - seen > RoomPresence.staleAfter.inMilliseconds) {
              gone.add(u);
            }
          }
          if (gone.isEmpty) return;
          final rest = members.where((u) => !gone.contains(u)).toList();
          for (final u in gone) {
            tx.delete(_member(roomId, u));
          }
          tx.update(_room(roomId), {
            'memberUids': rest,
            'memberCount': rest.length,
            'stateVersion': (r['stateVersion'] as int) + 1,
            if (gone.contains(r['hostUid'])) 'hostUid': uid,
          });
        });
      });

  @override
  Future<Result<void>> rematch(String roomId) => _run((uid) async {
    await _db.runTransaction<void>((tx) async {
      final r = (await tx.get(_room(roomId))).data();
      if (r == null) _reject(RoomErrorCodes.notFound);
      if (r['hostUid'] != uid) _reject(RoomErrorCodes.notHost);
      if (r['phase'] != 'finished') _reject('wrong-phase');
      final uids = [for (final u in r['memberUids'] as List) '$u'];
      for (final u in uids) {
        tx.update(_member(roomId, u), {
          'ready': u == uid,
          'score': 0,
          'correctCount': 0,
          'totalResponseMs': 0,
          'answeredRound': -1,
        });
      }
      tx.update(_room(roomId), {
        'phase': 'lobby',
        'stateVersion': (r['stateVersion'] as int) + 1,
        'round': -1,
        'question': null,
        'reveal': null,
        'standings': null,
        'answeredCount': 0,
      });
    });
  });

  // ------------------------------------------------------------- reads

  @override
  Stream<Room?> watchRoom(String roomId) => _room(roomId)
      .snapshots()
      .map(
        (s) => s.exists
            ? FirebaseRoomsRepository.roomFromMap(
                s.id,
                normalizeRoom(s.data()!),
              )
            : null,
      )
      .handleError(
        (Object _) {},
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );

  @override
  Stream<List<RoomMember>> watchMembers(String roomId) => _room(roomId)
      .collection('members')
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs)
            FirebaseRoomsRepository.memberFromMap(normalizeMember(d.data())),
        ]..sort((a, b) => a.joinedAt.compareTo(b.joinedAt)),
      )
      .handleError(
        (Object _) {},
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );

  // ------------------------------------------------------------- helpers

  Future<Map<String, Question>> _bankMap(Map<String, dynamic> room) async => {
    for (final q in await _bank.all(room['languageCode'] as String? ?? 'en'))
      q.id: q,
  };

  static int? _ms(Object? v) => switch (v) {
    Timestamp t => t.millisecondsSinceEpoch,
    DateTime d => d.millisecondsSinceEpoch,
    num n => n.toInt(),
    _ => null,
  };

  static DateTime? _deadline(Map<String, dynamic> r) {
    final start = _ms(r['questionStartedAt']);
    final dur = (r['settings'] as Map?)?['questionDurationMs'] as int?;
    return start == null || dur == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(start + dur, isUtc: true);
  }

  static DateTime? _phaseEndsAt(Map<String, dynamic> r) {
    final start = _ms(r['phaseStartedAt']);
    final s = r['settings'] as Map?;
    final dur = switch (r['phase']) {
      'countdown' => s?['countdownMs'] as int?,
      'reveal' => s?['revealMs'] as int?,
      _ => null,
    };
    return start == null || dur == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(start + dur, isUtc: true);
  }

  static DateTime? _dueAt(Map<String, dynamic> r) => switch (r['phase']) {
    'countdown' || 'reveal' => _phaseEndsAt(r),
    'question' => _deadline(r)?.add(RoomLogic.acceptGrace),
    _ => null,
  };

  /// Converts timestamps to milliseconds and derives `deadline` and
  /// `phaseEndsAt`, so the shared room mapper can read the document.
  static Map<String, dynamic> normalizeRoom(Map<String, dynamic> r) => {
    ...r,
    'questionStartedAt': _ms(r['questionStartedAt']),
    'deadline': _deadline(r)?.millisecondsSinceEpoch,
    'phaseEndsAt': _phaseEndsAt(r)?.millisecondsSinceEpoch,
    'createdAt': _ms(r['createdAt']),
  };

  static Map<String, dynamic> normalizeMember(Map<String, dynamic> m) => {
    ...m,
    'joinedAt': _ms(m['joinedAt']),
    'lastSeen': _ms(m['lastSeen']),
  };
}

class _Rejection implements Exception {
  const _Rejection(this.code);
  final String code;
}
