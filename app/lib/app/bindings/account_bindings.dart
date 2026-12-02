import 'package:get/get.dart';

import '../../core/config/app_settings_controller.dart';
import '../../features/auth/presentation/onboarding_controller.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/profile/presentation/profile_controller.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../app_services.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => OnboardingController(session: Get.find<SessionController>()),
    );
  }
}

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut(
        () => SettingsController(
          settings: Get.find<AppSettingsController>(),
          session: Get.find<SessionController>(),
          services: Get.find<AppServices>(),
        ),
        fenix: true,
      )
      ..lazyPut<ProfileController>(
        () => ProfileController(session: Get.find<SessionController>()),
        fenix: true,
      );
  }
}
