import 'package:get/get.dart';

import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../core/events/domain_event.dart';

/// App-lifetime dependencies. This and the other Bindings are the only places
/// that register objects with GetX; everything else receives dependencies
/// through constructors (BRD 10.1).
class InitialBinding extends Bindings {
  InitialBinding({required this.settings});

  final AppSettingsController settings;

  @override
  void dependencies() {
    Get
      ..put<AppSettingsController>(settings, permanent: true)
      ..put<Clock>(ServerSyncedClock(), permanent: true)
      ..put<EventBus>(EventBus(), permanent: true);
  }
}
