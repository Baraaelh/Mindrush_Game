import 'package:get/get.dart';

import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/home/presentation/home_controller.dart';
import '../../features/home/presentation/shell_controller.dart';
import '../../features/leaderboard/domain/leaderboard.dart';
import '../../features/leaderboard/presentation/leaderboard_controller.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_controller.dart';
import '../../features/rewards/domain/progression_repository.dart';
import '../../features/rewards/presentation/rewards_controller.dart';
import '../../features/shop/presentation/shop_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get
      ..lazyPut<ShellController>(ShellController.new)
      ..lazyPut<RewardsController>(
        () => RewardsController(
          session: Get.find<SessionController>(),
          progression: Get.find<ProgressionRepository>(),
          clock: Get.find<Clock>(),
        ),
        fenix: true,
      )
      ..lazyPut<LeaderboardController>(
        () => LeaderboardController(
          repo: Get.find<LeaderboardRepository>(),
          session: Get.find<SessionController>(),
          clock: Get.find<Clock>(),
        ),
        fenix: true,
      )
      ..lazyPut<HomeController>(
        () => HomeController(
          settings: Get.find<AppSettingsController>(),
          session: Get.find<SessionController>(),
          rewards: Get.find<RewardsController>(),
          leaderboard: Get.find<LeaderboardController>(),
          shell: Get.find<ShellController>(),
        ),
      )
      ..lazyPut<ShopController>(
        () => ShopController(
          session: Get.find<SessionController>(),
          profiles: Get.find<ProfileRepository>(),
        ),
        fenix: true,
      )
      ..lazyPut<ProfileController>(
        () => ProfileController(session: Get.find<SessionController>()),
        fenix: true,
      );
  }
}
