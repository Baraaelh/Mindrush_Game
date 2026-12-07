import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_segmented_control.dart';
import '../../../shared/widgets/player_row.dart';
import '../../rewards/presentation/widgets/reward_widgets.dart';
import '../domain/leaderboard.dart';
import 'leaderboard_controller.dart';

/// Leaderboard tab: weekly and all-time, podium, list, and the player's own
/// row pinned at the bottom when they are not in view.
class LeaderboardPage extends GetView<LeaderboardController> {
  const LeaderboardPage({required this.onPlay, super.key});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Obx(() {
      final period = controller.period.value;
      final state = controller.boards[period]!;
      final weekly = period == LeaderboardPeriod.weekly;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MrSpace.s5,
              MrSpace.s4,
              MrSpace.s5,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.navLeaderboard,
                  style: t.titleLg.copyWith(color: c.ink),
                ),
                const SizedBox(height: MrSpace.s4),
                MrSegmentedControl<LeaderboardPeriod>(
                  segments: [
                    MrSegment(
                      value: LeaderboardPeriod.weekly,
                      label: l10n.periodWeekly,
                    ),
                    MrSegment(
                      value: LeaderboardPeriod.allTime,
                      label: l10n.periodAllTime,
                    ),
                  ],
                  selected: period,
                  onChanged: controller.select,
                ),
                const SizedBox(height: MrSpace.s3),
                Text(
                  weekly
                      ? l10n.resetsIn(
                          formatCountdown(l10n, controller.untilWeekEnds),
                        )
                      : l10n.allTimeSubtitle,
                  style: t.caption.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: MrSpace.s3),
              ],
            ),
          ),
          Expanded(
            child: switch (state) {
              BoardLoading() => const _Skeleton(),
              BoardFailed() => _Message(
                icon: Icons.cloud_off_rounded,
                title: l10n.loadFailed,
                action: l10n.tryAgain,
                onAction: controller.reload,
              ),
              BoardLoaded(:final view) when view.isEmpty => _Message(
                icon: Icons.emoji_events_outlined,
                title: weekly
                    ? l10n.leaderboardEmptyWeekTitle
                    : l10n.leaderboardEmptyTitle,
                body: weekly
                    ? l10n.leaderboardEmptyWeekBody
                    : l10n.leaderboardEmptyBody,
                action: l10n.buttonPlayNow,
                onAction: onPlay,
              ),
              BoardLoaded(:final view) => _Board(
                view: view,
                myUid: controller.myUid,
                onRefresh: controller.reload,
              ),
            },
          ),
        ],
      );
    });
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.view,
    required this.myUid,
    required this.onRefresh,
  });

  final LeaderboardView view;
  final String? myUid;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final top = view.top;
    final me = view.me;
    final meInList = top.any((e) => e.uid == myUid);
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MrSpace.s5,
                MrSpace.s2,
                MrSpace.s5,
                MrSpace.s4,
              ),
              children: [
                _Podium(top: top.take(3).toList(), myUid: myUid),
                const SizedBox(height: MrSpace.s4),
                for (var i = 3; i < top.length; i++) ...[
                  PlayerRow(
                    rank: i + 1,
                    name: top[i].name,
                    meta: l10n.levelLabel(top[i].level),
                    score: top[i].score,
                    avatar: top[i].avatar,
                    frame: top[i].frame,
                    isMe: top[i].uid == myUid,
                  ),
                  const SizedBox(height: MrSpace.s2),
                ],
              ],
            ),
          ),
        ),
        if (me != null && !meInList && view.myRank != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgBase,
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MrSpace.s5,
                MrSpace.s3,
                MrSpace.s5,
                MrSpace.s3,
              ),
              child: PlayerRow(
                key: const Key('my-rank-row'),
                rank: view.myRank!,
                name: me.name,
                meta: l10n.levelLabel(me.level),
                score: me.score,
                avatar: me.avatar,
                frame: me.frame,
                isMe: true,
              ),
            ),
          ),
      ],
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.myUid});

  final List<LeaderboardEntry> top;
  final String? myUid;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    // On screen: 2nd, 1st, 3rd (the Row mirrors in RTL).
    final slots = [
      if (top.length > 1) (top[1], 2),
      (top[0], 1),
      if (top.length > 2) (top[2], 3),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (e, rank) in slots)
          Expanded(
            child: _Pillar(
              entry: e,
              rank: rank,
              isMe: e.uid == myUid,
              height: switch (rank) {
                1 => 88.0,
                2 => 64.0,
                _ => 48.0,
              },
              color: switch (rank) {
                1 => c.coin,
                2 => c.rankSilver,
                _ => c.rankBronze,
              },
            ),
          ),
      ],
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar({
    required this.entry,
    required this.rank,
    required this.isMe,
    required this.height,
    required this.color,
  });

  final LeaderboardEntry entry;
  final int rank;
  final bool isMe;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
      child: Column(
        children: [
          if (rank == 1) Icon(Icons.workspace_premium_rounded, color: c.coin),
          MrAvatar(
            avatar: entry.avatar,
            frame: entry.frame,
            size: rank == 1 ? 68 : 54,
            ring: rank == 1 ? c.coin : (isMe ? c.primary400 : null),
          ),
          const SizedBox(height: MrSpace.s1),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.label.copyWith(color: c.ink),
          ),
          Text(
            formatInt(entry.score),
            textDirection: TextDirection.ltr,
            style: t.button.copyWith(
              fontFamily: MrFonts.display,
              color: rank == 1 ? c.coin : c.inkMuted,
            ),
          ),
          const SizedBox(height: MrSpace.s1),
          Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isMe ? c.primaryTint : c.surface200,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(MrRadius.md),
              ),
              border: Border(top: BorderSide(color: color, width: 3)),
            ),
            child: Text('$rank', style: t.numeric.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return ListView(
      key: const Key('leaderboard-loading'),
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MrSpace.s5),
      children: [
        for (var i = 0; i < 7; i++) ...[
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: c.surface100,
              borderRadius: BorderRadius.circular(MrRadius.md),
            ),
          ),
          const SizedBox(height: MrSpace.s2),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
    this.body,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(MrSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: c.inkMuted),
            const SizedBox(height: MrSpace.s3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: t.titleMd.copyWith(color: c.ink),
            ),
            if (body != null) ...[
              const SizedBox(height: MrSpace.s2),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: t.body.copyWith(color: c.inkMuted),
              ),
            ],
            const SizedBox(height: MrSpace.s5),
            MrButton(label: action, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}
