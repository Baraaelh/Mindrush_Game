import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';
import 'mr_avatar.dart';

/// Leaderboard / results row. Ranks 1-3 get colored badges; [isMe]
/// highlights the current player.
class PlayerRow extends StatelessWidget {
  const PlayerRow({
    required this.rank,
    required this.name,
    required this.meta,
    required this.score,
    required this.avatar,
    this.frame = FrameKey.none,
    this.isMe = false,
    this.flat = false,
    super.key,
  });

  final int rank;
  final String name;

  /// Secondary line, e.g. "Level 21" or "7 / 10 correct".
  final String meta;
  final int score;
  final AvatarKey avatar;
  final FrameKey frame;
  final bool isMe;

  /// Transparent background (rows inside a card).
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final badge = switch (rank) {
      1 => c.coin,
      2 => c.rankSilver,
      3 => c.rankBronze,
      _ => null,
    };
    final digits = t.button.copyWith(
      fontFamily: MrFonts.display,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MrSpace.s3,
        vertical: MrSpace.s2,
      ),
      decoration: BoxDecoration(
        color: isMe
            ? c.primaryTint
            : flat
            ? Colors.transparent
            : c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.md),
        border: Border.all(color: isMe ? c.primary400 : Colors.transparent),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Center(
              child: badge == null
                  ? Text(
                      '$rank',
                      style: digits.copyWith(fontSize: 15, color: c.inkMuted),
                    )
                  : Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badge,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$rank',
                        style: digits.copyWith(fontSize: 13, color: c.onAccent),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: MrSpace.s3),
          MrAvatar(
            avatar: avatar,
            frame: frame,
            ring: rank == 1 ? c.coin : (isMe ? c.primary400 : null),
          ),
          const SizedBox(width: MrSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.ink,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      _YouBadge(label: context.l10n.youBadge),
                    ],
                  ],
                ),
                Text(meta, style: t.caption.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
          const SizedBox(width: MrSpace.s3),
          Text(
            _group(score),
            style: digits.copyWith(fontSize: 16, color: c.ink),
          ),
        ],
      ),
    );
  }

  static String _group(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

class _YouBadge extends StatelessWidget {
  const _YouBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 6,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: c.primary600,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: context.mrText.caption.copyWith(
          fontSize: 10,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: c.onPrimary,
        ),
      ),
    );
  }
}
