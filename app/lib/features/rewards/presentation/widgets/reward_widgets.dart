import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/material.dart';
import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/mr_button.dart';
import '../../../../shared/widgets/xp_bar.dart';
import '../../../profile/presentation/profile_page.dart' show CoinIcon;
import '../../domain/progression.dart';
import '../../domain/reward_planner.dart';

String missionTitle(AppLocalizations l10n, String id) => switch (id) {
  'correct15' => l10n.missionCorrect15,
  'play3' => l10n.missionPlay3,
  'streak5' => l10n.missionStreak5,
  'roomWin1' => l10n.missionRoomWin1,
  _ => id,
};

/// "7h 12m", or "2d 14h" for longer waits.
String formatCountdown(AppLocalizations l10n, Duration d) {
  final minutes = d.inMinutes < 1 ? 1 : d.inMinutes;
  if (minutes >= 24 * 60) {
    return l10n.durationDaysHours(
      minutes ~/ (24 * 60),
      minutes % (24 * 60) ~/ 60,
    );
  }
  return l10n.durationHoursMinutes(minutes ~/ 60, minutes % 60);
}

/// "+50 XP" and "+30 (coin)" side by side.
class RewardAmounts extends StatelessWidget {
  const RewardAmounts({required this.xp, required this.coins, super.key});

  final int xp;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final digits = t.label.copyWith(fontFamily: MrFonts.display);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (xp > 0) ...[
          Text(
            context.l10n.xpGain(xp),
            textDirection: TextDirection.ltr,
            style: digits.copyWith(color: c.secondary400),
          ),
          const SizedBox(width: MrSpace.s3),
        ],
        const CoinIcon(size: 16),
        const SizedBox(width: 4),
        Text(
          '+${formatInt(coins)}',
          textDirection: TextDirection.ltr,
          style: digits.copyWith(color: c.coin),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.highlight = false});

  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Container(
      padding: const EdgeInsetsDirectional.all(MrSpace.s4),
      decoration: BoxDecoration(
        color: highlight ? c.primaryTint : c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.lg),
        border: Border.all(color: highlight ? c.primary400 : c.borderSubtle),
      ),
      child: child,
    );
  }
}

/// One daily mission: title, progress, reward and its claim state.
class MissionTile extends StatelessWidget {
  const MissionTile({
    required this.mission,
    required this.progress,
    required this.onClaim,
    this.busy = false,
    super.key,
  });

  final Mission mission;
  final DayProgress progress;
  final VoidCallback onClaim;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final value = progress.valueOf(mission.metric).clamp(0, mission.target);
    final claimable = progress.canClaim(mission);
    final claimed = progress.isClaimed(mission);
    return Opacity(
      opacity: claimed ? 0.6 : 1,
      child: _Card(
        highlight: claimable,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    missionTitle(l10n, mission.id),
                    style: t.titleMd.copyWith(color: c.ink, fontSize: 16),
                  ),
                ),
                const SizedBox(width: MrSpace.s2),
                Text(
                  '$value/${mission.target}',
                  textDirection: TextDirection.ltr,
                  style: t.label.copyWith(color: c.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: MrSpace.s2),
            ClipRRect(
              borderRadius: BorderRadius.circular(MrRadius.pill),
              child: LinearProgressIndicator(
                value: value / mission.target,
                minHeight: 6,
                backgroundColor: c.surface300,
                color: claimed || claimable ? c.success : c.primary400,
              ),
            ),
            const SizedBox(height: MrSpace.s3),
            Row(
              children: [
                RewardAmounts(xp: mission.xp, coins: mission.coins),
                const Spacer(),
                if (claimable)
                  MrButton(
                    key: Key('claim-${mission.id}'),
                    label: l10n.claim,
                    size: MrButtonSize.small,
                    onPressed: busy ? null : onClaim,
                  )
                else if (claimed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_rounded, size: 16, color: c.success),
                      const SizedBox(width: 4),
                      Text(
                        l10n.claimed,
                        style: t.label.copyWith(color: c.success),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Daily reward: today's coins and a claim button, or tomorrow's day.
/// [showDays] adds the 7-day strip (Missions screen).
class DailyRewardCard extends StatelessWidget {
  const DailyRewardCard({
    required this.streak,
    required this.today,
    required this.onClaim,
    this.busy = false,
    this.showDays = false,
    super.key,
  });

  final DailyStreak streak;
  final int today;
  final VoidCallback onClaim;
  final bool busy;
  final bool showDays;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final ready = streak.canClaim(today);
    final day = streak.shownDay(today);
    final subtitle = ready
        ? (showDays
              ? l10n.dailyRewardReady(day, streak.coinsFor(today))
              : l10n.dailyRewardShort(day, streak.coinsFor(today)))
        : l10n.dailyRewardClaimed(day, day % 7 + 1);
    return _Card(
      highlight: ready,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.surface200,
                  borderRadius: BorderRadius.circular(MrRadius.md),
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: c.coin,
                  size: MrSize.iconMd,
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dailyRewardTitle,
                      style: t.titleMd.copyWith(color: c.ink, fontSize: 16),
                    ),
                    Text(
                      subtitle,
                      style: t.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MrSpace.s2),
              if (ready)
                MrButton(
                  key: const Key('claim-daily'),
                  label: l10n.claim,
                  size: MrButtonSize.small,
                  onPressed: busy ? null : onClaim,
                )
              else
                Icon(Icons.check_circle_rounded, color: c.success),
            ],
          ),
          if (showDays) ...[
            const SizedBox(height: MrSpace.s4),
            Row(
              children: [
                for (var d = 1; d <= 7; d++) ...[
                  if (d > 1) const SizedBox(width: 6),
                  Expanded(
                    child: _DayCell(
                      day: d,
                      coins: RewardRules.dailyCoins[d - 1],
                      done: ready ? d < day : d <= day,
                      current: d == day,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.coins,
    required this.done,
    required this.current,
  });

  final int day;
  final int coins;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(vertical: MrSpace.s2),
      decoration: BoxDecoration(
        color: done ? c.surface300 : c.surface200,
        borderRadius: BorderRadius.circular(MrRadius.sm),
        border: Border.all(
          color: current ? c.coin : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              context.l10n.dayNumber(day),
              style: t.caption.copyWith(color: c.inkMuted, fontSize: 10),
            ),
          ),
          const SizedBox(height: 2),
          done
              ? Icon(Icons.check_rounded, size: 16, color: c.success)
              : FittedBox(
                  child: Text(
                    '$coins',
                    style: t.label.copyWith(
                      fontFamily: MrFonts.display,
                      color: c.coin,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

/// Reward reveal after a claim: amounts, the level bar and Collect.
Future<void> showRewardReveal(
  BuildContext context, {
  required String title,
  required String subtitle,
  required RewardGrant grant,
}) {
  final l10n = context.l10n;
  final c = context.mrColors;
  final t = context.mrText;
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: c.surface100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MrRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MrSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.auto_awesome_rounded, color: c.coin, size: 40),
            const SizedBox(height: MrSpace.s3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: t.titleLg.copyWith(color: c.ink),
            ),
            const SizedBox(height: MrSpace.s1),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s5),
            Row(
              children: [
                if (grant.xp > 0) ...[
                  Expanded(
                    child: _Amount(
                      value: '+${formatInt(grant.xp)}',
                      label: l10n.xpLabel,
                      color: c.secondary400,
                    ),
                  ),
                  const SizedBox(width: MrSpace.s3),
                ],
                Expanded(
                  child: _Amount(
                    value: '+${formatInt(grant.coins)}',
                    label: l10n.coinsLabel,
                    color: c.coin,
                  ),
                ),
              ],
            ),
            if (grant.xp > 0) ...[
              const SizedBox(height: MrSpace.s5),
              XpBar(
                level: grant.after.level,
                current: grant.after.xpIntoLevel,
                total: grant.after.xpForLevel,
                gained: grant.leveledUp
                    ? grant.after.xpIntoLevel
                    : grant.xp.clamp(0, grant.after.xpIntoLevel),
                compact: true,
              ),
            ],
            if (grant.leveledUp) ...[
              const SizedBox(height: MrSpace.s3),
              Text(
                l10n.levelUp(grant.after.level),
                textAlign: TextAlign.center,
                style: t.label.copyWith(color: c.success),
              ),
            ],
            const SizedBox(height: MrSpace.s5),
            MrButton(
              label: l10n.collect,
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(vertical: MrSpace.s3),
      decoration: BoxDecoration(
        color: c.surface200,
        borderRadius: BorderRadius.circular(MrRadius.md),
      ),
      child: Column(
        children: [
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: t.numeric.copyWith(fontSize: 28, color: color),
          ),
          Text(label, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}
