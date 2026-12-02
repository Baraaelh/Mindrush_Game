import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/config/app_settings_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../../game/domain/entities/game_config.dart';

class HomeController extends GetxController {
  HomeController({required this._settings, required this.session});

  final AppSettingsController _settings;
  final SessionController session;

  void quickPlay() => Get.toNamed<void>(
    AppRoutes.game,
    arguments: GameConfig.quickPlay(
      languageCode: _settings.locale.value.languageCode,
    ),
  );

  void chooseCategory() => Get.toNamed<void>(AppRoutes.categories);
}
