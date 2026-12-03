import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';

/// "Private Room" choice: create or join.
Future<void> showPrivateRoomSheet(BuildContext context) {
  final c = context.mrColors;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: c.surface100,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = ctx.l10n;
      final t = ctx.mrText;
      return Padding(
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
            Text(
              l10n.privateRoomTitle,
              style: t.titleLg.copyWith(color: c.ink),
            ),
            const SizedBox(height: MrSpace.s1),
            Text(
              l10n.privateRoomSheetBody,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s4),
            _Choice(
              icon: Icons.add_rounded,
              title: l10n.createRoomTitle,
              subtitle: l10n.createRoomSubtitle,
              onTap: () {
                Navigator.of(ctx).pop();
                Get.toNamed<void>(AppRoutes.createRoom);
              },
            ),
            const SizedBox(height: MrSpace.s3),
            _Choice(
              icon: Icons.tag_rounded,
              cyan: true,
              title: l10n.joinRoomTitle,
              subtitle: l10n.joinRoomSubtitle,
              onTap: () {
                Navigator.of(ctx).pop();
                Get.toNamed<void>(AppRoutes.joinRoom);
              },
            ),
            const SizedBox(height: MrSpace.s2),
            MrButton(
              label: l10n.cancel,
              variant: MrButtonVariant.ghost,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    },
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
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
      color: c.surface200,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MrRadius.lg),
        side: BorderSide(color: c.borderStrong),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(MrRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MrSpace.s4),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cyan ? c.secondaryTint : c.primaryTint,
                  borderRadius: BorderRadius.circular(MrRadius.md),
                ),
                child: Icon(icon, color: cyan ? c.secondary400 : c.primary300),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleMd.copyWith(color: c.ink)),
                    Text(
                      subtitle,
                      style: t.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(
                rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                color: c.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
