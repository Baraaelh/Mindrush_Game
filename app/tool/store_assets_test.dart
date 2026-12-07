// Renders the app icon, Play Store graphics and screenshots.
//
//   cd app
//   fvm flutter test tool/store_assets_test.dart --update-goldens
//   fvm dart run flutter_launcher_icons
//
// Outputs: assets/branding/*.png (launcher icon sources) and docs/store/.
// Not part of the normal test run (it lives outside test/).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/theme/app_theme.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/home/presentation/shell_controller.dart';
import 'package:mindrush/features/leaderboard/domain/leaderboard.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/rewards/domain/progression.dart';
import 'package:mindrush/shared/widgets/brand_mark.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

import '../test/helpers/fake_progression.dart';
import '../test/helpers/fakes.dart';

const _c = MrColors.dark;

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
    );
  }
  await loader.load();
}

Future<void> _size(WidgetTester t, Size logical, double dpr) async {
  t.view.physicalSize = logical * dpr;
  t.view.devicePixelRatio = dpr;
  addTearDown(t.view.reset);
}

/// Plain themed canvas for graphics that are not app screens.
Widget _canvas(Widget child, {bool arabic = false}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.build(brightness: Brightness.dark, arabic: arabic),
  home: Material(type: MaterialType.transparency, child: child),
);

class _IconArt extends StatelessWidget {
  const _IconArt({required this.markSize, this.background = true});
  final double markSize;
  final bool background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: background
          ? const RadialGradient(
              center: Alignment(-0.3, -0.4),
              radius: 1.2,
              colors: [Color(0xFF262A4D), Color(0xFF101224)],
            )
          : null,
    ),
    child: markSize > 0
        ? Center(child: BrandMark(size: markSize))
        : const SizedBox.expand(),
  );
}

void main() {
  setUpAll(() async {
    await _font('Sora', ['assets/fonts/Sora-Variable.ttf']);
    await _font('IBM Plex Sans', ['assets/fonts/IBMPlexSans-Variable.ttf']);
    await _font('IBM Plex Sans Arabic', [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/IBMPlexSansArabic-$w.ttf',
    ]);
    await _font('MaterialIcons', [
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}'
          '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });
  tearDown(Get.reset);

  testWidgets('launcher icon sources', (t) async {
    await _size(t, const Size(1024, 1024), 1);
    // Full icon (legacy launcher, iOS, Play hi-res icon).
    await t.pumpWidget(_canvas(const _IconArt(markSize: 500)));
    await expectLater(
      find.byType(_IconArt),
      matchesGoldenFile('../assets/branding/icon.png'),
    );
    // Adaptive icon: gradient background layer, and the mark filling the
    // 66% safe zone (no extra inset, see pubspec).
    await t.pumpWidget(_canvas(const _IconArt(markSize: 0)));
    await expectLater(
      find.byType(_IconArt),
      matchesGoldenFile('../assets/branding/icon_background.png'),
    );
    await t.pumpWidget(
      _canvas(
        const ColoredBox(
          color: Color(0x00000000),
          child: _IconArt(markSize: 300, background: false),
        ),
      ),
    );
    await expectLater(
      find.byType(_IconArt),
      matchesGoldenFile('../assets/branding/icon_foreground.png'),
    );
  });

  testWidgets('play hi-res icon 512', (t) async {
    await _size(t, const Size(512, 512), 1);
    await t.pumpWidget(_canvas(const _IconArt(markSize: 250)));
    await expectLater(
      find.byType(_IconArt),
      matchesGoldenFile('../../docs/store/play-icon-512.png'),
    );
  });

  for (final lang in ['en', 'ar']) {
    final ar = lang == 'ar';

    testWidgets('feature graphic $lang', (t) async {
      await _size(t, const Size(1024, 500), 1);
      await t.pumpWidget(
        _canvas(
          arabic: ar,
          Directionality(
            textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
            child: Builder(
              builder: (context) {
                final text = context.mrText;
                return DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1B1E35), Color(0xFF101224)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 72),
                    child: Row(
                      children: [
                        const BrandMark(size: 150),
                        const SizedBox(width: 56),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MindRush',
                                style: text.displayXl.copyWith(
                                  fontFamily: MrFonts.display,
                                  fontSize: 76,
                                  color: _c.ink,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                ar
                                    ? 'معارك أسئلة سريعة مع أصحابك'
                                    : 'Fast trivia battles with friends',
                                style: text.titleLg.copyWith(
                                  fontSize: 34,
                                  color: _c.secondary400,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                ar
                                    ? '15 ثانية لكل سؤال · غرف خاصة · ترتيب أسبوعي'
                                    : '15 seconds a question · Private rooms · Weekly leaderboard',
                                style: text.body.copyWith(
                                  fontSize: 22,
                                  color: _c.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/store/feature-graphic-$lang.png'),
      );
    });

    testWidgets('phone screenshots $lang', (t) async {
      // 1080 x 1920 (9:16), as Google Play recommends.
      await _size(t, const Size(432, 768), 2.5);
      final now = DateTime.utc(2026, 12, 9, 16, 48);
      final clock = FakeClock(now);
      final today = GameCalendar.dayOf(now);
      final profiles = InMemoryProfileRepository()
        ..put(
          PlayerProfile(
            uid: signedInGuest.uid,
            displayName: ar ? 'يوسف' : 'Yousef',
            avatar: AvatarKey.crown,
            frame: FrameKey.aurora,
            totalXp: 2840,
            coins: 1250,
            unlocked: const ['avatar:crown', 'frame:aurora', 'frame:gold'],
            daily: DailyStreak(day: today - 1, streak: 3),
            today: DayProgress(day: today, correct: 15, games: 2, streak: 3),
          ),
        );
      final names = ar
          ? ['رانيا', 'كريم', 'لينا', 'عمر', 'دانا', 'سامي', 'هدى', 'طارق']
          : ['Rania', 'Karim', 'Lina', 'Omar', 'Dana', 'Sami', 'Huda', 'Tariq'];
      final board = FakeLeaderboardRepository(
        myUid: signedInGuest.uid,
        weekly: [
          for (var i = 0; i < 12; i++)
            LeaderboardEntry(
              uid: 'p$i',
              name: names[i % names.length],
              avatar: AvatarKey.values[i % AvatarKey.values.length],
              frame: i == 0 ? FrameKey.gold : FrameKey.none,
              totalXp: 9000 - i * 500,
              score: 9840 - i * 420,
            ),
          LeaderboardEntry(
            uid: signedInGuest.uid,
            name: ar ? 'يوسف' : 'Yousef',
            avatar: AvatarKey.crown,
            frame: FrameKey.aurora,
            totalXp: 2840,
            score: 4200,
          ),
        ],
      );
      await t.pumpWidget(
        MindRushApp(
          settings: AppSettingsController()..setLocale(Locale(lang)),
          services: fakeServices(
            auth: FakeAuthRepository(signedIn: signedInGuest),
            profiles: profiles,
            clock: clock,
            leaderboard: board,
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> shot(int n, String name) async {
        await t.pumpAndSettle();
        await expectLater(
          find.byType(MindRushApp),
          matchesGoldenFile('../../docs/store/screenshots/$lang/$n-$name.png'),
        );
      }

      await shot(1, 'home');

      await t.tap(find.text(ar ? 'العب الآن' : 'Play now'));
      await t.pump();
      // Past the countdown, a few seconds into the first question.
      for (var i = 0; i < 12; i++) {
        clock.advance(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
      }
      await expectLater(
        find.byType(MindRushApp),
        matchesGoldenFile('../../docs/store/screenshots/$lang/2-question.png'),
      );
      Get.until((route) => route.isFirst);
      await t.pumpAndSettle();

      Get.find<ShellController>().select(1);
      await shot(3, 'leaderboard');
      Get.find<ShellController>().select(0);
      await t.pumpAndSettle();

      await t.tap(find.text(ar ? 'كل المهام' : 'All missions'));
      await shot(4, 'missions');
      Get.back<void>();
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('coin-pill')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('shop-item-avatar:comet')));
      await shot(5, 'shop');
    });
  }
}
