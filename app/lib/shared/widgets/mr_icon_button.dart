import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Round 40px icon button on surface-200 (close, back). Tap target is 48px.
class MrIconButton extends StatelessWidget {
  const MrIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.mirrorInRtl = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Directional icons (back arrow) flip in RTL.
  final bool mirrorInRtl;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget glyph = Icon(icon, size: MrSize.iconMd, color: c.ink);
    if (mirrorInRtl && rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: SizedBox.square(
          dimension: MrSize.touchMin,
          child: Center(
            child: Material(
              color: c.surface200,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: SizedBox.square(dimension: 40, child: glyph),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
