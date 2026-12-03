import 'dart:async';
import 'dart:math';

import '../../../core/clock/clock.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/events/domain_event.dart';
import '../../game/domain/engine/game_engine.dart';
import '../../game/domain/entities/game_config.dart';
import '../../game/domain/entities/match_state.dart';
import '../../game/domain/entities/solo_result.dart';
import '../../game/domain/events/game_events.dart';
import 'room.dart';
import 'rooms_repository.dart';

/// Server-authoritative engine for private rooms (BRD 10.5).
///
/// The backend owns phases, deadlines, answer keys and scores; this engine
/// projects the published room state into [MatchState], sends the player's
/// answer, retries it while offline, and asks the backend to move on once a
/// deadline passes (any member may; the backend applies it once).
class RemoteGameEngine implements GameEngine {
  RemoteGameEngine({
    required this._rooms,
    required this._clock,
    required this._events,
    required this.roomId,
    required this.myUid,
    this.autoTick = true,
    this.tickInterval = const Duration(milliseconds: 250),
    Random? random,
  }) : _random = random ?? Random();

  final RoomsRepository _rooms;
  final Clock _clock;
  final EventBus _events;
  final String roomId;
  final String myUid;
  final bool autoTick;
  final Duration tickInterval;
  final Random _random;

  /// Matches the backend's grace period for late answers.
  static const acceptGrace = Duration(milliseconds: 800);

  final _controller = StreamController<MatchState>.broadcast();
  MatchState _state = const MatchLoading();
  Room? _room;
  Map<String, RoomMember> _members = const {};
  StreamSubscription<Room?>? _roomSub;
  StreamSubscription<List<RoomMember>>? _memberSub;
  Timer? _timer;
  bool _disposed = false;

  // Local answer for the current round.
  int? _selectedRound;
  int? _selectedIndex;
  Duration? _selectedElapsed;
  String? _actionId;
  bool _pending = false;
  DateTime? _nextRetryAt;

  // Advance requests: one per state version, retried after the server hint.
  int? _requestedVersion;
  DateTime? _advanceNotBefore;

  // Per-round outcomes, recorded once at each reveal.
  final Map<int, AnswerRecord> _records = {};

  /// Fires when the room is gone or the player is no longer in it.
  final _lost = Completer<void>();
  Future<void> get roomLost => _lost.future;

  @override
  MatchState get current => _state;

  @override
  Stream<MatchState> get states => _controller.stream;

  Room? get room => _room;

  @override
  Future<Result<void>> start() async {
    _roomSub = _rooms.watchRoom(roomId).listen(_onRoom);
    _memberSub = _rooms.watchMembers(roomId).listen((ms) {
      _members = {for (final m in ms) m.uid: m};
      if (_room != null && !_members.containsKey(myUid) && !_lost.isCompleted) {
        _lost.complete();
      }
      _project();
    });
    if (autoTick) _timer = Timer.periodic(tickInterval, (_) => tick());
    return const Ok(null);
  }

  void _onRoom(Room? room) {
    if (room == null) {
      if (!_lost.isCompleted) _lost.complete();
      return;
    }
    final previous = _room;
    _room = room;
    if (previous?.stateVersion != room.stateVersion) {
      _requestedVersion = null;
      _advanceNotBefore = null;
    }
    if (room.phase == RoomPhase.reveal && room.reveal != null) {
      _recordReveal(room);
    }
    _project();
  }

  void _recordReveal(Room room) {
    if (_records.containsKey(room.round)) return;
    final r = room.reveal!.results[myUid];
    final outcome = r == null || r.optionIndex == null
        ? RoundOutcome.timeout
        : r.correct
        ? RoundOutcome.correct
        : RoundOutcome.incorrect;
    _records[room.round] = AnswerRecord(
      questionId: room.question?.id ?? '${room.round}',
      outcome: outcome,
      points: r?.points ?? 0,
      responseTime: _selectedRound == room.round ? _selectedElapsed : null,
    );
    _events.emit(AnswerResolved(outcome: outcome, points: r?.points ?? 0));
  }

  List<RoundOutcome> get _history => List.unmodifiable([
    for (final k in _records.keys.toList()..sort()) _records[k]!.outcome,
  ]);

  GameConfig get _config {
    final room = _room!;
    return GameConfig(
      languageCode: room.languageCode,
      category: room.settings.category,
      questionCount: room.roundCount,
      questionDuration: room.settings.questionDuration,
      revealDuration: room.settings.revealDuration,
      countdownDuration: room.settings.countdownDuration,
    );
  }

  int get _myScore => _members[myUid]?.score ?? 0;

  void _project() {
    final room = _room;
    if (room == null || _disposed) return;
    final next = switch (room.phase) {
      RoomPhase.lobby => const MatchLoading(),
      RoomPhase.countdown => MatchCountdown(
        config: _config,
        total: room.roundCount,
        endsAt: room.phaseEndsAt ?? _clock.now(),
      ),
      RoomPhase.question when room.question != null => QuestionActive(
        index: room.round,
        total: room.roundCount,
        question: room.question!,
        startedAt: room.questionStartedAt ?? _clock.now(),
        deadline: room.deadline ?? _clock.now(),
        score: _myScore,
        history: _history,
        selectedIndex: _selectedRound == room.round ? _selectedIndex : null,
        pendingSend: _selectedRound == room.round && _pending,
        answeredCount: room.answeredCount,
        playerCount: room.memberCount,
      ),
      RoomPhase.reveal when room.question != null && room.reveal != null =>
        _reveal(room),
      RoomPhase.finished => MatchFinished(
        SoloResult(
          config: _config,
          records: [
            for (final k in _records.keys.toList()..sort()) _records[k]!,
          ],
        ),
        standings: room.standings ?? const [],
      ),
      _ => _state,
    };
    _emit(next);
  }

  Reveal _reveal(Room room) {
    final rr = room.reveal!;
    final mine = rr.results[myUid];
    final record = _records[room.round];
    final endsAt = room.phaseEndsAt ?? _clock.now();
    return Reveal(
      index: room.round,
      total: room.roundCount,
      question: room.question!,
      correctIndex: rr.correctIndex,
      selectedIndex: mine?.optionIndex,
      outcome: record?.outcome ?? RoundOutcome.timeout,
      points: mine?.points ?? 0,
      score: _myScore,
      responseTime: record?.responseTime,
      explanation: rr.explanation,
      revealedAt: endsAt.subtract(room.settings.revealDuration),
      nextAt: endsAt,
      history: _history,
      limit: room.settings.questionDuration,
      correctCount: rr.correctCount,
      playerCount: rr.results.length,
    );
  }

  @override
  void submitAnswer(int optionIndex) {
    final s = _state;
    final room = _room;
    if (s is! QuestionActive || room == null || s.selectedIndex != null) return;
    if (optionIndex < 0 || optionIndex >= s.question.options.length) return;
    final now = _clock.now();
    if (!now.isBefore(s.deadline)) return;
    _selectedRound = s.index;
    _selectedIndex = optionIndex;
    _selectedElapsed = now.difference(s.startedAt);
    _actionId = '$myUid-${room.round}-${_random.nextInt(1 << 32)}';
    _pending = false;
    _project();
    unawaited(_send());
  }

  Future<void> _send() async {
    final room = _room;
    if (room == null ||
        _selectedRound != room.round ||
        _selectedIndex == null) {
      return;
    }
    final result = await _rooms.submitAnswer(
      roomId: roomId,
      round: _selectedRound!,
      optionIndex: _selectedIndex!,
      clientElapsed: _selectedElapsed!,
      clientActionId: _actionId!,
    );
    if (_disposed) return;
    switch (result) {
      case Ok():
        _pending = false;
      case Err(failure: NetworkFailure()) || Err(failure: UnexpectedFailure()):
        // Offline: keep the choice and retry until the deadline passes.
        _pending = true;
        _nextRetryAt = _clock.now().add(const Duration(milliseconds: 1500));
      case Err():
        _pending = false; // e.g. late: the reveal will show it as unanswered
    }
    _project();
  }

  /// Retries pending answers and requests due transitions.
  void tick() {
    final room = _room;
    if (room == null || _disposed) return;
    final now = _clock.now();

    if (_pending &&
        room.phase == RoomPhase.question &&
        _selectedRound == room.round &&
        (_nextRetryAt == null || !now.isBefore(_nextRetryAt!))) {
      final deadline = room.deadline;
      if (deadline != null && now.isBefore(deadline.add(acceptGrace))) {
        _nextRetryAt = now.add(
          const Duration(seconds: 5),
        ); // until _send answers
        unawaited(_send());
      } else {
        _pending = false;
        _project();
      }
    }

    final dueAt = switch (room.phase) {
      RoomPhase.countdown || RoomPhase.reveal => room.phaseEndsAt,
      RoomPhase.question => room.deadline?.add(acceptGrace),
      _ => null,
    };
    if (dueAt == null || now.isBefore(dueAt)) return;
    if (_requestedVersion == room.stateVersion) return;
    if (_advanceNotBefore != null && now.isBefore(_advanceNotBefore!)) return;
    _requestedVersion = room.stateVersion;
    unawaited(_advance(room.stateVersion));
  }

  Future<void> _advance(int version) async {
    // Small jitter so players don't all call at the same instant.
    await Future<void>.delayed(Duration(milliseconds: _random.nextInt(200)));
    if (_disposed || _room?.stateVersion != version) return;
    final r = await _rooms.advance(roomId, expectedVersion: version);
    if (_disposed || _room?.stateVersion != version) return;
    final retryAfter = switch (r) {
      Ok(:final value) when !value.advanced =>
        value.retryAfter ?? const Duration(milliseconds: 500),
      Err() => const Duration(seconds: 1),
      _ => null,
    };
    if (retryAfter != null) {
      _requestedVersion = null;
      _advanceNotBefore = _clock.now().add(retryAfter);
    }
  }

  void _emit(MatchState s) {
    _state = s;
    if (!_controller.isClosed) _controller.add(s);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_roomSub?.cancel());
    unawaited(_memberSub?.cancel());
    unawaited(_controller.close());
  }
}
