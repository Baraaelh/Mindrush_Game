import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/mr_button.dart';
import 'session_controller.dart';

/// Shown while the session starts; SessionController routes away from it.
class SplashPage extends GetView<SessionController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MrSpace.s6),
          // Full width, so the column is centered and not pinned to the
          // start edge (the Scaffold body gives loose constraints).
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const Spacer(flex: 3),
                const BrandMark(size: 56),
                const SizedBox(height: MrSpace.s5),
                Text(l10n.appTitle, style: t.displayLg.copyWith(color: c.ink)),
                const SizedBox(height: MrSpace.s2),
                Text(
                  l10n.splashTagline,
                  textAlign: TextAlign.center,
                  style: t.body.copyWith(color: c.inkMuted),
                ),
                const Spacer(flex: 2),
                Obx(() {
                  if (controller.status.value == SessionStatus.failed) {
                    return Column(
                      children: [
                        Text(
                          l10n.splashErrorTitle,
                          style: t.titleMd.copyWith(color: c.ink),
                        ),
                        const SizedBox(height: MrSpace.s1),
                        Text(
                          l10n.connectionErrorBody,
                          textAlign: TextAlign.center,
                          style: t.caption.copyWith(color: c.inkMuted),
                        ),
                        const SizedBox(height: MrSpace.s4),
                        MrButton(
                          label: l10n.tryAgain,
                          icon: Icons.refresh_rounded,
                          onPressed: controller.retry,
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      SizedBox(
                        width: 240,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(MrRadius.pill),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            color: c.secondary400,
                            backgroundColor: c.surface300,
                          ),
                        ),
                      ),
                      const SizedBox(height: MrSpace.s3),
                      Text(
                        l10n.splashLoading,
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: MrSpace.s6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
