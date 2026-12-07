import 'dart:math' as math;

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/material.dart';
import '../../../../shared/widgets/mr_chip.dart';
import '../../domain/entities/match_state.dart';
import '../category_visuals.dart';

/// "Get ready" 3-2-1 before the first question.
class CountdownView extends StatelessWidget {
  const CountdownView({
    required this.state,
    required this.remaining,
    super.key,
  });

  final MatchCountdown state;
  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final total = state.config.countdownDuration;
    final seconds = math.max(1, (remaining.inMilliseconds / 1000).ceil());
    final progress = total.inMilliseconds == 0
        ? 0.0
        : remaining.inMilliseconds / total.inMilliseconds;

    // Full width so every line is centered (a bare Column hugs its widest
    // child and sticks to the start edge).
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MrSpace.s5),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const SizedBox(height: MrSpace.s10),
            Text(
              l10n.nextUp.toUpperCase(),
              style: t.overline.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s1),
            Text(
              l10n.questionXofY(1, state.total),
              style: t.titleLg.copyWith(color: c.ink),
            ),
            const SizedBox(height: MrSpace.s3),
            MrChip(
              parts: [
                categoryLabel(state.config.category, l10n),
                difficultyLabel(state.config.difficulty, l10n),
              ],
            ),
            const Spacer(),
            Semantics(
              liveRegion: true,
              label: '$seconds',
              child: SizedBox.square(
                dimension: 192,
                child: CustomPaint(
                  painter: _BigRing(
                    progress: progress.clamp(0.0, 1.0),
                    track: c.surface300,
                    bar: c.secondary400,
                    clockwise: Directionality.of(context) == TextDirection.ltr,
                  ),
                  child: Center(
                    child: Text(
                      '$seconds',
                      style: t.numeric.copyWith(
                        fontSize: 88,
                        height: 1,
                        color: c.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: MrSpace.s8),
            Text(l10n.getReady, style: t.titleLg.copyWith(color: c.ink)),
            const SizedBox(height: MrSpace.s1),
            Text(
              l10n.secondsOnClock(state.config.questionDuration.inSeconds),
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}

class _BigRing extends CustomPainter {
  _BigRing({
    required this.progress,
    required this.track,
    required this.bar,
    required this.clockwise,
  });

  final double progress;
  final Color track;
  final Color bar;
  final bool clockwise;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress * (clockwise ? 1 : -1),
      false,
      paint..color = bar,
    );
  }

  @override
  bool shouldRepaint(_BigRing old) =>
      old.progress != progress || old.clockwise != clockwise;
}
