import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/clock/clock.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../rewards/domain/progression.dart';
import '../../rewards/domain/progression_repository.dart';
import '../../rewards/presentation/reward_status.dart';
import '../domain/room.dart';
import '../domain/rooms_repository.dart';

/// Lives while the player is in a room. Follows the room and its members,
/// and moves everyone between lobby, game and results as the server changes
/// the phase, so all devices stay on the same screen.
class RoomSessionController extends GetxController {
  RoomSessionController({
    required this._rooms,
    required this.roomId,
    required this.myUid,
    this.navigate = true,
    this.progression,
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  final Clock _clock;

  final RoomsRepository _rooms;

  /// Claims XP and coins when a match finishes.
  final ProgressionRepository? progression;

  /// Rewards of the last finished match.
  final reward = Rx<RewardStatus>(const RewardSaving());
  final String roomId;
  final String myUid;
  final bool navigate;

  final room = Rxn<Room>();
  final members = <RoomMember>[].obs;
  final busy = false.obs;

  /// Set when the room is gone (closed, expired, or we were removed).
  final lost = false.obs;

  StreamSubscription<Room?>? _roomSub;
  StreamSubscription<List<RoomMember>>? _memberSub;
  bool _seenRoom = false;
  bool _leaving = false;
  Timer? _presence;
  AppLifecycleListener? _lifecycle;
  bool _pruning = false;

  bool get isHost => room.value?.hostUid == myUid;

  RoomMember? get me => members.firstWhereOrNull((m) => m.uid == myUid);

  RoomMember? get host =>
      members.firstWhereOrNull((m) => m.uid == room.value?.hostUid);

  /// Non-host members who are not ready yet.
  int get notReadyCount =>
      members.where((m) => m.uid != room.value?.hostUid && !m.ready).length;

  bool get canStart =>
      isHost &&
      members.length >= RoomSettings.minPlayers &&
      notReadyCount == 0 &&
      room.value?.phase == RoomPhase.lobby;

  @override
  void onInit() {
    super.onInit();
    _roomSub = _rooms.watchRoom(roomId).listen(_onRoom);
    _memberSub = _rooms.watchMembers(roomId).listen((ms) {
      members.assignAll(ms);
      unawaited(_removeSilent());
      if (_seenRoom &&
          !_leaving &&
          ms.isNotEmpty &&
          !ms.any((m) => m.uid == myUid)) {
        _markLost();
      }
    });
  }

  void _startPresence() {
    if (_presence != null) return;
    _presence = Timer.periodic(RoomPresence.heartbeat, (_) => _beat());
    _lifecycle = AppLifecycleListener(onResume: _beat);
    _beat();
  }

  /// Tells the others we are still here, then removes anyone gone silent
  /// (taking over as host if the host left without saying so).
  void _beat() {
    if (_leaving || lost.value) return;
    unawaited(_rooms.heartbeat(roomId));
    unawaited(_removeSilent());
  }

  Future<void> _removeSilent() async {
    final r = room.value;
    if (r == null || _pruning || _leaving) return;
    final uids = RoomPresence.toRemove(
      members: members,
      hostUid: r.hostUid,
      myUid: myUid,
      now: _clock.now(),
    );
    if (uids.isEmpty) return;
    _pruning = true;
    await _rooms.removeStale(roomId, uids);
    _pruning = false;
  }

  void _stopPresence() {
    _presence?.cancel();
    _presence = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _onRoom(Room? r) {
    if (r == null) {
      if (_seenRoom && !_leaving) _markLost();
      return;
    }
    _seenRoom = true;
    _startPresence();
    final previous = room.value?.phase;
    room.value = r;
    _trackStreak(r);
    _maybeClaim(r);
    if (navigate && previous != r.phase) _route(r.phase);
  }

  void _route(RoomPhase phase) {
    final target = switch (phase) {
      RoomPhase.lobby => AppRoutes.lobby,
      RoomPhase.countdown ||
      RoomPhase.question ||
      RoomPhase.reveal => AppRoutes.roomGame,
      RoomPhase.finished => AppRoutes.roomResults,
    };
    if (Get.currentRoute != target) unawaited(Get.offNamed<void>(target));
  }

  // My longest run of correct answers in the current match, from reveals.
  int _streakMatch = -1;
  int _countedRound = -1;
  int _run = 0;
  int _bestRun = 0;
  int _claimedMatch = -1;

  void _trackStreak(Room r) {
    if (r.matchNo != _streakMatch) {
      _streakMatch = r.matchNo;
      _countedRound = -1;
      _run = 0;
      _bestRun = 0;
    }
    final reveal = r.reveal;
    if (r.phase != RoomPhase.reveal || reveal == null) return;
    if (r.round <= _countedRound) return;
    _countedRound = r.round;
    _run = (reveal.results[myUid]?.correct ?? false) ? _run + 1 : 0;
    if (_run > _bestRun) _bestRun = _run;
  }

  void _maybeClaim(Room r) {
    final repo = progression;
    final standings = r.standings;
    if (repo == null || r.phase != RoomPhase.finished || standings == null) {
      return;
    }
    if (r.matchNo == _claimedMatch) return;
    final mine = standings.firstWhereOrNull((s) => s.uid == myUid);
    if (mine == null) return;
    _claimedMatch = r.matchNo;
    reward.value = const RewardSaving();
    final outcome = MatchOutcome(
      kind: MatchKind.room,
      score: mine.score,
      correct: mine.correctCount,
      questions: r.settings.questionCount,
      bestStreak: _bestRun.clamp(0, mine.correctCount),
      won: standings.length >= 2 && standings.first.uid == myUid,
      roomId: r.id,
      matchNo: r.matchNo,
    );
    unawaited(
      claimMatchReward(repo, outcome).then((s) {
        if (!isClosed) reward.value = s;
      }),
    );
  }

  void _markLost() {
    _stopPresence();
    lost.value = true;
  }

  Future<Result<void>> toggleReady() async {
    final current = me?.ready ?? false;
    busy.value = true;
    final r = await _rooms.setReady(roomId, ready: !current);
    busy.value = false;
    return r;
  }

  Future<Result<void>> start() async {
    busy.value = true;
    final r = await _rooms.start(roomId);
    busy.value = false;
    return r;
  }

  Future<Result<void>> rematch() async {
    busy.value = true;
    final r = await _rooms.rematch(roomId);
    busy.value = false;
    return r;
  }

  /// Leaves the room and returns to Home. Leaving locally always succeeds;
  /// if the server call fails the room drops us when it expires.
  Future<void> leave() async {
    _leaving = true;
    final r = await _rooms.leave(roomId);
    if (r case Err(failure: NetworkFailure())) {
      // Best effort: nothing else to do offline.
    }
    exitToHome();
  }

  /// Back to Home and dispose this controller once the room screens are
  /// gone (they still read it during the exit transition).
  void exitToHome() {
    _leaving = true;
    _stopPresence();
    unawaited(_roomSub?.cancel());
    unawaited(_memberSub?.cancel());
    if (navigate) Get.until((route) => route.isFirst);
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (Get.isRegistered<RoomSessionController>() &&
          identical(Get.find<RoomSessionController>(), this)) {
        Get.delete<RoomSessionController>(force: true);
      }
    });
  }

  Future<void> copyCode() =>
      Clipboard.setData(ClipboardData(text: room.value?.code ?? ''));

  Future<void> shareCode(String message) =>
      SharePlus.instance.share(ShareParams(text: message));

  @override
  void onClose() {
    _stopPresence();
    unawaited(_roomSub?.cancel());
    unawaited(_memberSub?.cancel());
    super.onClose();
  }
}

/// Registers a session for [ref] and opens the lobby.
void enterRoom({
  required RoomsRepository rooms,
  required RoomRef ref,
  required String myUid,
}) {
  if (Get.isRegistered<RoomSessionController>()) {
    Get.delete<RoomSessionController>(force: true);
  }
  Get.put(
    RoomSessionController(
      rooms: rooms,
      roomId: ref.roomId,
      myUid: myUid,
      progression: Get.isRegistered<ProgressionRepository>()
          ? Get.find<ProgressionRepository>()
          : null,
      clock: Get.isRegistered<Clock>() ? Get.find<Clock>() : null,
    ),
    permanent: true,
  );
  unawaited(Get.offNamed<void>(AppRoutes.lobby));
}
