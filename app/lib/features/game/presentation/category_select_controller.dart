import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/config/app_settings_controller.dart';
import '../domain/entities/category.dart';
import '../domain/entities/game_config.dart';

class CategorySelectController extends GetxController {
  CategorySelectController({required this._settings});

  final AppSettingsController _settings;

  final selected = Rxn<Category>();
  final difficulty = Difficulty.medium.obs;

  void toggle(Category c) => selected.value = selected.value == c ? null : c;

  GameConfig? get pendingConfig => selected.value == null
      ? null
      : GameConfig(
          languageCode: _settings.locale.value.languageCode,
          category: selected.value,
          difficulty: difficulty.value,
        );

  void start() {
    final cfg = pendingConfig;
    if (cfg == null) return;
    Get.toNamed<void>(AppRoutes.game, arguments: cfg);
  }
}
