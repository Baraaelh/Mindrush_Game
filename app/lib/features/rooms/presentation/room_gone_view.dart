import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';

/// Shown when the room was closed or the player is no longer in it.
class RoomGoneView extends StatelessWidget {
  const RoomGoneView({required this.onHome, super.key});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MrSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.errorTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: c.error,
                size: 30,
              ),
            ),
            const SizedBox(height: MrSpace.s4),
            Text(l10n.roomGoneTitle, style: t.titleMd.copyWith(color: c.ink)),
            const SizedBox(height: MrSpace.s2),
            Text(
              l10n.roomGoneBody,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s5),
            MrButton(label: l10n.backToHome, onPressed: onHome),
          ],
        ),
      ),
    );
  }
}
