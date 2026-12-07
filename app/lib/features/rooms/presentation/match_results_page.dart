import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_chip.dart';
import '../../../shared/widgets/player_row.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../game/domain/entities/match_standing.dart';
import '../../rewards/presentation/widgets/reward_summary.dart';
import 'room_gone_view.dart';
import 'room_session_controller.dart';

class MatchResultsPage extends GetView<RoomSessionController> {
  const MatchResultsPage({super.key});

  static AvatarKey _avatar(String key) =>
      AvatarKey.values.asNameMap()[key] ?? AvatarKey.slash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Obx(() {
            if (controller.lost.value) {
              return RoomGoneView(onHome: controller.exitToHome);
            }
            final room = controller.room.value;
            final standings = room?.standings ?? const <MatchStanding>[];
            if (room == null || standings.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            final me = standings.firstWhereOrNull(
              (s) => s.uid == controller.myUid,
            );
            final rest = standings
                .where((s) => s.rank > 3 || standings.indexOf(s) > 2)
                .toList();
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      MrSpace.s5,
                      MrSpace.s4,
                      MrSpace.s5,
                      MrSpace.s4,
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.matchResultsTitle,
                              style: t.titleLg.copyWith(color: c.ink),
                            ),
                          ),
                          MrChip(
                            parts: [
                              room.code,
                              l10n.playersCountChip(standings.length),
                            ],
                            muted: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: MrSpace.s4),
                      _Podium(
                        top: standings.take(3).toList(),
                        myUid: controller.myUid,
                      ),
                      if (me != null) ...[
                        const SizedBox(height: MrSpace.s4),
                        _YourResult(
                          me: me,
                          total: standings.length,
                          rounds: room.roundCount,
                        ),
                        if (controller.progression != null) ...[
                          const SizedBox(height: MrSpace.s3),
                          RewardSummary(status: controller.reward.value),
                        ],
                      ],
                      const SizedBox(height: MrSpace.s3),
                      for (final s in rest) ...[
                        PlayerRow(
                          rank: s.rank,
                          name: s.displayName,
                          meta: l10n.correctOf(s.correctCount, room.roundCount),
                          score: s.score,
                          avatar: _avatar(s.avatarKey),
                          isMe: s.uid == controller.myUid,
                          flat: s.uid != controller.myUid,
                        ),
                        const SizedBox(height: MrSpace.s2),
                      ],
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: c.borderSubtle)),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      MrSpace.s5,
                      MrSpace.s4,
                      MrSpace.s5,
                      MrSpace.s3,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            MrButton(
                              label: l10n.homeButton,
                              icon: Icons.home_outlined,
                              variant: MrButtonVariant.secondary,
                              onPressed: controller.leave,
                            ),
                            const SizedBox(width: MrSpace.s3),
                            Expanded(
                              child: MrButton(
                                label: l10n.rematch,
                                icon: Icons.refresh_rounded,
                                expand: true,
                                glow: controller.isHost,
                                onPressed:
                                    controller.isHost && !controller.busy.value
                                    ? controller.rematch
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        if (!controller.isHost) ...[
                          const SizedBox(height: MrSpace.s2),
                          Text(
                            l10n.rematchWaiting,
                            style: t.caption.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.myUid});

  final List<MatchStanding> top;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    // Order on screen: 2nd, 1st, 3rd (mirrors in RTL with the Row).
    final order = [
      if (top.length > 1) top[1],
      top[0],
      if (top.length > 2) top[2],
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final s in order)
          Expanded(
            child: _Pillar(
              standing: s,
              height: s == top[0]
                  ? 96
                  : (top.length > 1 && s == top[1] ? 72 : 52),
              color: switch (top.indexOf(s)) {
                0 => c.coin,
                1 => c.rankSilver,
                _ => c.rankBronze,
              },
              isMe: s.uid == myUid,
            ),
          ),
      ],
    );
  }
}

class _Pillar extends StatelessWidget {
  const _Pillar({
    required this.standing,
    required this.height,
    required this.color,
    required this.isMe,
  });

  final MatchStanding standing;
  final double height;
  final Color color;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
      child: Column(
        children: [
          if (standing.rank == 1)
            Icon(Icons.workspace_premium_rounded, color: c.coin),
          MrAvatar(
            avatar: MatchResultsPage._avatar(standing.avatarKey),
            size: standing.rank == 1 ? 72 : 56,
            ring: standing.rank == 1 ? c.coin : (isMe ? c.primary400 : null),
          ),
          const SizedBox(height: MrSpace.s1),
          Text(
            standing.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.label.copyWith(color: c.ink),
          ),
          if (isMe)
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: c.primary600,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.youBadge.toUpperCase(),
                style: t.caption.copyWith(
                  fontSize: 10,
                  color: c.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Text(
            formatInt(standing.score),
            textDirection: TextDirection.ltr,
            style: t.button.copyWith(
              fontFamily: MrFonts.display,
              color: standing.rank == 1 ? c.coin : c.inkMuted,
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
            child: Text(
              '${standing.rank}',
              style: t.numeric.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _YourResult extends StatelessWidget {
  const _YourResult({
    required this.me,
    required this.total,
    required this.rounds,
  });

  final MatchStanding me;
  final int total;
  final int rounds;

  static String _ordinal(int n, String locale) {
    if (locale != 'en') return '$n';
    final mod100 = n % 100;
    final suffix = (mod100 >= 11 && mod100 <= 13)
        ? 'th'
        : switch (n % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$n$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.all(MrSpace.s5),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.xl),
        border: Border.all(color: c.borderSubtle),
        boxShadow: context.mrElevation.e2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.yourResult.toUpperCase(),
                      style: t.overline.copyWith(color: c.inkMuted),
                    ),
                    Text(
                      l10n.rankOf(_ordinal(me.rank, l10n.localeName), total),
                      style: t.titleLg.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatInt(me.score),
                    textDirection: TextDirection.ltr,
                    style: t.numeric.copyWith(fontSize: 36, color: c.ink),
                  ),
                  Text(
                    l10n.pointsLabel,
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: MrSpace.s4),
          StatTile(
            value: '${me.correctCount}/$rounds',
            label: l10n.statCorrect,
            valueColor: c.success,
          ),
          const SizedBox(height: MrSpace.s2),
          Text(l10n.practiceNote, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}
