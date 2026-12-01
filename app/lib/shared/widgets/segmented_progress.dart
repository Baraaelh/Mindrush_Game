import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// "Question 4 of 10" bar: done segments violet, current cyan, rest muted.
/// Segments run in reading direction.
class SegmentedProgress extends StatelessWidget {
  const SegmentedProgress({
    required this.total,
    required this.current,
    super.key,
  });

  final int total;

  /// Zero-based index of the active question.
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(MrRadius.pill),
                color: i < current
                    ? c.primary500
                    : i == current
                    ? c.secondary400
                    : c.surface300,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
