import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/answer_option.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/inline_message.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/timer_ring.dart';
import 'onboarding_controller.dart';

class OnboardingPage extends GetView<OnboardingController> {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MrSpace.s5,
              MrSpace.s4,
              MrSpace.s5,
              MrSpace.s4,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 20),
                      const SizedBox(width: MrSpace.s2),
                      Text(
                        l10n.appTitle,
                        style: t.titleMd.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: MrSpace.s6),
                  const _Preview(),
                  const SizedBox(height: MrSpace.s6),
                  Text(
                    l10n.onboardingHeadline,
                    style: t.displayLg.copyWith(fontSize: 30, color: c.ink),
                  ),
                  const SizedBox(height: MrSpace.s2),
                  Text(
                    l10n.onboardingBody,
                    style: t.body.copyWith(color: c.inkMuted),
                  ),
                  const SizedBox(height: MrSpace.s6),
                  Obx(() {
                    final busy = controller.busy.value;
                    final notice = controller.notice.value;
                    final message = switch (notice) {
                      OnboardingNotice.none => null,
                      OnboardingNotice.googleCancelled => InlineMessage(
                        title: l10n.signInCancelledTitle,
                        body: l10n.signInCancelledBody,
                      ),
                      OnboardingNotice.googleFailed => InlineMessage(
                        title: l10n.signInErrorTitle,
                        body: l10n.connectionErrorBody,
                        tone: InlineMessageTone.error,
                      ),
                      OnboardingNotice.guestFailed => InlineMessage(
                        title: l10n.guestErrorTitle,
                        body: l10n.connectionErrorBody,
                        tone: InlineMessageTone.error,
                      ),
                      OnboardingNotice.popupBlocked => InlineMessage(
                        title: l10n.popupBlockedTitle,
                        body: l10n.popupBlockedBody,
                        tone: InlineMessageTone.error,
                      ),
                      OnboardingNotice.providerDisabled => InlineMessage(
                        title: l10n.signInErrorTitle,
                        body: l10n.providerDisabledBody,
                        tone: InlineMessageTone.error,
                      ),
                    };
                    final idle = busy == OnboardingBusy.none;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (message != null) ...[
                          message,
                          const SizedBox(height: MrSpace.s3),
                        ],
                        MrButton(
                          label: l10n.playAsGuest,
                          icon: Icons.bolt_rounded,
                          expand: true,
                          glow: idle,
                          onPressed: idle ? controller.playAsGuest : null,
                        ),
                        const SizedBox(height: MrSpace.s3),
                        MrButton(
                          label: busy == OnboardingBusy.google
                              ? l10n.connectingGoogle
                              : notice == OnboardingNotice.googleFailed
                              ? l10n.tryAgain
                              : l10n.continueWithGoogle,
                          icon: Icons.g_mobiledata_rounded,
                          variant: MrButtonVariant.secondary,
                          expand: true,
                          onPressed: idle
                              ? controller.continueWithGoogle
                              : null,
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: MrSpace.s4),
                  Text(
                    l10n.legalNotice,
                    textAlign: TextAlign.center,
                    style: t.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small static gameplay teaser built from the real components.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return ExcludeSemantics(
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            PositionedDirectional(
              top: 12,
              start: 0,
              end: 56,
              child: Transform.rotate(
                angle: -0.04,
                child: Container(
                  padding: const EdgeInsetsDirectional.all(MrSpace.s4),
                  decoration: BoxDecoration(
                    color: c.surface100,
                    borderRadius: BorderRadius.circular(MrRadius.lg),
                    border: Border.all(color: c.borderSubtle),
                    boxShadow: context.mrElevation.e2,
                  ),
                  child: Text(
                    l10n.onboardingTeaser,
                    style: t.label.copyWith(color: c.ink, fontSize: 15),
                  ),
                ),
              ),
            ),
            const PositionedDirectional(
              top: 0,
              end: 8,
              child: TimerRing(
                remaining: Duration(seconds: 9),
                total: Duration(seconds: 15),
              ),
            ),
            PositionedDirectional(
              top: 104,
              start: 24,
              end: 24,
              child: Transform.rotate(
                angle: 0.03,
                child: AnswerOption(
                  keyLabel: l10n.answerKeys.split(',')[1],
                  text: l10n.sampleAnswerJupiter,
                  state: AnswerState.correct,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
