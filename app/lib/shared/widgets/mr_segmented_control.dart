import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

class MrSegment<T> {
  const MrSegment({required this.value, required this.label, this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// Pill segmented control (difficulty, question count).
class MrSegmentedControl<T> extends StatelessWidget {
  const MrSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<MrSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.all(4),
      decoration: BoxDecoration(
        color: c.surface200,
        borderRadius: BorderRadius.circular(MrRadius.md),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: s.value == selected,
                child: Material(
                  color: s.value == selected
                      ? c.primary600
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(MrRadius.sm),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(MrRadius.sm),
                    onTap: () => onChanged(s.value),
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (s.icon != null) ...[
                            Icon(
                              s.icon,
                              size: 16,
                              color: s.value == selected
                                  ? c.onPrimary
                                  : c.inkMuted,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            s.label,
                            style: t.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: s.value == selected
                                  ? c.onPrimary
                                  : c.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
