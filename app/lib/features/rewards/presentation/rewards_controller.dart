import 'package:get/get.dart';

import '../../../core/clock/clock.dart';
import '../../../core/errors/result.dart';
import '../../auth/presentation/session_controller.dart';
import '../../profile/domain/player_profile.dart';
import '../domain/progression.dart';
import '../domain/progression_repository.dart';
import '../domain/reward_planner.dart';

/// Daily reward and daily missions for Home and the Missions screen.
/// State comes from the profile stream; claims go through the repository.
class RewardsController extends GetxController {
  RewardsController({
    required this.session,
    required this._progression,
    required this._clock,
  });

  final SessionController session;
  final ProgressionRepository _progression;
  final Clock _clock;

  /// `daily` or a mission id while that claim runs.
  final busy = RxnString();

  DateTime get now => _clock.now();
  int get today => GameCalendar.dayOf(now);

  PlayerProfile? get profile => session.profile.value;

  DayProgress get progress =>
      profile?.today.forDay(today) ?? DayProgress(day: today);

  DailyStreak get daily => profile?.daily ?? const DailyStreak();

  bool get dailyReady => profile != null && daily.canClaim(today);

  Duration get untilDayEnds => GameCalendar.nextDayStart(now).difference(now);

  /// The mission to show on Home: one ready to claim, else the first one in
  /// progress, else null when all are claimed.
  Mission? get featured {
    final p = progress;
    return Mission.catalog.firstWhereOrNull(p.canClaim) ??
        Mission.catalog.firstWhereOrNull((m) => !p.isDone(m));
  }

  int get claimableCount =>
      Mission.catalog.where(progress.canClaim).length + (dailyReady ? 1 : 0);

  Future<Result<RewardGrant>> claimDaily() =>
      _guard('daily', _progression.claimDaily);

  Future<Result<RewardGrant>> claimMission(String id) =>
      _guard(id, () => _progression.claimMission(id));

  Future<Result<RewardGrant>> _guard(
    String key,
    Future<Result<RewardGrant>> Function() claim,
  ) async {
    busy.value = key;
    try {
      return await claim();
    } finally {
      busy.value = null;
    }
  }
}
