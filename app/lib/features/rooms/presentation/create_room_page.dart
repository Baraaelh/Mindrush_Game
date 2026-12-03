import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_chip.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_segmented_control.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../game/domain/entities/category.dart';
import '../../game/presentation/category_visuals.dart';
import '../domain/room.dart';
import 'create_room_controller.dart';
import 'room_widgets.dart';
import 'share.dart';

class CreateRoomPage extends GetView<CreateRoomController> {
  const CreateRoomPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final ref = controller.created.value;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    MrSpace.s4,
                    MrSpace.s2,
                    MrSpace.s5,
                    MrSpace.s4,
                  ),
                  children: [
                    Row(
                      children: [
                        MrIconButton(
                          icon: ref == null
                              ? Icons.arrow_back_rounded
                              : Icons.close_rounded,
                          tooltip: ref == null
                              ? l10n.backTooltip
                              : l10n.closeTooltip,
                          mirrorInRtl: ref == null,
                          onPressed: Get.back<void>,
                        ),
                        const SizedBox(width: MrSpace.s2),
                        Text(
                          l10n.createRoomButton,
                          style: t.titleMd.copyWith(color: c.ink),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: MrSpace.s1,
                      ),
                      child: ref == null ? const _Settings() : const _Created(),
                    ),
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
                  child: ref == null
                      ? MrButton(
                          label: l10n.createRoomButton,
                          icon: Icons.add_rounded,
                          expand: true,
                          glow: true,
                          onPressed: controller.creating.value
                              ? null
                              : controller.create,
                        )
                      : MrButton(
                          label: l10n.goToLobby,
                          icon: Icons.arrow_forward_rounded,
                          expand: true,
                          glow: true,
                          onPressed: controller.goToLobby,
                        ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Settings extends GetView<CreateRoomController> {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget row(
      String title,
      String subtitle,
      Widget trailing, {
      VoidCallback? onTap,
    }) => InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MrSpace.s4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.body.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(subtitle, style: t.caption.copyWith(color: c.inkMuted)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );

    return Obx(() {
      final s = controller.settings.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: MrSpace.s3),
          Text(l10n.roomSettingsTitle, style: t.titleLg.copyWith(color: c.ink)),
          const SizedBox(height: MrSpace.s1),
          Text(
            l10n.roomSettingsBody,
            style: t.body.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: MrSpace.s5),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surface100,
              borderRadius: BorderRadius.circular(MrRadius.lg),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.all(MrSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.numberOfQuestions,
                        style: t.body.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.secondsEach(s.questionDuration.inSeconds),
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: MrSpace.s3),
                      MrSegmentedControl<int>(
                        selected: s.questionCount,
                        onChanged: controller.setQuestionCount,
                        segments: [
                          for (final n in RoomSettings.questionCounts)
                            MrSegment(value: n, label: '$n'),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: c.borderSubtle),
                row(
                  l10n.categoryLabel,
                  l10n.categoryHint,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        categoryLabel(s.category, l10n),
                        style: t.body.copyWith(
                          color: c.primary300,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        color: c.primary300,
                      ),
                    ],
                  ),
                  onTap: () => _pickCategory(context, s.category),
                ),
                Divider(height: 1, color: c.borderSubtle),
                row(
                  l10n.maxPlayers,
                  l10n.maxPlayersHint(
                    RoomSettings.minPlayers,
                    RoomSettings.maxPlayersLimit,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MrIconButton(
                        icon: Icons.remove_rounded,
                        tooltip: l10n.decrease,
                        onPressed: s.maxPlayers > RoomSettings.minPlayers
                            ? () => controller.changeMaxPlayers(-1)
                            : null,
                      ),
                      SizedBox(
                        width: 32,
                        child: Text(
                          '${s.maxPlayers}',
                          textAlign: TextAlign.center,
                          style: t.numeric.copyWith(fontSize: 22, color: c.ink),
                        ),
                      ),
                      MrIconButton(
                        icon: Icons.add_rounded,
                        tooltip: l10n.increase,
                        onPressed: s.maxPlayers < RoomSettings.maxPlayersLimit
                            ? () => controller.changeMaxPlayers(1)
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (controller.failure.value != null) ...[
            const SizedBox(height: MrSpace.s4),
            RoomErrorMessage(failure: controller.failure.value!),
          ],
        ],
      );
    });
  }

  Future<void> _pickCategory(BuildContext context, Category? current) async {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final options = <(Category?, String, IconData)>[
      (null, l10n.categoryMixed, Icons.shuffle_rounded),
      for (final cat in Category.values) (cat, cat.name(l10n), cat.icon),
    ];
    final picked = await showModalBottomSheet<(Category?,)>(
      context: context,
      backgroundColor: c.surface100,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MrSpace.s5,
            0,
            MrSpace.s5,
            MrSpace.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.categoryLabel, style: t.titleLg.copyWith(color: c.ink)),
              const SizedBox(height: MrSpace.s3),
              for (final (cat, name, icon) in options)
                ListTile(
                  leading: Icon(icon, color: c.primary300),
                  title: Text(
                    name,
                    style: t.body.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: cat == current
                      ? Icon(Icons.check_circle_rounded, color: c.primary400)
                      : null,
                  onTap: () => Navigator.of(ctx).pop((cat,)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) controller.setCategory(picked.$1);
  }
}

class _Created extends GetView<CreateRoomController> {
  const _Created();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final ref = controller.created.value!;
    final s = controller.settings.value;
    return Column(
      children: [
        const SizedBox(height: MrSpace.s6),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: c.primaryTint,
            borderRadius: BorderRadius.circular(MrRadius.lg),
          ),
          child: Icon(Icons.group_outlined, color: c.primary300, size: 30),
        ),
        const SizedBox(height: MrSpace.s4),
        Text(
          l10n.roomCreatedOverline.toUpperCase(),
          style: t.overline.copyWith(color: c.inkMuted),
        ),
        const SizedBox(height: MrSpace.s1),
        Text(l10n.inviteFriends, style: t.titleLg.copyWith(color: c.ink)),
        const SizedBox(height: MrSpace.s1),
        Text(
          l10n.inviteFriendsBody,
          textAlign: TextAlign.center,
          style: t.body.copyWith(color: c.inkMuted),
        ),
        const SizedBox(height: MrSpace.s5),
        Container(
          padding: const EdgeInsetsDirectional.all(MrSpace.s5),
          decoration: BoxDecoration(
            color: c.surface100,
            borderRadius: BorderRadius.circular(MrRadius.xl),
            border: Border.all(color: c.borderSubtle),
          ),
          child: Column(
            children: [
              Semantics(
                label: '${l10n.roomCodeLabel}: ${ref.code.split('').join(' ')}',
                excludeSemantics: true,
                child: CodeBoxes(code: ref.code),
              ),
              const SizedBox(height: MrSpace.s4),
              Wrap(
                spacing: MrSpace.s2,
                runSpacing: MrSpace.s2,
                alignment: WrapAlignment.center,
                children: [
                  MrChip(
                    parts: [l10n.questionsChip(s.questionCount)],
                    muted: true,
                  ),
                  MrChip(parts: [categoryLabel(s.category, l10n)], muted: true),
                  MrChip(parts: [l10n.upToPlayers(s.maxPlayers)], muted: true),
                ],
              ),
              const SizedBox(height: MrSpace.s3),
              Text(
                l10n.codeValidity,
                textAlign: TextAlign.center,
                style: t.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: MrSpace.s4),
        Row(
          children: [
            Expanded(
              child: MrButton(
                label: l10n.copy,
                icon: Icons.copy_rounded,
                variant: MrButtonVariant.secondary,
                expand: true,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: ref.code));
                  if (context.mounted) showMrToast(context, l10n.codeCopied);
                },
              ),
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: MrButton(
                label: l10n.share,
                icon: Icons.ios_share_rounded,
                variant: MrButtonVariant.secondary,
                expand: true,
                onPressed: () => sharePlus(l10n.shareMessage(ref.code)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
