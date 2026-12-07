import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/material.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/xp_bar.dart';
import '../../../profile/presentation/profile_page.dart' show CoinIcon;
import '../reward_status.dart';

/// "Rewards" card on the results screens: XP and coins earned, the level bar
/// with the gain, and a level-up line.
class RewardSummary extends StatelessWidget {
  const RewardSummary({required this.status, super.key});

  final RewardStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final s = status;
    return Container(
      key: const Key('reward-summary'),
      padding: const EdgeInsetsDirectional.all(MrSpace.s4),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.lg),
        border: Border.all(color: c.borderSubtle),
      ),
      child: switch (s) {
        RewardSaving() => Row(
          children: [
            SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.primary300,
              ),
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Text(
                l10n.rewardSaving,
                style: t.label.copyWith(color: c.inkMuted),
              ),
            ),
          ],
        ),
        RewardOffline() || RewardFailed() => Row(
          children: [
            Icon(Icons.cloud_off_rounded, size: 20, color: c.inkMuted),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Text(
                s is RewardOffline ? l10n.rewardOffline : l10n.rewardFailed,
                style: t.label.copyWith(color: c.inkMuted),
              ),
            ),
          ],
        ),
        RewardGranted(:final grant, :final capped) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.rewardsTitle,
                    style: t.titleMd.copyWith(color: c.ink),
                  ),
                ),
                Text(
                  l10n.xpGain(grant.xp),
                  textDirection: TextDirection.ltr,
                  style: t.button.copyWith(
                    fontFamily: MrFonts.display,
                    color: c.secondary400,
                  ),
                ),
                const SizedBox(width: MrSpace.s3),
                const CoinIcon(),
                const SizedBox(width: 4),
                Text(
                  '+${formatInt(grant.coins)}',
                  textDirection: TextDirection.ltr,
                  style: t.button.copyWith(
                    fontFamily: MrFonts.display,
                    color: c.coin,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MrSpace.s3),
            XpBar(
              level: grant.after.level,
              current: grant.after.xpIntoLevel,
              total: grant.after.xpForLevel,
              gained: grant.leveledUp
                  ? grant.after.xpIntoLevel
                  : grant.xp.clamp(0, grant.after.xpIntoLevel),
              compact: true,
            ),
            if (grant.leveledUp) ...[
              const SizedBox(height: MrSpace.s3),
              Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: c.success, size: 20),
                  const SizedBox(width: MrSpace.s2),
                  Expanded(
                    child: Text(
                      l10n.levelUp(grant.after.level),
                      style: t.label.copyWith(color: c.success),
                    ),
                  ),
                ],
              ),
            ],
            if (capped) ...[
              const SizedBox(height: MrSpace.s2),
              Text(
                l10n.dailyXpCapReached,
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ],
        ),
      },
    );
  }
}
