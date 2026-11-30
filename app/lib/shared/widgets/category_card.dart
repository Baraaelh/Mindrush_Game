import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

enum CategoryAccent { violet, cyan }

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.icon,
    required this.name,
    required this.meta,
    this.selected = false,
    this.accent = CategoryAccent.violet,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String name;

  /// e.g. "120 questions".
  final String meta;
  final bool selected;
  final CategoryAccent accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final radius = BorderRadius.circular(MrRadius.lg);
    final (Color iconBg, Color iconFg) = accent == CategoryAccent.cyan
        ? (c.secondaryTint, c.secondary400)
        : (c.primaryTint, c.primary300);

    return Semantics(
      button: true,
      selected: selected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 132),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: selected ? null : context.mrElevation.e1,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: selected ? c.primary400 : c.borderSubtle,
            width: selected ? 2 : 1.5,
          ),
        ),
        child: Material(
          color: selected ? c.primaryTint : c.surface100,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.all(MrSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(MrRadius.md),
                        ),
                        child: Icon(icon, color: iconFg),
                      ),
                      const SizedBox(height: MrSpace.s3),
                      Text(
                        name,
                        style: t.titleMd.copyWith(fontSize: 17, color: c.ink),
                      ),
                      const SizedBox(height: MrSpace.s3),
                      Text(meta, style: t.caption.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ),
                if (selected)
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: c.primary600,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
