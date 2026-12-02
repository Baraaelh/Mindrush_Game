import 'package:get/get.dart';

import '../../features/auth/presentation/onboarding_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/gallery/presentation/gallery_page.dart';
import '../../features/game/presentation/category_select_page.dart';
import '../../features/game/presentation/game_page.dart';
import '../../features/game/presentation/solo_results_page.dart';
import '../../features/home/presentation/shell_page.dart';
import '../../features/settings/presentation/info_pages.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../bindings/account_bindings.dart';
import '../bindings/gallery_binding.dart';
import '../bindings/game_bindings.dart';
import '../bindings/shell_binding.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      binding: OnboardingBinding(),
    ),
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
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.privacy,
      page: () => const PrivacyPage(),
      binding: SettingsBinding(),
    ),
    GetPage(name: AppRoutes.help, page: () => const HelpPage()),
  ];
}
