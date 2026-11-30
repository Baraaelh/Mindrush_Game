import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Visual state of an answer option. Names match the Figma variants
/// ("Answer / Default", "Answer / Selected", ...).
enum AnswerState {
  /// Tappable, nothing chosen yet.
  idle,

  /// The player's choice, submitted and waiting for the result.
  selected,

  /// Chosen while offline; will be sent on reconnect.
  pending,

  /// The player's choice and it was right.
  correct,

  /// The right answer, revealed after a wrong choice or timeout.
  correctReveal,

  /// The player's choice and it was wrong.
  incorrect,

  /// Not chosen and no longer tappable.
  disabled,
}

class AnswerOption extends StatelessWidget {
  const AnswerOption({
    required this.keyLabel,
    required this.text,
    required this.state,
    this.onTap,
    super.key,
  });

  /// Letter shown in the key box (A-D or أ-د).
  final String keyLabel;
  final String text;
  final AnswerState state;

  /// Only used while [state] is [AnswerState.idle].
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final l10n = context.l10n;
    final e = context.mrElevation;

    final s = switch (state) {
      AnswerState.idle => _Style(
        bg: c.surface100,
        border: c.borderStrong,
        borderWidth: 1.5,
        keyBg: c.surface200,
        keyFg: c.inkMuted,
        text: c.ink,
        shadow: e.e1,
      ),
      AnswerState.selected => _Style(
        bg: c.primaryTint,
        border: c.primary400,
        borderWidth: 2,
        keyBg: c.primary600,
        keyFg: c.onPrimary,
        text: c.ink,
        shadow: e.glowPrimary,
        status: c.primary300,
        icon: Icons.lock_outline_rounded,
        label: l10n.answerLocked,
      ),
      AnswerState.pending => _Style(
        bg: c.primaryTint,
        border: c.primary400,
        borderWidth: 1.5,
        keyBg: c.primary600,
        keyFg: c.onPrimary,
        text: c.ink,
        status: c.primary300,
        dashed: true,
        icon: Icons.schedule_rounded,
        label: l10n.answerPending,
      ),
      AnswerState.correct => _Style(
        bg: c.successTint,
        border: c.success,
        borderWidth: 2,
        keyBg: c.success,
        keyFg: c.onAccent,
        text: c.ink,
        shadow: e.glowSuccess,
        status: c.success,
        icon: Icons.check_rounded,
        label: l10n.answerCorrect,
      ),
      AnswerState.correctReveal => _Style(
        bg: c.successTint,
        border: c.success,
        borderWidth: 2,
        keyBg: c.success,
        keyFg: c.onAccent,
        text: c.ink,
        status: c.success,
        icon: Icons.check_rounded,
        label: l10n.answerCorrectAnswer,
      ),
      AnswerState.incorrect => _Style(
        bg: c.errorTint,
        border: c.error,
        borderWidth: 2,
        keyBg: c.error,
        keyFg: c.onAccent,
        text: c.ink,
        status: c.error,
        icon: Icons.close_rounded,
        label: l10n.answerWrong,
      ),
      AnswerState.disabled => _Style(
        bg: c.surface100,
        border: c.borderSubtle,
        borderWidth: 1.5,
        keyBg: Colors.transparent,
        keyFg: c.inkDisabled,
        text: c.inkDisabled,
        keyBorder: c.borderSubtle,
      ),
    };

    final radius = BorderRadius.circular(MrRadius.lg);
    final tappable = state == AnswerState.idle && onTap != null;

    Widget body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MrSize.answerMinH),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s3,
          MrSpace.s3,
          MrSpace.s4,
          MrSpace.s3,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: s.keyBg,
                borderRadius: BorderRadius.circular(MrRadius.sm),
                border: s.keyBorder == null
                    ? null
                    : Border.all(color: s.keyBorder!, width: 1.5),
              ),
              child: Text(
                keyLabel,
                style: t.button.copyWith(fontSize: 15, color: s.keyFg),
              ),
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Text(text, style: t.answer.copyWith(color: s.text)),
            ),
            if (s.label != null) ...[
              const SizedBox(width: MrSpace.s2),
              Icon(s.icon, size: 16, color: s.status),
              const SizedBox(width: MrSpace.s1),
              Text(s.label!, style: t.label.copyWith(color: s.status)),
            ],
          ],
        ),
      ),
    );

    body = Material(
      color: s.bg,
      borderRadius: radius,
      child: InkWell(
        onTap: tappable ? onTap : null,
        borderRadius: radius,
        child: body,
      ),
    );

    return Semantics(
      button: tappable,
      enabled: tappable,
      selected: state == AnswerState.selected || state == AnswerState.pending,
      label: l10n.answerSemantics(keyLabel, text, s.label ?? ''),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(borderRadius: radius, boxShadow: s.shadow),
        foregroundDecoration: s.dashed
            ? _DashedBorderDecoration(color: s.border, radius: MrRadius.lg)
            : BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: s.border, width: s.borderWidth),
              ),
        child: body,
      ),
    );
  }
}

class _Style {
  const _Style({
    required this.bg,
    required this.border,
    required this.borderWidth,
    required this.keyBg,
    required this.keyFg,
    required this.text,
    this.shadow,
    this.status,
    this.icon,
    this.label,
    this.keyBorder,
    this.dashed = false,
  });

  final Color bg;
  final Color border;
  final double borderWidth;
  final Color keyBg;
  final Color keyFg;
  final Color text;
  final List<BoxShadow>? shadow;
  final Color? status;
  final IconData? icon;
  final String? label;
  final Color? keyBorder;
  final bool dashed;
}

/// Dashed rounded-rectangle border for the offline "pending" state.
class _DashedBorderDecoration extends Decoration {
  const _DashedBorderDecoration({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _DashedPainter(color, radius);
}

class _DashedPainter extends BoxPainter {
  _DashedPainter(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final rect = (offset & size).deflate(1);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }
}
