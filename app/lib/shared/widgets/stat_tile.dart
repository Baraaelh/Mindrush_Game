import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Big number + caption, e.g. "8/10 Correct".
class StatTile extends StatelessWidget {
  const StatTile({
    required this.value,
    required this.label,
    this.unit,
    this.valueColor,
    super.key,
  });

  final String value;
  final String? unit;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.all(MrSpace.s3),
      constraints: const BoxConstraints(minHeight: 88),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.md),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: value),
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: t.caption.copyWith(
                      color: c.inkMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            style: t.numeric.copyWith(
              fontSize: 22,
              height: 28 / 22,
              color: valueColor ?? c.ink,
            ),
          ),
          const SizedBox(height: MrSpace.s1),
          Text(label, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}
