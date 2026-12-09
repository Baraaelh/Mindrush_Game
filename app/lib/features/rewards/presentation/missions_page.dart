import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/audio/audio_controller.dart';
import '../../../core/audio/sounds.dart';
import '../../../core/errors/result.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../profile/presentation/profile_page.dart' show CoinPill;
import '../domain/progression.dart';
import '../domain/reward_planner.dart';
import 'rewards_controller.dart';
import 'widgets/reward_widgets.dart';

/// Daily reward with its 7-day strip, and today's missions.
class MissionsPage extends GetView<RewardsController> {
  const MissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final p = controller.profile;
          final progress = controller.progress;
          final busy = controller.busy.value;
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MrSpace.s4,
              MrSpace.s2,
              MrSpace.s5,
              MrSpace.s8,
            ),
            children: [
              Row(
                children: [
                  MrIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.backTooltip,
                    mirrorInRtl: true,
                    onPressed: () => Get.back<void>(),
                  ),
                  const SizedBox(width: MrSpace.s2),
                  Expanded(
                    child: Text(
                      l10n.missionsTitle,
                      style: t.titleMd.copyWith(color: c.ink),
                    ),
                  ),
                  if (p != null)
                    CoinPill(
                      coins: p.coins,
                      onTap: () => Get.toNamed<void>(AppRoutes.shop),
                    ),
                ],
              ),
              const SizedBox(height: MrSpace.s4),
              DailyRewardCard(
                streak: controller.daily,
                today: controller.today,
                busy: busy != null,
                showDays: true,
                onClaim: () => claimDailyWithReveal(context, controller),
              ),
              const SizedBox(height: MrSpace.s6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.dailyMissions,
                      style: t.titleMd.copyWith(color: c.ink),
                    ),
                  ),
                  Text(
                    l10n.resetsIn(
                      formatCountdown(l10n, controller.untilDayEnds),
                    ),
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
              const SizedBox(height: MrSpace.s3),
              for (final m in Mission.catalog) ...[
                MissionTile(
                  mission: m,
                  progress: progress,
                  busy: busy != null,
                  onClaim: () => claimMissionWithReveal(context, controller, m),
                ),
                const SizedBox(height: MrSpace.s3),
              ],
            ],
          );
        }),
      ),
    );
  }
}

Future<void> claimDailyWithReveal(
  BuildContext context,
  RewardsController controller,
) async {
  final l10n = context.l10n;
  final day = controller.daily.nextStreak(controller.today);
  final r = await controller.claimDaily();
  if (!context.mounted) return;
  await _reveal(
    context,
    r,
    title: l10n.dailyRewardTitle,
    subtitle: l10n.dayNumber(day),
  );
}

Future<void> claimMissionWithReveal(
  BuildContext context,
  RewardsController controller,
  Mission mission,
) async {
  final l10n = context.l10n;
  final r = await controller.claimMission(mission.id);
  if (!context.mounted) return;
  await _reveal(
    context,
    r,
    title: l10n.missionComplete,
    subtitle: missionTitle(l10n, mission.id),
  );
}

Future<void> _reveal(
  BuildContext context,
  Result<RewardGrant> r, {
  required String title,
  required String subtitle,
}) async {
  switch (r) {
    case Ok(:final value):
      Sounds.play(value.leveledUp ? Sfx.levelUp : Sfx.coin);
      await showRewardReveal(
        context,
        title: title,
        subtitle: subtitle,
        grant: value,
      );
    case Err():
      showMrToast(
        context,
        context.l10n.claimFailed,
        icon: Icons.error_outline_rounded,
      );
  }
}
