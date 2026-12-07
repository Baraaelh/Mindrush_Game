import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../rewards/domain/progression.dart';
import '../../rewards/domain/progression_repository.dart';
import '../../rewards/presentation/reward_status.dart';
import '../domain/entities/solo_result.dart';
import '../domain/repositories/question_repository.dart';

class SoloResultsController extends GetxController {
  SoloResultsController({
    required this.result,
    required this._bestScores,
    required this._progression,
  });

  final SoloResult result;
  final BestScoreRepository _bestScores;
  final ProgressionRepository _progression;

  final reward = Rx<RewardStatus>(const RewardSaving());

  /// Best score before this game, once loaded.
  final previousBest = Rxn<int>();
  final isNewBest = false.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(_loadBest());
    unawaited(_claim());
  }

  Future<void> _claim() async {
    reward.value = await claimMatchReward(
      _progression,
      MatchOutcome(
        kind: MatchKind.solo,
        score: result.score,
        correct: result.correctCount,
        questions: result.total,
        bestStreak: result.bestStreak,
      ),
    );
  }

  Future<void> _loadBest() async {
    final key = result.config.modeKey;
    final before = await _bestScores.best(key);
    previousBest.value = before;
    isNewBest.value =
        result.score > 0 && (before == null || result.score > before);
    await _bestScores.save(key, result.score);
  }

  void playAgain() =>
      Get.offNamed<void>(AppRoutes.game, arguments: result.config);

  void changeCategory() => Get.offNamed<void>(AppRoutes.categories);

  void home() => Get.until((route) => route.isFirst);
}
