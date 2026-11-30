import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';
import 'package:mindrush/shared/widgets/mr_button.dart';
import 'package:mindrush/shared/widgets/player_row.dart';
import 'package:mindrush/shared/widgets/timer_ring.dart';
import 'package:mindrush/shared/widgets/xp_bar.dart';

import '../helpers/pump_app.dart';

void main() {
  group('TimerRing', () {
    const total = Duration(seconds: 15);

    test('state follows remaining time', () {
      expect(
        const TimerRing(remaining: Duration(seconds: 11), total: total).state,
        TimerRingState.normal,
      );
      expect(
        const TimerRing(remaining: Duration(seconds: 5), total: total).state,
        TimerRingState.warning,
      );
      expect(
        const TimerRing(remaining: Duration.zero, total: total).state,
        TimerRingState.expired,
      );
    });

    test('rounds seconds up so 0 only shows at expiry', () {
      const ring = TimerRing(
        remaining: Duration(milliseconds: 200),
        total: total,
      );
      expect(ring.displaySeconds, 1);
    });

    testWidgets('renders digits and a semantic label', (t) async {
      await pumpThemed(
        t,
        const TimerRing(remaining: Duration(seconds: 4), total: total),
      );
      expect(find.text('4'), findsOneWidget);
      expect(find.bySemanticsLabel('4 seconds left'), findsOneWidget);
    });
  });

  testWidgets('MrButton disabled when onPressed is null', (t) async {
    var taps = 0;
    await pumpThemed(
      t,
      Column(
        children: [
          MrButton(label: 'Go', onPressed: () => taps++),
          const MrButton(label: 'Off', onPressed: null),
        ],
      ),
    );
    await t.tap(find.text('Go'));
    await t.tap(find.text('Off'));
    expect(taps, 1);
  });

  testWidgets('MrButton keeps a 48px tap target when small', (t) async {
    await pumpThemed(
      t,
      MrButton(label: 'S', size: MrButtonSize.small, onPressed: () {}),
    );
    expect(t.getSize(find.byType(MrButton)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('XpBar shows localized level and progress', (t) async {
    await pumpThemed(
      t,
      const SizedBox(
        width: 350,
        child: XpBar(level: 12, current: 2340, total: 3000),
      ),
    );
    expect(find.text('Level 12'), findsOneWidget);
    expect(find.text('2,340 / 3,000 XP'), findsOneWidget);
  });

  testWidgets('XpBar in Arabic', (t) async {
    await pumpThemed(
      t,
      const SizedBox(
        width: 350,
        child: XpBar(level: 12, current: 2340, total: 3000),
      ),
      locale: const Locale('ar'),
    );
    expect(find.text('المستوى 12'), findsOneWidget);
  });

  testWidgets('PlayerRow highlights me and groups score digits', (t) async {
    await pumpThemed(
      t,
      const SizedBox(
        width: 350,
        child: PlayerRow(
          rank: 18,
          name: 'Yousef',
          meta: 'Level 12',
          score: 4210,
          avatar: AvatarKey.slash,
          isMe: true,
        ),
      ),
    );
    expect(find.text('YOU'), findsOneWidget);
    expect(find.text('4,210'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
  });
}
