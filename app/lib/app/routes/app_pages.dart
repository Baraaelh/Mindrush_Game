import 'package:get/get.dart';

import '../../features/auth/presentation/onboarding_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/gallery/presentation/gallery_page.dart';
import '../../features/game/presentation/category_select_page.dart';
import '../../features/game/presentation/game_page.dart';
import '../../features/game/presentation/solo_results_page.dart';
import '../../features/home/presentation/shell_page.dart';
import '../../features/rewards/presentation/missions_page.dart';
import '../../features/rooms/presentation/create_room_page.dart';
import '../../features/rooms/presentation/join_room_page.dart';
import '../../features/rooms/presentation/lobby_page.dart';
import '../../features/rooms/presentation/match_results_page.dart';
import '../../features/settings/presentation/info_pages.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/shop/presentation/shop_page.dart';
import '../bindings/account_bindings.dart';
import '../bindings/gallery_binding.dart';
import '../bindings/game_bindings.dart';
import '../bindings/room_bindings.dart';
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
    // Uses the RewardsController that ShellBinding registers.
    GetPage(name: AppRoutes.missions, page: () => const MissionsPage()),
    // Uses the ShopController that ShellBinding registers.
    GetPage(name: AppRoutes.shop, page: () => const ShopPage()),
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
    GetPage(
      name: AppRoutes.createRoom,
      page: () => const CreateRoomPage(),
      binding: CreateRoomBinding(),
    ),
    GetPage(
      name: AppRoutes.joinRoom,
      page: () => const JoinRoomPage(),
      binding: JoinRoomBinding(),
    ),
    // Room screens get their RoomSessionController from enterRoom().
    GetPage(name: AppRoutes.lobby, page: () => const LobbyPage()),
    GetPage(
      name: AppRoutes.roomGame,
      page: () => const GamePage(),
      binding: RoomGameBinding(),
    ),
    GetPage(name: AppRoutes.roomResults, page: () => const MatchResultsPage()),
  ];
}
