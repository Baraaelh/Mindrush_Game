import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/config/app_settings_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../../game/domain/entities/game_config.dart';
import '../../leaderboard/presentation/leaderboard_controller.dart';
import '../../rewards/presentation/rewards_controller.dart';
import 'shell_controller.dart';

class HomeController extends GetxController {
  HomeController({
    required this._settings,
    required this.session,
    required this.rewards,
    required this.leaderboard,
    required this._shell,
  });

  final AppSettingsController _settings;
  final SessionController session;
  final RewardsController rewards;
  final LeaderboardController leaderboard;
  final ShellController _shell;

  void openMissions() => Get.toNamed<void>(AppRoutes.missions);

  void openLeaderboard() => _shell.select(1);

  void quickPlay() => Get.toNamed<void>(
    AppRoutes.game,
    arguments: GameConfig.quickPlay(
      languageCode: _settings.locale.value.languageCode,
    ),
  );

  void chooseCategory() => Get.toNamed<void>(AppRoutes.categories);
}
