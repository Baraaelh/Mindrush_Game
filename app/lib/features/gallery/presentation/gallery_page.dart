import 'package:get/get.dart';

import '../../../core/config/app_settings_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/answer_option.dart';
import '../../../shared/widgets/category_card.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/player_row.dart';
import '../../../shared/widgets/timer_ring.dart';
import '../../../shared/widgets/xp_bar.dart';
import 'gallery_controller.dart';

/// Every shared component in every state, for side-by-side comparison with
/// design/2 Components. Use the app-bar actions to check Arabic RTL and the
/// light theme.
class GalleryPage extends GetView<GalleryController> {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final settings = Get.find<AppSettingsController>();
    final keys = l10n.answerKeys.split(',');
    final answers = [
      l10n.sampleAnswerMercury,
      l10n.sampleAnswerJupiter,
      l10n.sampleAnswerMars,
      l10n.sampleAnswerVenus,
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.bgBase,
        foregroundColor: c.ink,
        title: Text(l10n.galleryTitle, style: context.mrText.titleMd),
        actions: [
          TextButton(
            onPressed: settings.toggleLanguage,
            child: Tooltip(
              message: l10n.switchLanguageTooltip,
              child: Text(l10n.switchLanguage),
            ),
          ),
          IconButton(
            tooltip: l10n.toggleThemeTooltip,
            onPressed: settings.toggleThemeMode,
            icon: const Icon(Icons.contrast_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s5,
          MrSpace.s2,
          MrSpace.s5,
          MrSpace.s10,
        ),
        children: [
          _Section(l10n.gallerySectionButtons),
          MrButton(
            label: l10n.buttonPlayNow,
            icon: Icons.bolt_rounded,
            expand: true,
            glow: true,
            onPressed: () {},
          ),
          const SizedBox(height: MrSpace.s3),
          MrButton(label: l10n.buttonStartMatch, expand: true, onPressed: null),
          const SizedBox(height: MrSpace.s3),
          Wrap(
            spacing: MrSpace.s3,
            runSpacing: MrSpace.s3,
            children: [
              MrButton(
                label: l10n.buttonLeaveRoom,
                variant: MrButtonVariant.secondary,
                size: MrButtonSize.medium,
                onPressed: () {},
              ),
              MrButton(
                label: l10n.buttonClaim,
                variant: MrButtonVariant.accent,
                size: MrButtonSize.small,
                onPressed: () {},
              ),
              MrButton(
                label: l10n.galleryRestart,
                variant: MrButtonVariant.ghost,
                size: MrButtonSize.medium,
                icon: Icons.refresh_rounded,
                onPressed: () {},
              ),
            ],
          ),
          _Section(l10n.galleryInteractive),
          Obx(
            () => Column(
              children: [
                TimerRing(
                  remaining: controller.remaining.value,
                  total: controller.total,
                ),
                const SizedBox(height: MrSpace.s4),
                for (var i = 0; i < 4; i++) ...[
                  AnswerOption(
                    keyLabel: keys[i],
                    text: answers[i],
                    state: controller.states[i],
                    onTap: () => controller.select(i),
                  ),
                  const SizedBox(height: MrSpace.s3),
                ],
                MrButton(
                  label: l10n.galleryRestart,
                  variant: MrButtonVariant.ghost,
                  icon: Icons.refresh_rounded,
                  onPressed: controller.restart,
                ),
              ],
            ),
          ),
          _Section(l10n.gallerySectionAnswers),
          for (final (i, s) in AnswerState.values.indexed) ...[
            AnswerOption(
              keyLabel: keys[i % 4],
              text: answers[i % 4],
              state: s,
              onTap: () {},
            ),
            const SizedBox(height: MrSpace.s3),
          ],
          _Section(l10n.gallerySectionTimer),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TimerRing(
                remaining: Duration(seconds: 11),
                total: Duration(seconds: 15),
              ),
              TimerRing(
                remaining: Duration(seconds: 4),
                total: Duration(seconds: 15),
              ),
              TimerRing(remaining: Duration.zero, total: Duration(seconds: 15)),
            ],
          ),
          _Section(l10n.gallerySectionXp),
          const XpBar(level: 12, current: 2340, total: 3000),
          const SizedBox(height: MrSpace.s5),
          const XpBar(level: 12, current: 2580, total: 3000, gained: 240),
          const SizedBox(height: MrSpace.s5),
          const XpBar(level: 4, current: 120, total: 800, compact: true),
          _Section(l10n.gallerySectionPlayers),
          PlayerRow(
            rank: 1,
            name: l10n.samplePlayerRania,
            meta: l10n.levelLabel(21),
            score: 9840,
            avatar: AvatarKey.wave,
          ),
          const SizedBox(height: MrSpace.s2),
          PlayerRow(
            rank: 2,
            name: l10n.samplePlayerKarim,
            meta: l10n.levelLabel(17),
            score: 8615,
            avatar: AvatarKey.peak,
          ),
          const SizedBox(height: MrSpace.s2),
          PlayerRow(
            rank: 3,
            name: l10n.samplePlayerLina,
            meta: l10n.levelLabel(19),
            score: 8102,
            avatar: AvatarKey.orbit,
            flat: true,
          ),
          const SizedBox(height: MrSpace.s2),
          PlayerRow(
            rank: 18,
            name: l10n.samplePlayerYousef,
            meta: l10n.levelLabel(12),
            score: 4210,
            avatar: AvatarKey.slash,
            isMe: true,
          ),
          _Section(l10n.gallerySectionCategories),
          Row(
            children: [
              Expanded(
                child: CategoryCard(
                  icon: Icons.science_outlined,
                  name: l10n.sampleCategoryScience,
                  meta: l10n.sampleQuestionCount(120),
                  onTap: () {},
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: CategoryCard(
                  icon: Icons.account_balance_outlined,
                  name: l10n.sampleCategoryHistory,
                  meta: l10n.sampleQuestionCount(95),
                  selected: true,
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: MrSpace.s3),
          Row(
            children: [
              Expanded(
                child: CategoryCard(
                  icon: Icons.sports_soccer_outlined,
                  name: l10n.sampleCategoryFootball,
                  meta: l10n.sampleQuestionCount(80),
                  accent: CategoryAccent.cyan,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              const Spacer(),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: MrSpace.s8,
        bottom: MrSpace.s3,
      ),
      child: Text(
        title.toUpperCase(),
        style: context.mrText.overline.copyWith(
          color: context.mrColors.inkMuted,
        ),
      ),
    );
  }
}
