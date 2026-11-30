import 'package:get/get.dart';

import '../../features/home/presentation/shell_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShellController>(ShellController.new);
  }
}
