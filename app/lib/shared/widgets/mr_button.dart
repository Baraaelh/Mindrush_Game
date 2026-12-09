import '../../core/audio/audio_controller.dart';
import '../../core/audio/sounds.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

enum MrButtonVariant { primary, secondary, ghost, accent }

enum MrButtonSize { large, medium, small }

/// Design-system button. `onPressed == null` renders the disabled state.
class MrButton extends StatelessWidget {
  const MrButton({
    required this.label,
    required this.onPressed,
    this.variant = MrButtonVariant.primary,
    this.size = MrButtonSize.large,
    this.icon,
    this.expand = false,
    this.glow = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final MrButtonVariant variant;
  final MrButtonSize size;
  final IconData? icon;
  final bool expand;

  /// Adds the primary glow (hero CTAs only).
  final bool glow;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;

    final (
      Color bg,
      Color fg,
      Color pressed,
      Color? border,
    ) = switch (variant) {
      _ when !_enabled => (c.surface200, c.inkDisabled, c.surface200, null),
      MrButtonVariant.primary => (
        c.primary600,
        c.onPrimary,
        c.primary700,
        null,
      ),
      MrButtonVariant.secondary => (
        c.surface200,
        c.ink,
        c.surface300,
        c.borderStrong,
      ),
      MrButtonVariant.ghost => (
        Colors.transparent,
        c.primary300,
        c.surface200,
        null,
      ),
      MrButtonVariant.accent => (
        c.secondary400,
        c.onAccent,
        c.secondary400,
        null,
      ),
    };
    final effectiveBg = !_enabled && variant == MrButtonVariant.ghost
        ? Colors.transparent
        : bg;

    final (
      double height,
      double hPad,
      double fontSize,
      double radius,
    ) = switch (size) {
      MrButtonSize.large => (MrSize.buttonH, MrSpace.s6, 16.0, MrRadius.md),
      MrButtonSize.medium => (MrSize.touchMin, MrSpace.s5, 15.0, MrRadius.md),
      MrButtonSize.small => (36.0, MrSpace.s4, 14.0, MrRadius.sm),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border == null
          ? BorderSide.none
          : BorderSide(color: border, width: 1.5),
    );

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: MrSize.iconMd, color: fg),
          const SizedBox(width: MrSpace.s2),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.button.copyWith(fontSize: fontSize, color: fg),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: ConstrainedBox(
        // Small buttons stay visually 36px but keep a 48px tap target.
        constraints: const BoxConstraints(minHeight: MrSize.touchMin),
        child: Center(
          widthFactor: expand ? null : 1,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: glow && _enabled
                  ? context.mrElevation.glowPrimary
                  : null,
            ),
            child: Material(
              color: effectiveBg,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed == null
                    ? null
                    : () {
                        Sounds.play(Sfx.tap);
                        onPressed!();
                      },
                highlightColor: pressed,
                splashColor: fg.withValues(alpha: 0.08),
                child: SizedBox(
                  height: height,
                  width: expand ? double.infinity : null,
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(horizontal: hPad),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
