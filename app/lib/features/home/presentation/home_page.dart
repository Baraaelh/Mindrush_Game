import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/player_row.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../../game/domain/entities/game_config.dart';
import '../../leaderboard/presentation/leaderboard_controller.dart';
import '../../profile/domain/player_profile.dart';
import '../../profile/presentation/profile_page.dart';
import '../../rewards/presentation/missions_page.dart';
import '../../rewards/presentation/widgets/reward_widgets.dart';
import '../../rooms/presentation/private_room_sheet.dart';
import 'home_controller.dart';

/// Home tab: profile and level, play actions, today's reward and mission,
/// and the weekly leaderboard teaser.
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    const defaults = GameConfig(languageCode: 'en');

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MrSpace.s5,
        MrSpace.s4,
        MrSpace.s5,
        MrSpace.s6,
      ),
      children: [
        Obx(() {
          final p = controller.session.profile.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  MrAvatar(
                    avatar: p?.avatar ?? AvatarKey.slash,
                    frame: p?.frame ?? FrameKey.none,
                    size: 52,
                    ring: c.primary400,
                  ),
                  const SizedBox(width: MrSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeWelcomeBack,
                          style: t.caption.copyWith(color: c.inkMuted),
                        ),
                        Text(
                          p?.displayName ?? l10n.homeGuestName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleMd.copyWith(color: c.ink),
                        ),
                      ],
                    ),
                  ),
                  if (p != null)
                    CoinPill(
                      coins: p.coins,
                      onTap: () => Get.toNamed<void>(AppRoutes.shop),
                    ),
                ],
              ),
              if (p != null) ...[
                const SizedBox(height: MrSpace.s4),
                XpBar(
                  level: p.level,
                  current: p.xp,
                  total: xpForLevel(p.level),
                ),
              ],
            ],
          );
        }),
        const SizedBox(height: MrSpace.s6),
        _QuickPlayCard(
          overline: l10n.quickPlayOverline(defaults.questionCount),
          title: l10n.quickPlayTitle,
          body: l10n.quickPlayBody(defaults.questionDuration.inSeconds),
          cta: l10n.buttonPlayNow,
          onPlay: controller.quickPlay,
        ),
        const SizedBox(height: MrSpace.s3),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ModeTile(
                  icon: Icons.track_changes_rounded,
                  title: l10n.chooseCategoryTitle,
                  subtitle: l10n.chooseCategorySubtitle,
                  onTap: controller.chooseCategory,
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: _ModeTile(
                  icon: Icons.group_outlined,
                  cyan: true,
                  title: l10n.privateRoomTitle,
                  subtitle: l10n.privateRoomSubtitle,
                  onTap: () => showPrivateRoomSheet(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: MrSpace.s6),
        _SectionHeader(
          title: l10n.todayTitle,
          action: l10n.allMissions,
          onAction: controller.openMissions,
        ),
        const SizedBox(height: MrSpace.s3),
        Obx(() {
          final rewards = controller.rewards;
          if (rewards.profile == null) return const SizedBox.shrink();
          final busy = rewards.busy.value != null;
          final featured = rewards.featured;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DailyRewardCard(
                streak: rewards.daily,
                today: rewards.today,
                busy: busy,
                onClaim: () => claimDailyWithReveal(context, rewards),
              ),
              if (featured != null) ...[
                const SizedBox(height: MrSpace.s3),
                MissionTile(
                  mission: featured,
                  progress: rewards.progress,
                  busy: busy,
                  onClaim: () =>
                      claimMissionWithReveal(context, rewards, featured),
                ),
              ],
            ],
          );
        }),
        const SizedBox(height: MrSpace.s6),
        _SectionHeader(
          title: l10n.weeklyLeaderboard,
          action: l10n.seeAll,
          onAction: controller.openLeaderboard,
        ),
        const SizedBox(height: MrSpace.s3),
        Obx(() {
          final board = controller.leaderboard;
          final state = board.weekly;
          if (state is! BoardLoaded) return const SizedBox.shrink();
          final view = state.view;
          if (view.isEmpty) {
            return Text(
              l10n.leaderboardEmptyWeekBody,
              style: t.body.copyWith(color: c.inkMuted),
            );
          }
          final top = view.top.take(3).toList();
          final me = view.me;
          final showMe = me != null && !top.any((e) => e.uid == me.uid);
          return Column(
            children: [
              for (var i = 0; i < top.length; i++) ...[
                PlayerRow(
                  rank: i + 1,
                  name: top[i].name,
                  meta: l10n.levelLabel(top[i].level),
                  score: top[i].score,
                  avatar: top[i].avatar,
                  frame: top[i].frame,
                  isMe: top[i].uid == board.myUid,
                ),
                const SizedBox(height: MrSpace.s2),
              ],
              if (showMe && view.myRank != null)
                PlayerRow(
                  rank: view.myRank!,
                  name: me.name,
                  meta: l10n.levelLabel(me.level),
                  score: me.score,
                  avatar: me.avatar,
                  frame: me.frame,
                  isMe: true,
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Row(
      children: [
        Expanded(
          child: Text(title, style: t.titleMd.copyWith(color: c.ink)),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(action, style: t.label.copyWith(color: c.primary300)),
        ),
      ],
    );
  }
}

class _QuickPlayCard extends StatelessWidget {
  const _QuickPlayCard({
    required this.overline,
    required this.title,
    required this.body,
    required this.cta,
    required this.onPlay,
  });

  final String overline;
  final String title;
  final String body;
  final String cta;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.all(MrSpace.s6),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.xl),
        border: Border.all(color: c.borderSubtle),
        boxShadow: context.mrElevation.e2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: c.secondary400,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                overline.toUpperCase(),
                style: t.overline.copyWith(color: c.secondary400),
              ),
            ],
          ),
          const SizedBox(height: MrSpace.s2),
          Text(title, style: t.displayLg.copyWith(fontSize: 28, color: c.ink)),
          const SizedBox(height: MrSpace.s2),
          Text(body, style: t.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s5),
          MrButton(
            label: cta,
            icon: Icons.bolt_rounded,
            expand: true,
            glow: true,
            onPressed: onPlay,
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.cyan = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool cyan;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: c.surface100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MrRadius.lg),
        side: BorderSide(color: c.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(MrRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MrSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cyan ? c.secondaryTint : c.primaryTint,
                      borderRadius: BorderRadius.circular(MrRadius.md),
                    ),
                    child: Icon(
                      icon,
                      size: MrSize.iconMd,
                      color: cyan ? c.secondary400 : c.primary300,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    rtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: c.ink,
                  ),
                ],
              ),
              const SizedBox(height: MrSpace.s3),
              Text(title, style: t.titleMd.copyWith(color: c.ink)),
              const SizedBox(height: 2),
              Text(subtitle, style: t.caption.copyWith(color: c.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
