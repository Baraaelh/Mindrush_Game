import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctions, FirebaseFunctionsException;

import '../../../core/clock/clock.dart';
import '../../../core/config/backend_config.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../game/domain/entities/category.dart';
import '../../game/domain/entities/match_standing.dart';
import '../../game/domain/entities/question.dart';
import '../domain/room.dart';
import '../domain/rooms_repository.dart';

/// Rooms via Cloud Functions (writes) and Firestore listeners (reads).
/// Every response carries the server time, which keeps [ServerSyncedClock]
/// aligned so countdowns match the server deadline.
class FirebaseRoomsRepository implements RoomsRepository {
  FirebaseRoomsRepository({
    FirebaseFunctions? functions,
    FirebaseFirestore? firestore,
    Clock? device,
    this.sync,
  }) : _functions =
           functions ??
           FirebaseFunctions.instanceFor(region: BackendConfig.functionsRegion),
       _db = firestore ?? FirebaseFirestore.instance,
       _device = device ?? const SystemClock();

  final FirebaseFunctions _functions;
  final FirebaseFirestore _db;
  final Clock _device;
  final ServerSyncedClock? sync;

  Future<Result<Map<String, dynamic>>> _call(
    String name, [
    Map<String, Object?> data = const {},
  ]) async {
    final sentAt = _device.now();
    try {
      final res = await _functions.httpsCallable(name).call<Object?>(data);
      final map = Map<String, dynamic>.from((res.data as Map?) ?? const {});
      final serverTime = map['serverTime'];
      if (serverTime is num && sync != null) {
        sync!.addSample(
          sentAt: sentAt,
          receivedAt: _device.now(),
          serverTime: DateTime.fromMillisecondsSinceEpoch(
            serverTime.toInt(),
            isUtc: true,
          ),
        );
      }
      return Ok(map);
    } on FirebaseFunctionsException catch (e, st) {
      final details = e.details;
      final reason = details is Map ? details['reason'] : null;
      if (reason is String) return Err(RejectedFailure(reason));
      return switch (e.code) {
        'unavailable' || 'deadline-exceeded' => const Err(NetworkFailure()),
        'unauthenticated' => const Err(UnauthenticatedFailure()),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }
  }

  RoomRef _ref(Map<String, dynamic> m) =>
      RoomRef(roomId: m['roomId'] as String, code: m['code'] as String);

  @override
  Future<Result<RoomRef>> create(
    RoomSettings s, {
    required String languageCode,
  }) async => (await _call('createRoom', {
    'questionCount': s.questionCount,
    'category': s.category?.key,
    'maxPlayers': s.maxPlayers,
    'languageCode': languageCode,
  })).map(_ref);

  @override
  Future<Result<RoomRef>> join(String code) async =>
      (await _call('joinRoom', {'code': code})).map(_ref);

  @override
  Future<Result<void>> leave(String roomId) async =>
      (await _call('leaveRoom', {'roomId': roomId})).map((_) {});

  @override
  Future<Result<void>> setReady(String roomId, {required bool ready}) async =>
      (await _call('setReady', {'roomId': roomId, 'ready': ready})).map((_) {});

  @override
  Future<Result<void>> start(String roomId) async =>
      (await _call('startMatch', {'roomId': roomId})).map((_) {});

  @override
  Future<Result<void>> submitAnswer({
    required String roomId,
    required int round,
    required int optionIndex,
    required Duration clientElapsed,
    required String clientActionId,
  }) async => (await _call('submitAnswer', {
    'roomId': roomId,
    'round': round,
    'optionIndex': optionIndex,
    'clientElapsedMs': clientElapsed.inMilliseconds,
    'clientActionId': clientActionId,
  })).map((_) {});

  @override
  Future<Result<AdvanceResult>> advance(
    String roomId, {
    required int expectedVersion,
  }) async =>
      (await _call('advanceRound', {
        'roomId': roomId,
        'expectedVersion': expectedVersion,
      })).map(
        (m) => AdvanceResult(
          advanced: m['advanced'] == true,
          retryAfter: m['retryAfterMs'] is num
              ? Duration(milliseconds: (m['retryAfterMs'] as num).toInt())
              : null,
        ),
      );

  @override
  Future<Result<void>> rematch(String roomId) async =>
      (await _call('rematch', {'roomId': roomId})).map((_) {});

  // The Cloud Functions variant tracks presence on the server.
  @override
  Future<Result<void>> heartbeat(String roomId) async => const Ok(null);

  @override
  Future<Result<void>> removeStale(String roomId, List<String> uids) async =>
      const Ok(null);

  @override
  Stream<Room?> watchRoom(String roomId) => _db
      .collection('rooms')
      .doc(roomId)
      .snapshots()
      .map((s) => s.exists ? roomFromMap(s.id, s.data()!) : null)
      .handleError(
        (Object _) {},
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );

  @override
  Stream<List<RoomMember>> watchMembers(String roomId) => _db
      .collection('rooms')
      .doc(roomId)
      .collection('members')
      .snapshots()
      .map(
        (q) =>
            [for (final d in q.docs) memberFromMap(d.data())]
              ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt)),
      )
      .handleError(
        (Object _) {},
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );

  // ------------------------------------------------------------- mapping

  static DateTime? _time(Object? v) => v is num
      ? DateTime.fromMillisecondsSinceEpoch(v.toInt(), isUtc: true)
      : null;
  static int _int(Object? v, [int fallback = 0]) =>
      v is num ? v.toInt() : fallback;

  static Room roomFromMap(String id, Map<String, dynamic> m) {
    final s = (m['settings'] as Map?) ?? const {};
    final q = m['question'] as Map?;
    final r = m['reveal'] as Map?;
    final st = m['standings'] as List?;
    return Room(
      id: id,
      code: m['code'] as String? ?? '',
      hostUid: m['hostUid'] as String? ?? '',
      phase: RoomPhase.values.asNameMap()[m['phase']] ?? RoomPhase.lobby,
      stateVersion: _int(m['stateVersion']),
      languageCode: m['languageCode'] as String? ?? 'en',
      settings: RoomSettings(
        questionCount: _int(s['questionCount'], 10),
        category: Category.fromKey(s['category'] as String? ?? ''),
        maxPlayers: _int(s['maxPlayers'], 6),
        questionDuration: Duration(
          milliseconds: _int(s['questionDurationMs'], 15000),
        ),
        revealDuration: Duration(milliseconds: _int(s['revealMs'], 3000)),
        countdownDuration: Duration(milliseconds: _int(s['countdownMs'], 3000)),
      ),
      memberCount: _int(m['memberCount'], 1),
      round: _int(m['round'], -1),
      roundCount: _int(m['roundCount'], 10),
      matchNo: _int(m['matchNo'], 0),
      question: q == null
          ? null
          : PublicQuestion(
              id: q['id'] as String? ?? '',
              category:
                  Category.fromKey(q['category'] as String? ?? '') ??
                  Category.general,
              difficulty:
                  Difficulty.fromKey(q['difficulty'] as String? ?? '') ??
                  Difficulty.medium,
              prompt: q['prompt'] as String? ?? '',
              options: [
                for (final o in (q['options'] as List? ?? const [])) '$o',
              ],
            ),
      questionStartedAt: _time(m['questionStartedAt']),
      deadline: _time(m['deadline']),
      phaseEndsAt: _time(m['phaseEndsAt']),
      answeredCount: _int(m['answeredCount']),
      reveal: r == null
          ? null
          : RoomReveal(
              correctIndex: _int(r['correctIndex']),
              explanation: r['explanation'] as String? ?? '',
              correctCount: _int(r['correctCount']),
              results: {
                for (final e in ((r['results'] as Map?) ?? const {}).entries)
                  '${e.key}': RoundResult(
                    optionIndex: (e.value as Map)['optionIndex'] is num
                        ? ((e.value as Map)['optionIndex'] as num).toInt()
                        : null,
                    correct: (e.value as Map)['correct'] == true,
                    points: _int((e.value as Map)['points']),
                  ),
              },
            ),
      standings: st == null
          ? null
          : [
              for (final e in st.cast<Map<Object?, Object?>>())
                MatchStanding(
                  uid: e['uid'] as String? ?? '',
                  displayName: e['displayName'] as String? ?? '',
                  avatarKey: e['avatarKey'] as String? ?? 'slash',
                  score: _int(e['score']),
                  correctCount: _int(e['correctCount']),
                  rank: _int(e['rank'], 1),
                ),
            ],
    );
  }

  static RoomMember memberFromMap(Map<String, dynamic> m) => RoomMember(
    uid: m['uid'] as String? ?? '',
    displayName: m['displayName'] as String? ?? 'Player',
    avatarKey: m['avatarKey'] as String? ?? 'slash',
    joinedAt:
        _time(m['joinedAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    ready: m['ready'] == true,
    score: _int(m['score']),
    correctCount: _int(m['correctCount']),
    answeredRound: _int(m['answeredRound'], -1),
    lastSeen: _time(m['lastSeen']),
  );
}
