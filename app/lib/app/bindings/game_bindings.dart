import 'package:get/get.dart';

import '../../core/audio/audio_controller.dart';

import '../../core/clock/clock.dart';
import '../../core/config/app_settings_controller.dart';
import '../../core/events/domain_event.dart';
import '../../features/game/domain/engine/local_game_engine.dart';
import '../../features/game/domain/entities/game_config.dart';
import '../../features/game/domain/entities/solo_result.dart';
import '../../features/game/domain/repositories/question_repository.dart';
import '../../features/game/domain/repositories/report_repository.dart';
import '../../features/game/domain/scoring/scoring_strategy.dart';
import '../../features/game/presentation/category_select_controller.dart';
import '../../features/game/presentation/game_controller.dart';
import '../../features/game/presentation/solo_results_controller.dart';
import '../../features/rewards/domain/progression_repository.dart';

class CategorySelectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () =>
          CategorySelectController(settings: Get.find<AppSettingsController>()),
    );
  }
}

/// Expects a [GameConfig] as the route argument.
class GameBinding extends Bindings {
  @override
  void dependencies() {
    final config = Get.arguments as GameConfig;
    Get.put(
      GameController(
        engine: LocalGameEngine(
          questions: Get.find<QuestionRepository>(),
          scoring: const StandardScoring(),
          clock: Get.find<Clock>(),
          events: Get.find<EventBus>(),
          config: config,
        ),
        reports: Get.find<ReportRepository>(),
        clock: Get.find<Clock>(),
        audio: Get.find<AudioController>(),
      ),
    );
  }
}

/// Expects a [SoloResult] as the route argument.
class SoloResultsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      SoloResultsController(
        result: Get.arguments as SoloResult,
        bestScores: Get.find<BestScoreRepository>(),
        progression: Get.find<ProgressionRepository>(),
      ),
    );
  }
}
