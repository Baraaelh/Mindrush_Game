import 'package:get/get.dart';

import '../../core/config/app_settings_controller.dart';
import '../../features/home/presentation/home_controller.dart';
import '../../features/home/presentation/shell_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut<ShellController>(ShellController.new)
      ..lazyPut<HomeController>(
        () => HomeController(settings: Get.find<AppSettingsController>()),
      );
  }
}
