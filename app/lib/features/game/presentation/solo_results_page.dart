import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_chip.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../domain/entities/match_state.dart';
import 'category_visuals.dart';
import 'solo_results_controller.dart';

class SoloResultsPage extends GetView<SoloResultsController> {
  const SoloResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final r = controller.result;
    final avg = r.averageResponseTime;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  MrSpace.s4,
                  MrSpace.s2,
                  MrSpace.s5,
                  MrSpace.s4,
                ),
                children: [
                  Row(
                    children: [
                      MrIconButton(
                        icon: Icons.close_rounded,
                        tooltip: l10n.closeTooltip,
                        onPressed: controller.home,
                      ),
                      const SizedBox(width: MrSpace.s2),
                      Text(
                        l10n.soloResultsTitle,
                        style: t.titleMd.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: MrSpace.s3),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: MrSpace.s1,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ScoreCard(controller: controller),
                        const SizedBox(height: MrSpace.s6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.yourAnswers,
                                style: t.titleMd.copyWith(color: c.ink),
                              ),
                            ),
                            const SizedBox(width: MrSpace.s2),
                            Flexible(
                              child: Text(
                                l10n.correctOfTotal(r.correctCount, r.total),
                                textAlign: TextAlign.end,
                                style: t.label.copyWith(color: c.inkMuted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: MrSpace.s3),
                        _AnswerStrip(
                          outcomes: [for (final a in r.records) a.outcome],
                        ),
                        const SizedBox(height: MrSpace.s4),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: StatTile(
                                  value: '${r.correctCount}/${r.total}',
                                  label: l10n.statCorrect,
                                ),
                              ),
                              const SizedBox(width: MrSpace.s2),
                              Expanded(
                                child: StatTile(
                                  value: avg == null ? '–' : formatSeconds(avg),
                                  unit: avg == null ? null : l10n.secondsUnit,
                                  label: l10n.statAvgTime,
                                ),
                              ),
                              const SizedBox(width: MrSpace.s2),
                              Expanded(
                                child: StatTile(
                                  value: '${r.bestStreak}',
                                  label: l10n.statBestStreak,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: MrSpace.s4),
                        Text(
                          l10n.practiceNote,
                          textAlign: TextAlign.center,
                          style: t.caption.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.borderSubtle)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  MrSpace.s5,
                  MrSpace.s4,
                  MrSpace.s5,
                  MrSpace.s2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        MrButton(
                          label: l10n.homeButton,
                          icon: Icons.home_outlined,
                          variant: MrButtonVariant.secondary,
                          onPressed: controller.home,
                        ),
                        const SizedBox(width: MrSpace.s3),
                        Expanded(
                          child: MrButton(
                            label: l10n.playAgain,
                            icon: Icons.refresh_rounded,
                            expand: true,
                            glow: true,
                            onPressed: controller.playAgain,
                          ),
                        ),
                      ],
                    ),
                    MrButton(
                      label: l10n.changeCategory,
                      variant: MrButtonVariant.ghost,
                      size: MrButtonSize.medium,
                      onPressed: controller.changeCategory,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.controller});

  final SoloResultsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final r = controller.result;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MrSpace.s5,
        vertical: MrSpace.s6,
      ),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.xl),
        border: Border.all(color: c.borderSubtle),
        boxShadow: context.mrElevation.e2,
      ),
      child: Column(
        children: [
          MrChip(
            parts: [
              categoryLabel(r.config.category, l10n),
              difficultyLabel(r.config.difficulty, l10n),
            ],
          ),
          const SizedBox(height: MrSpace.s3),
          Text(
            formatInt(r.score),
            style: t.numeric.copyWith(fontSize: 56, height: 1.1, color: c.ink),
          ),
          Text(l10n.pointsLabel, style: t.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s3),
          Obx(() {
            if (controller.isNewBest.value) {
              return _Pill(
                icon: Icons.star_outline_rounded,
                label: l10n.newPersonalBest,
                fg: c.secondary400,
                bg: c.secondaryTint,
              );
            }
            final best = controller.previousBest.value;
            if (best == null) return const SizedBox(height: 32);
            return _Pill(
              icon: Icons.emoji_events_outlined,
              label: l10n.yourBest(formatInt(best)),
              fg: c.inkMuted,
              bg: c.surface200,
            );
          }),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.fg,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MrSpace.s3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MrRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(label, style: context.mrText.label.copyWith(color: fg)),
        ],
      ),
    );
  }
}

class _AnswerStrip extends StatelessWidget {
  const _AnswerStrip({required this.outcomes});

  final List<RoundOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, o) in outcomes.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Semantics(
                    label:
                        '${l10n.questionShort(i + 1)}: '
                        '${o == RoundOutcome.correct ? l10n.answerCorrect : l10n.answerWrong}',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: o == RoundOutcome.correct
                            ? c.successTint
                            : c.errorTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        o == RoundOutcome.correct
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 16,
                        color: o == RoundOutcome.correct ? c.success : c.error,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: MrSpace.s1),
        Row(
          children: [
            Text(
              l10n.questionShort(1),
              style: t.caption.copyWith(color: c.inkMuted),
            ),
            const Spacer(),
            Text(
              l10n.questionShort(outcomes.length),
              style: t.caption.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ],
    );
  }
}
