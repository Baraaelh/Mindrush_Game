import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Preset avatar keys (BRD: preset avatars, no uploads). The first six are
/// free; the rest are unlocked with coins in the shop.
///
/// The names are stored in Firestore and listed in firestore.rules.
enum AvatarKey {
  slash,
  wave,
  peak,
  orbit,
  grid,
  hex,
  nova,
  pulse,
  comet,
  prism,
  atom,
  crown,
}

/// Avatar frames, unlocked with coins. [none] is the default.
enum FrameKey { none, violet, cyan, ember, gold, aurora, spectrum }

class MrAvatar extends StatelessWidget {
  const MrAvatar({
    required this.avatar,
    this.size = 40,
    this.ring,
    this.frame = FrameKey.none,
    super.key,
  });

  final AvatarKey avatar;
  final double size;

  /// Optional plain ring color (e.g. gold for rank 1, primary for "me").
  /// An equipped [frame] is drawn instead.
  final Color? ring;

  final FrameKey frame;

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
      AvatarKey.nova => (Icons.auto_awesome_rounded, c.coin, c.primaryTint),
      AvatarKey.pulse => (Icons.graphic_eq_rounded, c.success, c.successTint),
      AvatarKey.comet => (
        Icons.rocket_launch_rounded,
        c.warning,
        c.warningTint,
      ),
      AvatarKey.prism => (Icons.diamond_rounded, c.secondary400, c.primaryTint),
      AvatarKey.atom => (Icons.hub_rounded, c.primary300, c.secondaryTint),
      AvatarKey.crown => (
        Icons.workspace_premium_rounded,
        c.coin,
        c.surface300,
      ),
    };
    final colors = frameColors(c, frame);
    final face = Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: colors == null && ring != null
            ? Border.all(color: ring!, width: 2)
            : null,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: fg),
    );
    if (colors == null) return SizedBox.square(dimension: size, child: face);
    final width = (size * 0.07).clamp(2.5, 6.0);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(width),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: colors),
      ),
      child: Container(
        padding: EdgeInsets.all(width * 0.5),
        decoration: BoxDecoration(color: c.bgBase, shape: BoxShape.circle),
        child: face,
      ),
    );
  }

  /// The gradient of [frame], or null for [FrameKey.none].
  static List<Color>? frameColors(MrColors c, FrameKey frame) =>
      switch (frame) {
        FrameKey.none => null,
        FrameKey.violet => [c.primary300, c.primary600, c.primary300],
        FrameKey.cyan => [c.secondary400, c.primary300, c.secondary400],
        FrameKey.ember => [c.warning, c.error, c.warning],
        FrameKey.gold => [c.coin, c.rankBronze, c.coin],
        FrameKey.aurora => [
          c.primary400,
          c.secondary400,
          c.success,
          c.primary400,
        ],
        FrameKey.spectrum => [
          c.error,
          c.warning,
          c.coin,
          c.success,
          c.secondary400,
          c.primary400,
          c.error,
        ],
      };
}
