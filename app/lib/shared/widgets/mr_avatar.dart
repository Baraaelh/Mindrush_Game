import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Preset avatar keys (BRD: MVP uses preset avatars, no uploads).
///
/// M1 renders a placeholder glyph per key; the final geometric artwork from
/// the design IconSet replaces these when assets are exported.
enum AvatarKey { slash, wave, peak, orbit, grid, hex }

class MrAvatar extends StatelessWidget {
  const MrAvatar({required this.avatar, this.size = 40, this.ring, super.key});

  final AvatarKey avatar;
  final double size;

  /// Optional frame color (e.g. gold for rank 1, primary for "me").
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final (IconData icon, Color fg, Color bg) = switch (avatar) {
      AvatarKey.slash => (Icons.flash_on_rounded, c.primary300, c.primaryTint),
      AvatarKey.wave => (Icons.waves_rounded, c.secondary400, c.surface300),
      AvatarKey.peak => (
        Icons.change_history_rounded,
        c.rankBronze,
        c.surface200,
      ),
      AvatarKey.orbit => (
        Icons.blur_circular_rounded,
        c.secondary400,
        c.secondaryTint,
      ),
      AvatarKey.grid => (
        Icons.grid_view_rounded,
        c.secondary400,
        c.secondaryTint,
      ),
      AvatarKey.hex => (Icons.hexagon_outlined, c.primary300, c.primaryTint),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}
