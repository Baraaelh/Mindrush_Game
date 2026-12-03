import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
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
  });

  final RoomsRepository _rooms;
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
      if (_seenRoom &&
          !_leaving &&
          ms.isNotEmpty &&
          !ms.any((m) => m.uid == myUid)) {
        _markLost();
      }
    });
  }

  void _onRoom(Room? r) {
    if (r == null) {
      if (_seenRoom && !_leaving) _markLost();
      return;
    }
    _seenRoom = true;
    final previous = room.value?.phase;
    room.value = r;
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

  void _markLost() {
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
    RoomSessionController(rooms: rooms, roomId: ref.roomId, myUid: myUid),
    permanent: true,
  );
  unawaited(Get.offNamed<void>(AppRoutes.lobby));
}
