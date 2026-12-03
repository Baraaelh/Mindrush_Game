import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/material.dart';
import '../../../../core/utils/format.dart';
import '../../domain/entities/match_state.dart';

/// Result banner under the answers: Correct! / Incorrect / Time's up.
class FeedbackStrip extends StatelessWidget {
  const FeedbackStrip({required this.reveal, super.key});

  final Reveal reveal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final correct = reveal.outcome == RoundOutcome.correct;
    final (String title, IconData icon) = switch (reveal.outcome) {
      RoundOutcome.correct => (l10n.feedbackCorrect, Icons.check_rounded),
      RoundOutcome.incorrect => (l10n.feedbackIncorrect, Icons.close_rounded),
      RoundOutcome.timeout => (l10n.feedbackTimeout, Icons.timer_outlined),
    };
    final subtitle = reveal.playerCount != null
        ? l10n.gotItRight(reveal.correctCount ?? 0, reveal.playerCount!)
        : correct && reveal.responseTime != null
        ? l10n.answeredIn(formatSeconds(reveal.responseTime!))
        : l10n.answerWas(reveal.question.options[reveal.correctIndex]);
    final accent = correct ? c.success : c.error;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s4,
          MrSpace.s3,
          MrSpace.s4,
          MrSpace.s3,
        ),
        decoration: BoxDecoration(
          color: correct ? c.successTint : c.errorTint,
          borderRadius: BorderRadius.circular(MrRadius.lg),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: Icon(icon, color: c.onAccent, size: 22),
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMd.copyWith(color: accent)),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: MrSpace.s2),
            Text(
              '+${formatInt(reveal.points)}',
              // Keep the sign before the number in RTL too.
              textDirection: TextDirection.ltr,
              style: t.numeric.copyWith(
                fontSize: 22,
                color: correct ? c.success : c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
