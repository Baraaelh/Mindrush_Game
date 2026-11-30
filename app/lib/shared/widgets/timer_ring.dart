import 'dart:math' as math;

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

enum TimerRingState { normal, warning, expired }

/// Circular question countdown. Display only: the deadline is decided by the
/// backend (BRD 10.5), this widget just renders the remaining time it is given.
class TimerRing extends StatelessWidget {
  const TimerRing({
    required this.remaining,
    required this.total,
    this.warningAt = const Duration(seconds: 5),
    super.key,
  });

  final Duration remaining;
  final Duration total;

  /// At or below this, the ring turns amber.
  final Duration warningAt;

  TimerRingState get state => remaining <= Duration.zero
      ? TimerRingState.expired
      : remaining <= warningAt
      ? TimerRingState.warning
      : TimerRingState.normal;

  /// Whole seconds shown, rounded up so "0" appears only at expiry.
  int get displaySeconds =>
      remaining <= Duration.zero ? 0 : (remaining.inMilliseconds / 1000).ceil();

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (remaining.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    final (Color bg, Color bar, Color track, Color fg) = switch (state) {
      TimerRingState.normal => (c.bgBase, c.secondary400, c.surface300, c.ink),
      TimerRingState.warning => (
        c.warningTint,
        c.warning,
        c.surface300,
        c.warning,
      ),
      TimerRingState.expired => (
        c.errorTint,
        c.error,
        c.error.withValues(alpha: 0.45),
        c.error,
      ),
    };

    return Semantics(
      label: context.l10n.timerSemantics(displaySeconds),
      liveRegion: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: MrSize.timerRing,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress,
            background: bg,
            bar: bar,
            track: track,
            clockwise: Directionality.of(context) == TextDirection.ltr,
          ),
          child: Center(
            child: Text(
              '$displaySeconds',
              style: t.numeric.copyWith(color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.background,
    required this.bar,
    required this.track,
    required this.clockwise,
  });

  final double progress;
  final Color background;
  final Color bar;
  final Color track;

  /// The ring empties in reading direction (mirrored in RTL).
  final bool clockwise;

  static const _stroke = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - _stroke / 2;
    canvas.drawCircle(
      center,
      size.shortestSide / 2,
      Paint()..color = background,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, stroke..color = track);
    if (progress > 0) {
      final sweep = 2 * math.pi * progress * (clockwise ? 1 : -1);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        stroke..color = bar,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.bar != bar ||
      old.background != background ||
      old.clockwise != clockwise;
}
