import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../profile/presentation/name_prompt.dart';
import '../../profile/presentation/profile_page.dart';
import 'home_page.dart';
import 'shell_controller.dart';

/// Root screen with bottom navigation (Home, Leaderboard, Profile).
/// Tab contents are placeholders until their milestones.
class ShellPage extends GetView<ShellController> {
  const ShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      (l10n.navHome, Icons.home_outlined, Icons.home_rounded),
      (l10n.navLeaderboard, Icons.emoji_events_outlined, Icons.emoji_events),
      (l10n.navProfile, Icons.person_outline_rounded, Icons.person_rounded),
    ];
    return Obx(
      () => Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: controller.index.value,
            children: [
              const NamePromptListener(child: HomePage()),
              _PlaceholderTab(title: tabs[1].$1),
              const ProfilePage(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.index.value,
          onDestinationSelected: controller.select,
          destinations: [
            for (final t in tabs)
              NavigationDestination(
                icon: Icon(t.$2),
                selectedIcon: Icon(t.$3),
                label: t.$1,
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Padding(
      padding: const EdgeInsetsDirectional.all(MrSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: MrSpace.s4),
          Text(title, style: t.titleLg.copyWith(color: c.ink)),
          const SizedBox(height: MrSpace.s2),
          Text(
            context.l10n.placeholderComingSoon,
            style: t.body.copyWith(color: c.inkMuted),
          ),
          const Spacer(),
          if (kDebugMode)
            MrButton(
              label: context.l10n.openGallery,
              variant: MrButtonVariant.secondary,
              icon: Icons.widgets_outlined,
              expand: true,
              onPressed: () => Get.toNamed<void>(AppRoutes.gallery),
            ),
        ],
      ),
    );
  }
}
