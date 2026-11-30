import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/shared/widgets/answer_option.dart';

import '../helpers/pump_app.dart';

void main() {
  const labels = {
    AnswerState.idle: null,
    AnswerState.selected: 'Locked',
    AnswerState.pending: 'Will send when reconnected',
    AnswerState.correct: 'Correct',
    AnswerState.correctReveal: 'Correct answer',
    AnswerState.incorrect: 'Wrong',
    AnswerState.disabled: null,
  };

  for (final entry in labels.entries) {
    testWidgets('${entry.key.name} shows status "${entry.value}"', (t) async {
      await pumpThemed(
        t,
        AnswerOption(keyLabel: 'B', text: 'Jupiter', state: entry.key),
      );
      expect(find.text('Jupiter'), findsOneWidget);
      if (entry.value == null) {
        expect(find.byType(Icon), findsNothing);
      } else {
        expect(find.text(entry.value!), findsOneWidget);
      }
    });
  }

  testWidgets('only idle answers are tappable', (t) async {
    var taps = 0;
    for (final state in AnswerState.values) {
      await pumpThemed(
        t,
        AnswerOption(
          keyLabel: 'A',
          text: 'Mercury',
          state: state,
          onTap: () => taps++,
        ),
      );
      await t.tap(find.text('Mercury'));
    }
    expect(taps, 1);
  });

  testWidgets('key box sits at the start edge in both directions', (t) async {
    Future<(double, double)> positions(Locale locale) async {
      await pumpThemed(
        t,
        const SizedBox(
          width: 350,
          child: AnswerOption(
            keyLabel: 'K',
            text: 'Text',
            state: AnswerState.idle,
          ),
        ),
        locale: locale,
      );
      return (
        t.getCenter(find.text('K')).dx,
        t.getCenter(find.text('Text')).dx,
      );
    }

    final (enKey, enText) = await positions(const Locale('en'));
    expect(enKey, lessThan(enText));
    final (arKey, arText) = await positions(const Locale('ar'));
    expect(arKey, greaterThan(arText));
  });
}
