import 'dart:math' as math;

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Level badge + XP progress. [gained] (results screen) is drawn in cyan after
/// the existing progress. Fills from the start edge, so it mirrors in RTL.
class XpBar extends StatelessWidget {
  const XpBar({
    required this.level,
    required this.current,
    required this.total,
    this.gained = 0,
    this.compact = false,
    super.key,
  });

  final int level;

  /// XP within the current level, including [gained].
  final int current;
  final int total;
  final int gained;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final l10n = context.l10n;
    final safeTotal = math.max(total, 1);
    final before = ((current - gained) / safeTotal).clamp(0.0, 1.0);
    final gain = (gained / safeTotal).clamp(0.0, 1.0 - before);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            LevelBadge(level: level),
            const SizedBox(width: 6),
            Text(
              l10n.levelLabel(level),
              style: t.label.copyWith(color: c.primary300),
            ),
            const SizedBox(width: MrSpace.s2),
            Expanded(
              child: Text(
                l10n.xpProgress(current, total),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.caption.copyWith(
                  color: c.inkMuted,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: MrSpace.s2),
        ClipRRect(
          borderRadius: BorderRadius.circular(MrRadius.pill),
          child: SizedBox(
            height: compact ? 6 : 10,
            child: ColoredBox(
              color: c.surface200,
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    Container(
                      width: box.maxWidth * before,
                      color: c.primary500,
                      alignment: AlignmentDirectional.centerEnd,
                      child: gain == 0 && before > 0
                          ? Container(width: 3, color: c.secondary400)
                          : null,
                    ),
                    Container(
                      width: box.maxWidth * gain,
                      color: c.secondary400,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Hexagon level badge.
class LevelBadge extends StatelessWidget {
  const LevelBadge({required this.level, this.size = 28, super.key});

  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _HexPainter(c.primary500),
        child: Center(
          child: Text(
            '$level',
            style: context.mrText.button.copyWith(
              fontSize: 12,
              height: 1,
              color: c.onPrimary,
              fontFamily: MrFonts.display,
            ),
          ),
        ),
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  _HexPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 3 * i - math.pi / 2;
      final p = center + Offset(math.cos(a), math.sin(a)) * r;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_HexPainter old) => old.color != color;
}
