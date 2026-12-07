import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/game/domain/entities/category.dart';
import 'package:mindrush/features/game/domain/entities/question.dart';
import 'package:mindrush/features/game/presentation/game_page.dart';
import 'package:mindrush/features/game/presentation/solo_results_page.dart';
import 'package:mindrush/features/home/presentation/home_page.dart';

import '../../helpers/fakes.dart' as helpers;
import 'fakes.dart';

Question _q(int i) => Question(
  public: PublicQuestion(
    id: 'q$i',
    category: Category.science,
    difficulty: Difficulty.easy,
    prompt: 'Prompt $i',
    options: ['Alpha $i', 'Bravo $i', 'Charlie $i', 'Delta $i'],
  ),
  correctIndex: 1,
  explanation: 'Fact $i',
);

void main() {
  late FakeClock clock;

  setUp(() => clock = FakeClock(DateTime.utc(2026)));
  tearDown(Get.reset);

  /// Moves the fake clock and the test's fake timers forward together.
  Future<void> advance(WidgetTester t, Duration d) async {
    const step = Duration(milliseconds: 100);
    for (var left = d; left > Duration.zero; left -= step) {
      clock.advance(step);
      await t.pump(step);
    }
  }

  Future<void> launch(WidgetTester t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MindRushApp(
        settings: AppSettingsController(),
        services: helpers.fakeServices(
          auth: helpers.FakeAuthRepository(signedIn: helpers.signedInGuest),
          clock: clock,
          questions: FakeQuestionRepository([_q(1), _q(2), _q(3)]),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('quick play: countdown, answer, timeouts, results, replay', (
    t,
  ) async {
    await launch(t);
    expect(find.byType(HomePage), findsOneWidget);

    await t.tap(find.text('Play now'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(GamePage), findsOneWidget);
    expect(find.text('Get ready'), findsOneWidget);
    // The countdown is centered horizontally.
    expect(t.getCenter(find.text('Get ready')).dx, closeTo(390 / 2, 1));

    await advance(t, const Duration(seconds: 3));
    expect(find.text('Prompt 1'), findsOneWidget);
    expect(find.text('QUESTION 1 OF 3'), findsOneWidget);

    // Correct answer after ~1.5 s.
    await advance(t, const Duration(milliseconds: 1500));
    await t.tap(find.text('Bravo 1'));
    await t.pump();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Fact 1'), findsOneWidget);
    expect(find.text('Report question'), findsOneWidget);

    // Wrong answer on question 2.
    await advance(t, const Duration(seconds: 3));
    expect(find.text('Prompt 2'), findsOneWidget);
    await t.tap(find.text('Delta 2'));
    await t.pump();
    expect(find.text('Incorrect'), findsOneWidget);
    expect(find.text('The answer is Bravo 2'), findsOneWidget);

    // Question 3 times out.
    await advance(t, const Duration(seconds: 3));
    expect(find.text('Prompt 3'), findsOneWidget);
    await advance(t, const Duration(seconds: 15));
    expect(find.text("Time's up"), findsOneWidget);
    expect(find.text('Results in 3s'), findsOneWidget);

    await advance(t, const Duration(seconds: 3));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SoloResultsPage), findsOneWidget);
    expect(find.text('1 of 3 correct'), findsOneWidget);
    expect(find.text('New personal best'), findsOneWidget);
    // 100 + bonus for 13.5 s left of 15 s = 145.
    expect(find.text('145'), findsOneWidget);
    // Rewards are saved: 10 XP for playing + 5 per correct answer.
    await t.scrollUntilVisible(find.byKey(const Key('reward-summary')), 200);
    expect(find.text('+15 XP'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);

    await t.tap(find.text('Play again'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Get ready'), findsOneWidget);
  });

  testWidgets('quitting asks for confirmation and returns home', (t) async {
    await launch(t);
    await t.tap(find.text('Play now'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await advance(t, const Duration(seconds: 3));

    await t.tap(find.byTooltip('Close'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Leave this game?'), findsOneWidget);

    await t.tap(find.text('Keep playing'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(GamePage), findsOneWidget);

    await t.tap(find.byTooltip('Close'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Leave'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(GamePage), findsNothing);
  });

  testWidgets('category select enables Start after picking', (t) async {
    await launch(t);
    await t.tap(find.text('Choose Category'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));

    expect(find.text('Choose a category to start'), findsOneWidget);
    await t.tap(find.text('History'));
    await t.pump();
    expect(find.text('Start · 10 questions'), findsOneWidget);
    expect(find.text('History · Medium · 15 s per question'), findsOneWidget);

    await t.ensureVisible(find.text('Hard'));
    await t.pump();
    await t.tap(find.text('Hard'));
    await t.pump();
    expect(find.text('History · Hard · 15 s per question'), findsOneWidget);
  });
}
