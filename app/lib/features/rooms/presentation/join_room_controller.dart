import 'package:get/get.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/rooms_repository.dart';
import 'room_session_controller.dart';

class JoinRoomController extends GetxController {
  JoinRoomController({required this._rooms, required this._session});

  final RoomsRepository _rooms;
  final SessionController _session;

  static const codeLength = 6;
  static final _allowed = RegExp('[^ABCDEFGHJKMNPQRSTUVWXYZ23456789]');

  final code = ''.obs;
  final joining = false.obs;
  final failure = Rxn<Failure>();

  bool get complete => code.value.length == codeLength;

  /// Keeps only valid code characters, uppercased, max 6.
  void setCode(String input) {
    final cleaned = input.toUpperCase().replaceAll(_allowed, '');
    code.value = cleaned.length > codeLength
        ? cleaned.substring(0, codeLength)
        : cleaned;
    failure.value = null;
  }

  Future<void> join() async {
    if (!complete || joining.value) return;
    joining.value = true;
    failure.value = null;
    final r = await _rooms.join(code.value);
    joining.value = false;
    switch (r) {
      case Ok(:final value):
        final uid = _session.user.value?.uid;
        if (uid != null) enterRoom(rooms: _rooms, ref: value, myUid: uid);
      case Err(failure: final f):
        failure.value = f;
    }
  }
}
