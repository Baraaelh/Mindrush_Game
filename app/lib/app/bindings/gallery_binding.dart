import 'package:get/get.dart';

import '../../core/clock/clock.dart';
import '../../features/gallery/presentation/gallery_controller.dart';

class GalleryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GalleryController>(
      () => GalleryController(clock: Get.find<Clock>()),
    );
  }
}
