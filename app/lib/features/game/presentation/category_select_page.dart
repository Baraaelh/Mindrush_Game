import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/category_card.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_segmented_control.dart';
import '../domain/entities/category.dart';
import '../domain/entities/game_config.dart';
import 'category_select_controller.dart';
import 'category_visuals.dart';

class CategorySelectPage extends GetView<CategorySelectController> {
  const CategorySelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    const defaults = GameConfig(languageCode: 'en');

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
                        icon: Icons.arrow_back_rounded,
                        tooltip: l10n.backTooltip,
                        mirrorInRtl: true,
                        onPressed: Get.back<void>,
                      ),
                      const SizedBox(width: MrSpace.s2),
                      Text(
                        l10n.soloGameTitle,
                        style: t.titleMd.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: MrSpace.s1,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: MrSpace.s3),
                        Text(
                          l10n.pickCategory,
                          style: t.titleLg.copyWith(color: c.ink),
                        ),
                        const SizedBox(height: MrSpace.s1),
                        Text(
                          l10n.pickCategorySubtitle(
                            defaults.questionCount,
                            defaults.questionDuration.inSeconds,
                          ),
                          style: t.body.copyWith(color: c.inkMuted),
                        ),
                        const SizedBox(height: MrSpace.s5),
                        Obx(() {
                          // Rows of two equal-height cards; height follows the
                          // content so long names and large text never clip.
                          const cats = Category.values;
                          return Column(
                            children: [
                              for (var i = 0; i < cats.length; i += 2) ...[
                                if (i > 0) const SizedBox(height: MrSpace.s3),
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (final cat
                                          in cats.skip(i).take(2)) ...[
                                        if (cat != cats[i])
                                          const SizedBox(width: MrSpace.s3),
                                        Expanded(
                                          child: CategoryCard(
                                            icon: cat.icon,
                                            name: cat.name(l10n),
                                            meta: cat.description(l10n),
                                            accent: cat.cyanAccent
                                                ? CategoryAccent.cyan
                                                : CategoryAccent.violet,
                                            selected:
                                                controller.selected.value ==
                                                cat,
                                            onTap: () => controller.toggle(cat),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          );
                        }),
                        const SizedBox(height: MrSpace.s6),
                        Text(
                          l10n.difficultyLabel.toUpperCase(),
                          style: t.overline.copyWith(color: c.inkMuted),
                        ),
                        const SizedBox(height: MrSpace.s2),
                        Obx(
                          () => MrSegmentedControl<Difficulty>(
                            selected: controller.difficulty.value,
                            onChanged: (d) => controller.difficulty.value = d,
                            segments: [
                              for (final d in Difficulty.values)
                                MrSegment(
                                  value: d,
                                  label: d.label(l10n),
                                  icon: Icons.signal_cellular_alt_rounded,
                                ),
                            ],
                          ),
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
                  MrSpace.s3,
                ),
                child: Obx(() {
                  final cfg = controller.pendingConfig;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MrButton(
                        label: cfg == null
                            ? l10n.startButton
                            : l10n.startWithCount(cfg.questionCount),
                        icon: cfg == null ? null : Icons.bolt_rounded,
                        expand: true,
                        glow: cfg != null,
                        onPressed: cfg == null ? null : controller.start,
                      ),
                      const SizedBox(height: MrSpace.s2),
                      Text(
                        cfg == null
                            ? l10n.chooseCategoryHint
                            : l10n.startSummary(
                                categoryLabel(cfg.category, l10n),
                                difficultyLabel(cfg.difficulty, l10n),
                                cfg.questionDuration.inSeconds,
                              ),
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
