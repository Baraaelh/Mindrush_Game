import 'package:get/get.dart';

import '../../core/audio/audio_controller.dart';

import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../core/events/domain_event.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/game/domain/repositories/report_repository.dart';
import '../../features/game/presentation/game_controller.dart';
import '../../features/rooms/domain/remote_game_engine.dart';
import '../../features/rooms/domain/rooms_repository.dart';
import '../../features/rooms/presentation/create_room_controller.dart';
import '../../features/rooms/presentation/join_room_controller.dart';
import '../../features/rooms/presentation/room_session_controller.dart';

class CreateRoomBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CreateRoomController(
        rooms: Get.find<RoomsRepository>(),
        settings: Get.find<AppSettingsController>(),
        session: Get.find<SessionController>(),
      ),
    );
  }
}

class JoinRoomBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => JoinRoomController(
        rooms: Get.find<RoomsRepository>(),
        session: Get.find<SessionController>(),
      ),
    );
  }
}

/// The room game reuses GamePage with a server-driven engine. The room
/// session (registered by `enterRoom`) handles navigation between screens.
class RoomGameBinding extends Bindings {
  @override
  void dependencies() {
    final room = Get.find<RoomSessionController>();
    Get.put(
      GameController(
        engine: RemoteGameEngine(
          rooms: Get.find<RoomsRepository>(),
          clock: Get.find<Clock>(),
          events: Get.find<EventBus>(),
          roomId: room.roomId,
          myUid: room.myUid,
        ),
        reports: Get.find<ReportRepository>(),
        clock: Get.find<Clock>(),
        audio: Get.find<AudioController>(),
        navigateOnFinish: false,
        multiplayer: true,
        onQuit: room.leave,
      ),
    );
  }
}
