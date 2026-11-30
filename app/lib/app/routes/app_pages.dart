import 'package:get/get.dart';

import '../../features/gallery/presentation/gallery_page.dart';
import '../../features/home/presentation/shell_page.dart';
import '../bindings/gallery_binding.dart';
import '../bindings/shell_binding.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.shell,
      page: () => const ShellPage(),
      binding: ShellBinding(),
    ),
    GetPage(
      name: AppRoutes.gallery,
      page: () => const GalleryPage(),
      binding: GalleryBinding(),
    ),
  ];
}
