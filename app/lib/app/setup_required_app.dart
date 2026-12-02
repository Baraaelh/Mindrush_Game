import '../core/theme/app_theme.dart';
import '../core/ui/material.dart';

/// Shown when Firebase could not start, usually because
/// `flutterfire configure` has not been run yet. Developer-facing.
class SetupRequiredApp extends StatelessWidget {
  const SetupRequiredApp({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(brightness: Brightness.dark, arabic: false),
      home: Builder(
        builder: (context) {
          final c = context.mrColors;
          final t = context.mrText;
          return Scaffold(
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(MrSpace.s6),
                children: [
                  Icon(Icons.build_circle_outlined, size: 48, color: c.warning),
                  const SizedBox(height: MrSpace.s4),
                  Text(
                    'Firebase setup needed',
                    style: t.titleLg.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: MrSpace.s2),
                  Text(
                    'Run `flutterfire configure` in the app folder, then '
                    'restart. Steps: docs/firebase-setup.md',
                    style: t.body.copyWith(color: c.inkMuted),
                  ),
                  const SizedBox(height: MrSpace.s4),
                  SelectableText(
                    '$error',
                    style: t.caption.copyWith(color: c.error),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
