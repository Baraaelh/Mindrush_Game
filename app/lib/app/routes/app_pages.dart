import 'package:get/get.dart';

import '../../features/gallery/presentation/gallery_page.dart';
import '../../features/game/presentation/category_select_page.dart';
import '../../features/game/presentation/game_page.dart';
import '../../features/game/presentation/solo_results_page.dart';
import '../../features/home/presentation/shell_page.dart';
import '../bindings/gallery_binding.dart';
import '../bindings/game_bindings.dart';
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
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategorySelectPage(),
      binding: CategorySelectBinding(),
    ),
    GetPage(
      name: AppRoutes.game,
      page: () => const GamePage(),
      binding: GameBinding(),
    ),
    GetPage(
      name: AppRoutes.results,
      page: () => const SoloResultsPage(),
      binding: SoloResultsBinding(),
    ),
  ];
}
