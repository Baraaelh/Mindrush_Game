import 'dart:async';

import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/game/domain/entities/category.dart';
import 'package:mindrush/features/game/domain/entities/match_standing.dart';
import 'package:mindrush/features/game/domain/entities/question.dart';
import 'package:mindrush/features/rooms/domain/room.dart';
import 'package:mindrush/features/rooms/domain/rooms_repository.dart';

/// In-memory stand-in for the room Cloud Functions, following the same
/// rules (phases, deadlines, grace, idempotent answers, host handover).
/// Correct answer is always option 1. Acts as the user [myUid]; other
/// players are driven with [botJoin], [botReady] and [botAnswer].
class FakeRoomsRepository implements RoomsRepository {
  FakeRoomsRepository({
    required this.clock,
    required this.myUid,
    this.myName = 'Me',
  });

  final FakeClock clock;
  final String myUid;
  final String myName;

  static const grace = Duration(milliseconds: 800);

  final Map<String, Room> rooms = {};
  final Map<String, Map<String, RoomMember>> members = {};
  final Map<
    String,
    Map<int, Map<String, ({int option, int points, bool correct})>>
  >
  answers = {};
  final _roomStreams = <String, StreamController<Room?>>{};
  final _memberStreams = <String, StreamController<List<RoomMember>>>{};
  int _ids = 0;

  /// Next call fails with this, then clears.
  Failure? nextFailure;
  int submitCalls = 0;
  int advanceCalls = 0;

  Result<T>? _fail<T>() {
    final f = nextFailure;
    nextFailure = null;
    return f == null ? null : Err(f);
  }

  StreamController<Room?> _rs(String id) =>
      _roomStreams.putIfAbsent(id, StreamController<Room?>.broadcast);
  StreamController<List<RoomMember>> _ms(String id) => _memberStreams
      .putIfAbsent(id, StreamController<List<RoomMember>>.broadcast);

  void _publish(String id) {
    _rs(id).add(rooms[id]);
    _ms(id).add(_sortedMembers(id));
  }

  List<RoomMember> _sortedMembers(String id) =>
      (members[id]?.values.toList() ?? <RoomMember>[])
        ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));

  Room _copy(
    Room r, {
    String? hostUid,
    RoomPhase? phase,
    int? memberCount,
    int? round,
    PublicQuestion? Function()? question,
    DateTime? Function()? questionStartedAt,
    DateTime? Function()? deadline,
    DateTime? Function()? phaseEndsAt,
    int? answeredCount,
    RoomReveal? Function()? reveal,
    List<MatchStanding>? Function()? standings,
    int? matchNo,
  }) => Room(
    id: r.id,
    code: r.code,
    hostUid: hostUid ?? r.hostUid,
    phase: phase ?? r.phase,
    stateVersion: r.stateVersion + 1,
    languageCode: r.languageCode,
    settings: r.settings,
    memberCount: memberCount ?? r.memberCount,
    round: round ?? r.round,
    roundCount: r.roundCount,
    question: question != null ? question() : r.question,
    questionStartedAt: questionStartedAt != null
        ? questionStartedAt()
        : r.questionStartedAt,
    deadline: deadline != null ? deadline() : r.deadline,
    phaseEndsAt: phaseEndsAt != null ? phaseEndsAt() : r.phaseEndsAt,
    answeredCount: answeredCount ?? r.answeredCount,
    reveal: reveal != null ? reveal() : r.reveal,
    standings: standings != null ? standings() : r.standings,
    matchNo: matchNo ?? r.matchNo,
  );

  PublicQuestion _question(int round) => PublicQuestion(
    id: 'q$round',
    category: Category.science,
    difficulty: Difficulty.easy,
    prompt: 'Room question ${round + 1}',
    options: ['A$round', 'B$round', 'C$round', 'D$round'],
  );

  RoomMember _member(String uid, String name, {bool ready = false}) =>
      RoomMember(
        uid: uid,
        displayName: name,
        avatarKey: 'wave',
        joinedAt: clock.now(),
        ready: ready,
      );

  // ------------------------------------------------------------- API

  @override
  Future<Result<RoomRef>> create(
    RoomSettings settings, {
    required String languageCode,
  }) async {
    final f = _fail<RoomRef>();
    if (f != null) {
      return f;
    }
    final id = 'room${_ids++}';
    final code = 'K7Q2X$_ids';
    rooms[id] = Room(
      id: id,
      code: code,
      hostUid: myUid,
      phase: RoomPhase.lobby,
      stateVersion: 1,
      languageCode: languageCode,
      settings: settings,
      memberCount: 1,
      round: -1,
      roundCount: settings.questionCount,
    );
    members[id] = {myUid: _member(myUid, myName, ready: true)};
    answers[id] = {};
    _publish(id);
    return Ok(RoomRef(roomId: id, code: code));
  }

  @override
  Future<Result<RoomRef>> join(String code) async {
    final f = _fail<RoomRef>();
    if (f != null) {
      return f;
    }
    return botJoin(code, myUid, myName);
  }

  /// Another player joins by code.
  Result<RoomRef> botJoin(String code, String uid, String name) {
    final room = rooms.values
        .where((r) => r.code == code.toUpperCase())
        .firstOrNull;
    if (room == null) {
      return const Err(RejectedFailure(RoomErrorCodes.notFound));
    }
    if (members[room.id]!.containsKey(uid)) {
      return Ok(RoomRef(roomId: room.id, code: room.code));
    }
    if (room.phase != RoomPhase.lobby) {
      return const Err(RejectedFailure(RoomErrorCodes.alreadyStarted));
    }
    if (room.memberCount >= room.settings.maxPlayers) {
      return const Err(RejectedFailure(RoomErrorCodes.full));
    }
    members[room.id]![uid] = _member(uid, name);
    rooms[room.id] = _copy(room, memberCount: room.memberCount + 1);
    _publish(room.id);
    return Ok(RoomRef(roomId: room.id, code: room.code));
  }

  /// Seeds a room the user is invited to (for join tests).
  String seedRoom({
    String code = 'ROOM22',
    int maxPlayers = 6,
    RoomPhase phase = RoomPhase.lobby,
  }) {
    final id = 'seed${_ids++}';
    rooms[id] = Room(
      id: id,
      code: code,
      hostUid: 'host-bot',
      phase: phase,
      stateVersion: 1,
      languageCode: 'en',
      settings: RoomSettings(questionCount: 3, maxPlayers: maxPlayers),
      memberCount: 1,
      round: -1,
      roundCount: 3,
    );
    members[id] = {'host-bot': _member('host-bot', 'Rania', ready: true)};
    answers[id] = {};
    return id;
  }

  @override
  Future<Result<void>> setReady(String roomId, {required bool ready}) async {
    final f = _fail<void>();
    if (f != null) {
      return f;
    }
    botReady(roomId, myUid, ready: ready);
    return const Ok(null);
  }

  void botReady(String roomId, String uid, {bool ready = true}) {
    final m = members[roomId]![uid]!;
    members[roomId]![uid] = RoomMember(
      uid: m.uid,
      displayName: m.displayName,
      avatarKey: m.avatarKey,
      joinedAt: m.joinedAt,
      ready: ready,
    );
    _ms(roomId).add(_sortedMembers(roomId));
  }

  @override
  Future<Result<void>> start(String roomId) async {
    final f = _fail<void>();
    if (f != null) {
      return f;
    }
    return botStart(roomId, myUid);
  }

  Result<void> botStart(String roomId, String uid) {
    final room = rooms[roomId]!;
    if (room.hostUid != uid) {
      return const Err(RejectedFailure(RoomErrorCodes.notHost));
    }
    final ms = members[roomId]!.values;
    if (ms.length < 2) {
      return const Err(RejectedFailure(RoomErrorCodes.tooFewPlayers));
    }
    if (ms.any((m) => m.uid != room.hostUid && !m.ready)) {
      return const Err(RejectedFailure(RoomErrorCodes.notReady));
    }
    rooms[roomId] = _copy(
      room,
      phase: RoomPhase.countdown,
      phaseEndsAt: () => clock.now().add(room.settings.countdownDuration),
      matchNo: room.matchNo + 1,
    );
    _publish(roomId);
    return const Ok(null);
  }

  @override
  Future<Result<void>> submitAnswer({
    required String roomId,
    required int round,
    required int optionIndex,
    required Duration clientElapsed,
    required String clientActionId,
  }) async {
    submitCalls++;
    final f = _fail<void>();
    if (f != null) {
      return f;
    }
    return botAnswer(
      roomId,
      myUid,
      optionIndex,
      round: round,
      elapsed: clientElapsed,
    );
  }

  Result<void> botAnswer(
    String roomId,
    String uid,
    int option, {
    int? round,
    Duration? elapsed,
  }) {
    final room = rooms[roomId]!;
    final r = round ?? room.round;
    final byRound = answers[roomId]!.putIfAbsent(r, () => {});
    if (byRound.containsKey(uid)) {
      return const Ok(null);
    }
    final now = clock.now();
    if (room.phase != RoomPhase.question ||
        room.round != r ||
        now.isAfter(room.deadline!.add(grace))) {
      return const Err(RejectedFailure(RoomErrorCodes.lateSubmission));
    }
    final ms =
        (elapsed ?? now.difference(room.questionStartedAt!)).inMilliseconds;
    final limit = room.settings.questionDuration.inMilliseconds;
    final correct = option == 1;
    final points = correct
        ? 100 + (50 * (limit - ms).clamp(0, limit) / limit).round()
        : 0;
    byRound[uid] = (option: option, points: points, correct: correct);
    if (byRound.length >= members[roomId]!.length) {
      _reveal(roomId);
    } else {
      rooms[roomId] = _copy(room, answeredCount: byRound.length);
      _publish(roomId);
    }
    return const Ok(null);
  }

  void _reveal(String roomId) {
    final room = rooms[roomId]!;
    final byRound = answers[roomId]![room.round] ?? {};
    final results = <String, RoundResult>{};
    for (final m in members[roomId]!.values) {
      final a = byRound[m.uid];
      results[m.uid] = RoundResult(
        optionIndex: a?.option,
        correct: a?.correct ?? false,
        points: a?.points ?? 0,
      );
      members[roomId]![m.uid] = RoomMember(
        uid: m.uid,
        displayName: m.displayName,
        avatarKey: m.avatarKey,
        joinedAt: m.joinedAt,
        ready: m.ready,
        score: m.score + (a?.points ?? 0),
        correctCount: m.correctCount + ((a?.correct ?? false) ? 1 : 0),
      );
    }
    rooms[roomId] = _copy(
      room,
      phase: RoomPhase.reveal,
      phaseEndsAt: () => clock.now().add(room.settings.revealDuration),
      reveal: () => RoomReveal(
        correctIndex: 1,
        explanation: 'Fact ${room.round + 1}',
        correctCount: results.values.where((r) => r.correct).length,
        results: results,
      ),
    );
    _publish(roomId);
  }

  @override
  Future<Result<AdvanceResult>> advance(
    String roomId, {
    required int expectedVersion,
  }) async {
    advanceCalls++;
    final f = _fail<AdvanceResult>();
    if (f != null) {
      return f;
    }
    final room = rooms[roomId]!;
    if (room.stateVersion != expectedVersion) {
      return const Ok(AdvanceResult(advanced: false));
    }
    final now = clock.now();
    final due = switch (room.phase) {
      RoomPhase.countdown || RoomPhase.reveal => room.phaseEndsAt,
      RoomPhase.question => room.deadline!.add(grace),
      _ => null,
    };
    if (due == null) {
      return const Ok(AdvanceResult(advanced: false));
    }
    if (now.isBefore(due)) {
      return Ok(
        AdvanceResult(advanced: false, retryAfter: due.difference(now)),
      );
    }
    if (room.phase == RoomPhase.question) {
      _reveal(roomId);
    } else if (room.phase == RoomPhase.reveal &&
        room.round + 1 >= room.roundCount) {
      final ranked = members[roomId]!.values.toList()
        ..sort((a, b) => b.score.compareTo(a.score));
      rooms[roomId] = _copy(
        room,
        phase: RoomPhase.finished,
        question: () => null,
        standings: () => [
          for (final (i, m) in ranked.indexed)
            MatchStanding(
              uid: m.uid,
              displayName: m.displayName,
              avatarKey: m.avatarKey,
              score: m.score,
              correctCount: m.correctCount,
              rank: i + 1,
            ),
        ],
      );
      _publish(roomId);
    } else {
      final next = room.round + 1;
      rooms[roomId] = _copy(
        room,
        phase: RoomPhase.question,
        round: next,
        question: () => _question(next),
        questionStartedAt: () => now,
        deadline: () => now.add(room.settings.questionDuration),
        phaseEndsAt: () => null,
        answeredCount: 0,
        reveal: () => null,
      );
      _publish(roomId);
    }
    return const Ok(AdvanceResult(advanced: true));
  }

  @override
  Future<Result<void>> leave(String roomId) async {
    final f = _fail<void>();
    if (f != null) {
      return f;
    }
    botLeave(roomId, myUid);
    return const Ok(null);
  }

  int heartbeats = 0;

  @override
  Future<Result<void>> heartbeat(String roomId) async {
    heartbeats++;
    final m = members[roomId]?[myUid];
    if (m != null) members[roomId]![myUid] = _seen(m, clock.now());
    return const Ok(null);
  }

  /// Sets when [uids] were last seen, in one update (tests use it to leave
  /// the others silent).
  void setLastSeen(String roomId, List<String> uids, DateTime at) {
    for (final u in uids) {
      members[roomId]![u] = _seen(members[roomId]![u]!, at);
    }
    _publish(roomId);
  }

  static RoomMember _seen(RoomMember m, DateTime at) => RoomMember(
    uid: m.uid,
    displayName: m.displayName,
    avatarKey: m.avatarKey,
    joinedAt: m.joinedAt,
    ready: m.ready,
    score: m.score,
    correctCount: m.correctCount,
    answeredRound: m.answeredRound,
    lastSeen: at,
  );

  final removed = <String>[];

  @override
  Future<Result<void>> removeStale(String roomId, List<String> uids) async {
    final room = rooms[roomId];
    if (room == null) return const Ok(null);
    final now = clock.now();
    final gone = [
      for (final u in uids)
        if (members[roomId]![u] case final m? when RoomPresence.isStale(m, now))
          u,
    ];
    if (gone.isEmpty) return const Ok(null);
    for (final u in gone) {
      members[roomId]!.remove(u);
    }
    removed.addAll(gone);
    rooms[roomId] = _copy(
      room,
      hostUid: gone.contains(room.hostUid) ? myUid : null,
      memberCount: members[roomId]!.length,
    );
    _publish(roomId);
    return const Ok(null);
  }

  void botLeave(String roomId, String uid) {
    final room = rooms[roomId];
    if (room == null) return;
    members[roomId]!.remove(uid);
    if (members[roomId]!.isEmpty) {
      rooms.remove(roomId);
      _rs(roomId).add(null);
      return;
    }
    final host = room.hostUid == uid ? _sortedMembers(roomId).first.uid : null;
    rooms[roomId] = _copy(
      room,
      hostUid: host,
      memberCount: members[roomId]!.length,
    );
    _publish(roomId);
  }

  @override
  Future<Result<void>> rematch(String roomId) async {
    final f = _fail<void>();
    if (f != null) {
      return f;
    }
    final room = rooms[roomId]!;
    if (room.hostUid != myUid) {
      return const Err(RejectedFailure(RoomErrorCodes.notHost));
    }
    for (final m in members[roomId]!.values.toList()) {
      members[roomId]![m.uid] = RoomMember(
        uid: m.uid,
        displayName: m.displayName,
        avatarKey: m.avatarKey,
        joinedAt: m.joinedAt,
        ready: m.uid == room.hostUid,
      );
    }
    answers[roomId] = {};
    rooms[roomId] = _copy(
      room,
      phase: RoomPhase.lobby,
      round: -1,
      question: () => null,
      reveal: () => null,
      standings: () => null,
      phaseEndsAt: () => null,
    );
    _publish(roomId);
    return const Ok(null);
  }

  @override
  Stream<Room?> watchRoom(String roomId) {
    late final StreamController<Room?> c;
    StreamSubscription<Room?>? sub;
    c = StreamController<Room?>(
      onListen: () {
        sub = _rs(roomId).stream.listen(c.add);
        c.add(rooms[roomId]);
      },
      onCancel: () => sub?.cancel(),
    );
    return c.stream;
  }

  @override
  Stream<List<RoomMember>> watchMembers(String roomId) {
    late final StreamController<List<RoomMember>> c;
    StreamSubscription<List<RoomMember>>? sub;
    c = StreamController<List<RoomMember>>(
      onListen: () {
        sub = _ms(roomId).stream.listen(c.add);
        c.add(_sortedMembers(roomId));
      },
      onCancel: () => sub?.cancel(),
    );
    return c.stream;
  }
}
