import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/home/presentation/home_page.dart';
import 'package:mindrush/features/leaderboard/domain/leaderboard.dart';
import 'package:mindrush/features/leaderboard/presentation/leaderboard_controller.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/rewards/domain/progression.dart';
import 'package:mindrush/features/rewards/presentation/missions_page.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

import '../../helpers/fake_progression.dart';
import '../../helpers/fakes.dart';

void main() {
  final now = DateTime.utc(2026, 12, 9, 10);
  final today = GameCalendar.dayOf(now);
  late InMemoryProfileRepository profiles;
  late FakeLeaderboardRepository board;

  tearDown(Get.reset);

  LeaderboardEntry entry(String uid, String name, int score) =>
      LeaderboardEntry(
        uid: uid,
        name: name,
        avatar: AvatarKey.wave,
        totalXp: 2000,
        score: score,
      );

  Future<void> launch(
    WidgetTester t, {
    DayProgress progress = const DayProgress(),
    List<LeaderboardEntry> entries = const [],
  }) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    profiles = InMemoryProfileRepository()
      ..put(
        PlayerProfile(
          uid: signedInGuest.uid,
          displayName: 'Lina',
          avatar: AvatarKey.orbit,
          totalXp: 480,
          coins: 100,
          today: progress,
        ),
      );
    board = FakeLeaderboardRepository(
      weekly: entries,
      myUid: signedInGuest.uid,
    );
    await t.pumpWidget(
      MindRushApp(
        settings: AppSettingsController(),
        services: fakeServices(
          auth: FakeAuthRepository(signedIn: signedInGuest),
          profiles: profiles,
          clock: FakeClock(now),
          leaderboard: board,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Home: claim the daily reward', (t) async {
    await launch(t);
    expect(find.byType(HomePage), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('claim-daily')), 200);
    expect(find.text('Day 1 · +20 coins'), findsOneWidget);

    await t.tap(find.byKey(const Key('claim-daily')));
    await t.pumpAndSettle();
    expect(find.text('Daily reward'), findsWidgets);
    expect(find.text('+20'), findsOneWidget);
    await t.tap(find.text('Collect'));
    await t.pumpAndSettle();

    expect(profiles.docs[signedInGuest.uid]!.coins, 120);
    expect(find.byKey(const Key('claim-daily')), findsNothing);
    expect(find.text('Day 1 of 7 · back tomorrow for day 2'), findsOneWidget);
  });

  testWidgets('Missions: a finished mission pays and levels up', (t) async {
    await launch(t, progress: DayProgress(day: today, correct: 15, games: 1));
    await t.scrollUntilVisible(find.text('All missions'), 200);
    await t.tap(find.text('All missions'));
    await t.pumpAndSettle();
    expect(find.byType(MissionsPage), findsOneWidget);
    expect(find.text('Answer 15 questions correctly'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);

    await t.tap(find.byKey(const Key('claim-correct15')));
    await t.pumpAndSettle();
    expect(find.text('Mission complete'), findsOneWidget);
    expect(find.text('Level up! You reached level 2'), findsOneWidget);
    await t.tap(find.text('Collect'));
    await t.pumpAndSettle();

    final p = profiles.docs[signedInGuest.uid]!;
    expect(p.totalXp, 530);
    expect(p.coins, 130);
    expect(find.byKey(const Key('claim-correct15')), findsNothing);
    expect(find.text('Claimed'), findsOneWidget);
  });

  testWidgets('Leaderboard: podium, pinned rank, all-time, empty and retry', (
    t,
  ) async {
    await launch(
      t,
      entries: [
        for (var i = 0; i < 55; i++) entry('p$i', 'Player $i', 9000 - i * 100),
        entry(signedInGuest.uid, 'Lina', 100),
      ],
    );
    // Home teaser shows the top three and the player's own rank.
    await t.scrollUntilVisible(find.text('Weekly leaderboard'), 200);
    await t.pumpAndSettle();
    expect(find.text('Player 0'), findsOneWidget);
    expect(find.text('Lina'), findsWidgets);

    await t.tap(find.text('See all'));
    await t.pumpAndSettle();
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.textContaining('Resets in'), findsOneWidget);
    expect(find.byKey(const Key('my-rank-row')), findsOneWidget);
    expect(find.text('56'), findsWidgets);

    await t.tap(find.text('All-time'));
    await t.pumpAndSettle();
    expect(find.text('Best totals since launch'), findsOneWidget);

    // A failed load offers a retry; an empty week invites a first match.
    board
      ..weekly.clear()
      ..nextFailure = const NetworkFailure();
    await t.tap(find.text('Weekly'));
    await Get.find<LeaderboardController>().reload();
    await t.pumpAndSettle();
    expect(find.text("Couldn't load. Check your connection."), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('No scores yet this week'), findsOneWidget);
    expect(find.text('Play now'), findsWidgets);
  });
}
