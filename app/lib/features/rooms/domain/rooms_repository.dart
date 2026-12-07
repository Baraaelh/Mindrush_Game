import '../../../core/errors/result.dart';
import 'room.dart';

/// Stable failure codes (RejectedFailure.code) from the room functions.
abstract final class RoomErrorCodes {
  static const notFound = 'room-not-found';
  static const full = 'room-full';
  static const expired = 'room-expired';
  static const alreadyStarted = 'already-started';
  static const notHost = 'not-host';
  static const notReady = 'not-ready';
  static const tooFewPlayers = 'too-few-players';
  static const lateSubmission = 'late-submission';
}

class RoomRef {
  const RoomRef({required this.roomId, required this.code});
  final String roomId;
  final String code;
}

class AdvanceResult {
  const AdvanceResult({required this.advanced, this.retryAfter});
  final bool advanced;
  final Duration? retryAfter;
}

/// Multiplayer rooms. Every change goes through trusted backend functions;
/// the client only listens to the state they publish (BRD 10.5).
abstract interface class RoomsRepository {
  Future<Result<RoomRef>> create(
    RoomSettings settings, {
    required String languageCode,
  });
  Future<Result<RoomRef>> join(String code);
  Future<Result<void>> leave(String roomId);
  Future<Result<void>> setReady(String roomId, {required bool ready});
  Future<Result<void>> start(String roomId);
  Future<Result<void>> submitAnswer({
    required String roomId,
    required int round,
    required int optionIndex,
    required Duration clientElapsed,
    required String clientActionId,
  });
  Future<Result<AdvanceResult>> advance(
    String roomId, {
    required int expectedVersion,
  });
  Future<Result<void>> rematch(String roomId);

  /// Marks the current player as present (see [RoomPresence]).
  Future<Result<void>> heartbeat(String roomId);

  /// Removes silent members ([RoomPresence.toRemove]). If the host is among
  /// them, the current player becomes host.
  Future<Result<void>> removeStale(String roomId, List<String> uids);

  /// Emits null if the room disappears or the user can no longer read it.
  Stream<Room?> watchRoom(String roomId);
  Stream<List<RoomMember>> watchMembers(String roomId);
}
