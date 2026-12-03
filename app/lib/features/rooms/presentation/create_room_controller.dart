import 'package:get/get.dart';

import '../../../core/config/app_settings_controller.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../auth/presentation/session_controller.dart';
import '../../game/domain/entities/category.dart';
import '../domain/room.dart';
import '../domain/rooms_repository.dart';
import 'room_session_controller.dart';

class CreateRoomController extends GetxController {
  CreateRoomController({
    required this._rooms,
    required this._settings,
    required this._session,
  });

  final RoomsRepository _rooms;
  final AppSettingsController _settings;
  final SessionController _session;

  final settings = const RoomSettings().obs;
  final creating = false.obs;
  final created = Rxn<RoomRef>();
  final failure = Rxn<Failure>();
  final copied = false.obs;

  void setQuestionCount(int n) =>
      settings.value = settings.value.copyWith(questionCount: n);

  void setCategory(Category? c) =>
      settings.value = settings.value.copyWith(category: () => c);

  void changeMaxPlayers(int delta) {
    final next = (settings.value.maxPlayers + delta).clamp(
      RoomSettings.minPlayers,
      RoomSettings.maxPlayersLimit,
    );
    settings.value = settings.value.copyWith(maxPlayers: next);
  }

  Future<void> create() async {
    if (creating.value) return;
    creating.value = true;
    failure.value = null;
    final r = await _rooms.create(
      settings.value,
      languageCode: _settings.locale.value.languageCode,
    );
    creating.value = false;
    switch (r) {
      case Ok(:final value):
        created.value = value;
      case Err(failure: final f):
        failure.value = f;
    }
  }

  void goToLobby() {
    final ref = created.value;
    final uid = _session.user.value?.uid;
    if (ref == null || uid == null) return;
    enterRoom(rooms: _rooms, ref: ref, myUid: uid);
  }
}
