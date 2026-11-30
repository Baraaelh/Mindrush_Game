import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Small info chip, e.g. "Science · Medium".
class MrChip extends StatelessWidget {
  const MrChip({required this.parts, this.muted = false, super.key});

  /// Joined with a dot separator. The first part is emphasized.
  final List<String> parts;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText.label;
    return Container(
      height: 32,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MrSpace.s3),
      decoration: BoxDecoration(
        color: c.surface200,
        borderRadius: BorderRadius.circular(MrRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, p) in parts.indexed) ...[
            if (i > 0)
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsetsDirectional.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: c.inkMuted,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              p,
              style: t.copyWith(color: i == 0 && !muted ? c.ink : c.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}
