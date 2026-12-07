import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/material.dart';
import '../../leaderboard/presentation/leaderboard_page.dart';
import '../../profile/presentation/name_prompt.dart';
import '../../profile/presentation/profile_page.dart';
import 'home_controller.dart';
import 'home_page.dart';
import 'shell_controller.dart';

/// Root screen with bottom navigation (Home, Leaderboard, Profile).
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
              LeaderboardPage(
                onPlay: () => Get.find<HomeController>().quickPlay(),
              ),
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
