import 'package:get/get.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';
import 'mr_icon_button.dart';

/// Pushed page with the design's back button + title header.
class MrPage extends StatelessWidget {
  const MrPage({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MrSpace.s4,
            MrSpace.s2,
            MrSpace.s5,
            MrSpace.s8,
          ),
          children: [
            Row(
              children: [
                MrIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: context.l10n.backTooltip,
                  mirrorInRtl: true,
                  onPressed: Get.back<void>,
                ),
                const SizedBox(width: MrSpace.s2),
                Expanded(
                  child: Text(title, style: t.titleMd.copyWith(color: c.ink)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: MrSpace.s1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
