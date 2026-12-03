import 'dart:async';

import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/answer_option.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_chip.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../../shared/widgets/segmented_progress.dart';
import '../../../shared/widgets/timer_ring.dart';
import '../domain/entities/match_state.dart';
import '../domain/entities/question.dart';
import 'category_visuals.dart';
import 'game_controller.dart';
import 'widgets/countdown_view.dart';
import 'widgets/feedback_strip.dart';
import 'widgets/report_sheet.dart';

class GamePage extends GetView<GameController> {
  const GamePage({super.key});

  Future<void> _confirmQuit(BuildContext context) async {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final multiplayer = controller.multiplayer;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface100,
        title: Text(
          multiplayer ? l10n.leaveMatchTitle : l10n.quitTitle,
          style: t.titleMd.copyWith(color: c.ink),
        ),
        content: Text(
          multiplayer ? l10n.leaveMatchBody : l10n.quitBody,
          style: t.body.copyWith(color: c.inkMuted),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          MrButton(
            label: l10n.quitCancel,
            variant: MrButtonVariant.ghost,
            size: MrButtonSize.medium,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          MrButton(
            label: l10n.quitConfirm,
            size: MrButtonSize.medium,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (leave ?? false) await controller.quit();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmQuit(context));
      },
      child: Scaffold(
        body: SafeArea(
          child: Obx(() {
            if (controller.loadFailed.value) {
              return _LoadError(onRetry: controller.start);
            }
            final s = controller.state.value;
            return switch (s) {
              MatchLoading() || MatchFinished() => const Center(
                child: CircularProgressIndicator(),
              ),
              MatchCountdown() => CountdownView(
                state: s,
                remaining: controller.remaining(s.endsAt),
              ),
              QuestionActive() || Reveal() => _GameplayView(
                state: s,
                onQuit: () => _confirmQuit(context),
              ),
            };
          }),
        ),
      ),
    );
  }
}

class _GameplayView extends GetView<GameController> {
  const _GameplayView({required this.state, required this.onQuit});

  final MatchState state;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final s = state;

    final (PublicQuestion q, int index, int total, int score) = switch (s) {
      QuestionActive() => (s.question, s.index, s.total, s.score),
      Reveal() => (s.question, s.index, s.total, s.score),
      _ => throw StateError('Unexpected state $s'),
    };
    final reveal = s is Reveal ? s : null;
    final (Duration timeLeft, Duration limit) = switch (s) {
      QuestionActive() => (controller.remaining(s.deadline), s.limit),
      Reveal() => (s.timeLeft, s.limit),
      _ => (Duration.zero, Duration.zero),
    };
    final keys = l10n.answerKeys.split(',');

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MrSpace.s4,
        MrSpace.s2,
        MrSpace.s5,
        MrSpace.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MrIconButton(
                icon: Icons.close_rounded,
                tooltip: l10n.closeTooltip,
                onPressed: onQuit,
              ),
              const SizedBox(width: MrSpace.s2),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: MrChip(
                    parts: [q.category.name(l10n), q.difficulty.label(l10n)],
                  ),
                ),
              ),
              const SizedBox(width: MrSpace.s2),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.scoreLabel.toUpperCase(),
                    style: t.overline.copyWith(fontSize: 10, color: c.inkMuted),
                  ),
                  Text(
                    formatInt(score),
                    style: t.numeric.copyWith(
                      fontSize: 22,
                      height: 1.1,
                      color: c.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: MrSpace.s4),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: MrSpace.s1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.questionXofY(index + 1, total).toUpperCase(),
                  style: t.overline.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: MrSpace.s2),
                SegmentedProgress(total: total, current: index),
              ],
            ),
          ),
          const SizedBox(height: MrSpace.s3),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.only(start: MrSpace.s1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _QuestionCard(
                    prompt: q.prompt,
                    explanation: reveal?.explanation,
                    timer: TimerRing(remaining: timeLeft, total: limit),
                  ),
                  const SizedBox(height: MrSpace.s4),
                  for (var i = 0; i < q.options.length; i++) ...[
                    AnswerOption(
                      keyLabel: keys[i],
                      text: q.options[i],
                      state: _answerState(i, reveal, s),
                      onTap: () => controller.select(i),
                    ),
                    const SizedBox(height: MrSpace.s3),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: MrSpace.s1),
            child:
                reveal == null && s is QuestionActive && s.selectedIndex != null
                ? _LockedFooter(state: s)
                : reveal == null
                ? Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: MrSpace.s4,
                    ),
                    child: Text(
                      l10n.tapToLock,
                      textAlign: TextAlign.center,
                      style: t.label.copyWith(color: c.inkMuted),
                    ),
                  )
                : _RevealFooter(reveal: reveal),
          ),
        ],
      ),
    );
  }

  static AnswerState _answerState(int i, Reveal? r, MatchState s) {
    if (r == null) {
      if (s is QuestionActive && s.selectedIndex != null) {
        if (i != s.selectedIndex) return AnswerState.disabled;
        return s.pendingSend ? AnswerState.pending : AnswerState.selected;
      }
      return AnswerState.idle;
    }
    if (i == r.correctIndex) {
      return r.selectedIndex == i
          ? AnswerState.correct
          : AnswerState.correctReveal;
    }
    if (i == r.selectedIndex) return AnswerState.incorrect;
    return AnswerState.disabled;
  }
}

/// Multiplayer: answer sent (or pending), waiting for the others.
class _LockedFooter extends StatelessWidget {
  const _LockedFooter({required this.state});

  final QuestionActive state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final pending = state.pendingSend;
    final progress = state.playerCount == null
        ? null
        : l10n.answeredOfPlayers(state.answeredCount ?? 0, state.playerCount!);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: MrSpace.s3),
      child: Container(
        padding: const EdgeInsetsDirectional.all(MrSpace.s4),
        decoration: BoxDecoration(
          color: c.surface200,
          borderRadius: BorderRadius.circular(MrRadius.lg),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                pending ? Icons.schedule_rounded : Icons.lock_outline_rounded,
                color: c.primary300,
                size: 20,
              ),
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.answerLockedTitle,
                    style: t.titleMd.copyWith(color: c.ink),
                  ),
                  Text(
                    pending
                        ? l10n.sendingAnswer
                        : [l10n.waitingOthers, ?progress].join(' · '),
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.prompt,
    required this.timer,
    this.explanation,
  });

  final String prompt;
  final String? explanation;
  final Widget timer;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    const ring = MrSize.timerRing;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsetsDirectional.only(top: ring / 2),
          padding: const EdgeInsetsDirectional.fromSTEB(
            MrSpace.s5,
            ring / 2 + MrSpace.s4,
            MrSpace.s5,
            MrSpace.s5,
          ),
          decoration: BoxDecoration(
            color: c.surface100,
            borderRadius: BorderRadius.circular(MrRadius.xl),
            border: Border.all(color: c.borderSubtle),
            boxShadow: context.mrElevation.e2,
          ),
          child: Column(
            children: [
              Text(
                prompt,
                textAlign: TextAlign.center,
                style: t.question.copyWith(color: c.ink),
              ),
              if (explanation != null && explanation!.isNotEmpty) ...[
                const SizedBox(height: MrSpace.s2),
                Text(
                  explanation!,
                  textAlign: TextAlign.center,
                  style: t.caption.copyWith(color: c.inkMuted),
                ),
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c.bgBase, width: 4),
          ),
          child: timer,
        ),
      ],
    );
  }
}

class _RevealFooter extends GetView<GameController> {
  const _RevealFooter({required this.reveal});

  final Reveal reveal;

  Future<void> _report(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await showReportSheet(context);
    if (picked == null) return;
    await controller.report(reveal.question.id, picked.reason, picked.note);
    if (context.mounted) showMrToast(context, l10n.reportThanks);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final left = controller.remaining(reveal.nextAt);
    final span = reveal.nextAt.difference(reveal.revealedAt);
    final progress = span.inMilliseconds == 0
        ? 1.0
        : 1 - left.inMilliseconds / span.inMilliseconds;
    final secs = (left.inMilliseconds / 1000).ceil();
    final alreadyReported = controller.reported.contains(reveal.question.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FeedbackStrip(reveal: reveal),
        const SizedBox(height: MrSpace.s2),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(MrRadius.pill),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 4,
                  color: c.secondary400,
                  backgroundColor: c.surface300,
                ),
              ),
            ),
            const SizedBox(width: MrSpace.s3),
            Text(
              reveal.isLast ? l10n.resultsIn(secs) : l10n.nextQuestionIn(secs),
              maxLines: 1,
              style: t.caption.copyWith(color: c.inkMuted),
            ),
            Flexible(
              // The bar gets a quarter of the leftover width; the report
              // action gets the rest and only truncates on very narrow
              // screens or very large text.
              flex: 3,
              child: TextButton.icon(
                onPressed: alreadyReported ? null : () => _report(context),
                style: TextButton.styleFrom(
                  minimumSize: const Size(MrSize.touchMin, MrSize.touchMin),
                  foregroundColor: c.inkMuted,
                ),
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: Text(
                  l10n.reportQuestion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MrSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: c.errorTint,
                borderRadius: BorderRadius.circular(MrRadius.xl),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: c.error,
                size: 36,
              ),
            ),
            const SizedBox(height: MrSpace.s5),
            Text(l10n.loadErrorTitle, style: t.titleMd.copyWith(color: c.ink)),
            const SizedBox(height: MrSpace.s2),
            Text(
              l10n.loadErrorBody,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: MrSpace.s5),
            MrButton(
              label: l10n.tryAgain,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
