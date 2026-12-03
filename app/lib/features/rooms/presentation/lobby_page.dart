import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/result.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_chip.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../game/presentation/category_visuals.dart';
import '../domain/room.dart';
import 'room_gone_view.dart';
import 'room_session_controller.dart';
import 'share.dart';

class LobbyPage extends GetView<RoomSessionController> {
  const LobbyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(controller.leave());
      },
      child: Scaffold(
        body: SafeArea(
          child: Obx(() {
            if (controller.lost.value) {
              return RoomGoneView(onHome: controller.exitToHome);
            }
            final room = controller.room.value;
            if (room == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final members = controller.members;
            final slots = room.settings.maxPlayers;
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
                      Text(
                        l10n.lobbyTitle,
                        style: t.titleMd.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: MrSpace.s4),
                      _CodeCard(code: room.code),
                      const SizedBox(height: MrSpace.s3),
                      Wrap(
                        spacing: MrSpace.s2,
                        runSpacing: MrSpace.s2,
                        children: [
                          MrChip(
                            parts: [
                              l10n.questionsChip(room.settings.questionCount),
                            ],
                            muted: true,
                          ),
                          MrChip(
                            parts: [
                              categoryLabel(room.settings.category, l10n),
                            ],
                            muted: true,
                          ),
                          MrChip(
                            parts: [
                              l10n.secondsEach(
                                room.settings.questionDuration.inSeconds,
                              ),
                            ],
                            muted: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: MrSpace.s5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.playersTitle,
                              style: t.titleMd.copyWith(color: c.ink),
                            ),
                          ),
                          Text(
                            '${members.length} / $slots',
                            textDirection: TextDirection.ltr,
                            style: t.label.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: MrSpace.s3),
                      for (final m in members) ...[
                        _MemberRow(
                          member: m,
                          isHost: m.uid == room.hostUid,
                          isMe: m.uid == controller.myUid,
                        ),
                        const SizedBox(height: MrSpace.s2),
                      ],
                      for (var i = members.length; i < slots; i++) ...[
                        const _EmptySlot(),
                        const SizedBox(height: MrSpace.s2),
                      ],
                    ],
                  ),
                ),
                const _LobbyFooter(),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _CodeCard extends GetView<RoomSessionController> {
  const _CodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MrSpace.s4,
        MrSpace.s3,
        MrSpace.s3,
        MrSpace.s3,
      ),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.lg),
        border: Border.all(color: c.borderSubtle),
        boxShadow: context.mrElevation.e1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.roomCodeLabel.toUpperCase(),
                  style: t.overline.copyWith(color: c.inkMuted),
                ),
                Text(
                  code,
                  textDirection: TextDirection.ltr,
                  style: t.numeric.copyWith(
                    fontSize: 24,
                    letterSpacing: 3,
                    color: c.ink,
                  ),
                ),
              ],
            ),
          ),
          MrIconButton(
            icon: Icons.copy_rounded,
            tooltip: l10n.copy,
            onPressed: () async {
              await controller.copyCode();
              if (context.mounted) showMrToast(context, l10n.codeCopied);
            },
          ),
          MrIconButton(
            icon: Icons.ios_share_rounded,
            tooltip: l10n.share,
            onPressed: () => sharePlus(l10n.shareMessage(code)),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.isHost,
    required this.isMe,
  });

  final RoomMember member;
  final bool isHost;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final ready = isHost || member.ready;
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MrSpace.s3,
        vertical: MrSpace.s2,
      ),
      decoration: BoxDecoration(
        color: isMe ? c.primaryTint : c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.md),
        border: Border.all(color: isMe ? c.primary400 : Colors.transparent),
      ),
      child: Row(
        children: [
          MrAvatar(
            avatar:
                AvatarKey.values.asNameMap()[member.avatarKey] ??
                AvatarKey.slash,
            ring: isMe ? c.primary400 : null,
          ),
          const SizedBox(width: MrSpace.s3),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  member.displayName,
                  style: t.body.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isHost)
                  _Badge(
                    icon: Icons.workspace_premium_outlined,
                    label: l10n.hostBadge,
                    color: c.coin,
                  ),
                if (isMe)
                  _Badge(
                    label: l10n.youBadge.toUpperCase(),
                    color: c.onPrimary,
                    bg: c.primary600,
                  ),
              ],
            ),
          ),
          if (!isHost)
            _Badge(
              icon: ready ? Icons.check_rounded : Icons.hourglass_empty_rounded,
              label: ready ? l10n.ready : l10n.notReady,
              color: ready ? c.success : c.inkMuted,
              bg: ready ? c.successTint : c.surface200,
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, this.icon, this.bg});

  final String label;
  final Color color;
  final IconData? icon;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(MrRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.mrText.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Container(
      height: 60,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MrSpace.s3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MrRadius.md),
        border: Border.all(color: c.borderStrong.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.borderStrong.withValues(alpha: 0.6)),
            ),
            child: Icon(Icons.add_rounded, color: c.inkMuted, size: 20),
          ),
          const SizedBox(width: MrSpace.s3),
          Expanded(
            child: Text(
              context.l10n.waitingForPlayer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.mrText.body.copyWith(color: c.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _LobbyFooter extends GetView<RoomSessionController> {
  const _LobbyFooter();

  Future<void> _run(
    BuildContext context,
    Future<Result<void>> Function() action,
  ) async {
    final r = await action();
    if (r is Err && context.mounted) {
      showMrToast(
        context,
        context.l10n.genericError,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderSubtle)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s5,
          MrSpace.s4,
          MrSpace.s5,
          MrSpace.s2,
        ),
        child: Obx(() {
          final room = controller.room.value!;
          final busy = controller.busy.value;
          final String hint;
          final Widget primary;
          if (controller.isHost) {
            final waiting = controller.notReadyCount;
            hint = controller.members.length < RoomSettings.minPlayers
                ? l10n.needOneFriend
                : waiting > 0
                ? l10n.waitingForReady(waiting)
                : l10n.everyoneReady(
                    controller.members.length,
                    room.settings.maxPlayers,
                  );
            primary = MrButton(
              label: l10n.startMatch,
              icon: Icons.bolt_rounded,
              expand: true,
              glow: controller.canStart,
              onPressed: controller.canStart && !busy
                  ? () => _run(context, controller.start)
                  : null,
            );
          } else {
            final ready = controller.me?.ready ?? false;
            hint = ready
                ? l10n.waitingForHost(controller.host?.displayName ?? '')
                : l10n.hostStartsHint;
            primary = MrButton(
              label: ready ? l10n.cancelReady : l10n.imReady,
              icon: ready ? null : Icons.check_rounded,
              variant: ready
                  ? MrButtonVariant.secondary
                  : MrButtonVariant.primary,
              expand: true,
              glow: !ready,
              onPressed: busy
                  ? null
                  : () => _run(context, controller.toggleReady),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              primary,
              const SizedBox(height: MrSpace.s2),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: t.caption.copyWith(
                  color: controller.canStart ? c.success : c.inkMuted,
                ),
              ),
              MrButton(
                label: l10n.leaveRoom,
                icon: Icons.logout_rounded,
                variant: MrButtonVariant.ghost,
                size: MrButtonSize.medium,
                onPressed: controller.leave,
              ),
            ],
          );
        }),
      ),
    );
  }
}
