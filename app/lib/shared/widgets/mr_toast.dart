import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Short confirmation toast (design "Toast").
void showMrToast(BuildContext context, String message, {IconData? icon}) {
  final c = context.mrColors;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surface300,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MrRadius.md),
        ),
        content: Row(
          children: [
            Icon(icon ?? Icons.check_rounded, size: 18, color: c.success),
            const SizedBox(width: MrSpace.s2),
            Expanded(
              child: Text(
                message,
                style: context.mrText.label.copyWith(color: c.ink),
              ),
            ),
          ],
        ),
      ),
    );
}
