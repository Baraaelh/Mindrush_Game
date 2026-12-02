import 'dart:async';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_toast.dart';
import 'profile_controller.dart';

/// Shared by Profile and Settings: links Google and handles every outcome.
Future<void> runLinkGoogle(BuildContext context, ProfileController c) async {
  final l10n = context.l10n;
  final outcome = await c.linkGoogle();
  if (!context.mounted) return;
  switch (outcome) {
    case LinkOutcome.linked:
      showMrToast(context, l10n.linkSuccess);
    case LinkOutcome.cancelled:
      break;
    case LinkOutcome.failed:
      showMrToast(
        context,
        l10n.genericError,
        icon: Icons.error_outline_rounded,
      );
    case LinkOutcome.inUse:
      final switchIt = await showMrConfirm(
        context,
        title: l10n.linkInUseTitle,
        body: l10n.linkInUseBody,
        confirm: l10n.switchAccount,
        cancel: l10n.cancel,
      );
      if (switchIt) unawaited(c.switchToGoogleAccount());
  }
}

/// Design-system confirmation dialog. Returns true when confirmed.
Future<bool> showMrConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
  bool destructive = false,
  IconData? icon,
}) async {
  final c = context.mrColors;
  final t = context.mrText;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: c.surface100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MrRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MrSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: destructive ? c.errorTint : c.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: destructive ? c.error : c.primary300),
              ),
              const SizedBox(height: MrSpace.s4),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: t.titleMd.copyWith(color: c.ink, fontSize: 20),
            ),
            const SizedBox(height: MrSpace.s2),
            Text(
              body,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s5),
            _DestructiveAware(
              destructive: destructive,
              child: MrButton(
                label: confirm,
                expand: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
            const SizedBox(height: MrSpace.s3),
            MrButton(
              label: cancel,
              variant: MrButtonVariant.secondary,
              expand: true,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Recolors the primary button for destructive actions.
class _DestructiveAware extends StatelessWidget {
  const _DestructiveAware({required this.destructive, required this.child});

  final bool destructive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!destructive) return child;
    final c = context.mrColors;
    return Theme(
      data: Theme.of(context).copyWith(
        extensions: [
          c.copyWith(
            primary600: c.error,
            primary700: c.error,
            onPrimary: c.onAccent,
          ),
          context.mrElevation,
          context.mrText,
        ],
      ),
      child: child,
    );
  }
}
