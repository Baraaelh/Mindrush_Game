import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/profile/domain/display_name.dart';

void main() {
  test('accepts Latin and Arabic names within 3-16 characters', () {
    expect(DisplayName.isValid('Yousef N'), isTrue);
    expect(DisplayName.isValid('يوسف ناصر'), isTrue);
    expect(
      DisplayName.isValid('مُحَمَّد'),
      isTrue,
      reason: 'Arabic diacritics',
    );
    expect(DisplayName.isValid('Ali7'), isTrue);
  });

  test('rejects bad length, symbols and untrimmed input', () {
    expect(DisplayName.isValid('Al'), isFalse);
    expect(DisplayName.isValid('A' * 17), isFalse);
    expect(DisplayName.isValid('bad<name>'), isFalse);
    expect(DisplayName.isValid(' Ali '), isFalse);
    expect(DisplayName.isValid('Ali  Hassan'), isFalse);
  });

  test('normalize trims and collapses spaces', () {
    expect(DisplayName.normalize('  Ali   Hassan '), 'Ali Hassan');
  });

  test('fromProvider cleans Google names or falls back', () {
    expect(DisplayName.fromProvider('Rania Mansour'), 'Rania Mansour');
    expect(DisplayName.fromProvider("O'Brien-Smith"), 'OBrienSmith');
    expect(
      DisplayName.fromProvider('Alexandria Konstantinopoulou').runes.length,
      lessThanOrEqualTo(16),
    );
    expect(DisplayName.fromProvider('!!', Random(1)), startsWith('Player '));
    expect(DisplayName.fromProvider(null, Random(1)), startsWith('Player '));
    expect(DisplayName.isValid(DisplayName.generated()), isTrue);
    final ar = DisplayName.fromProvider(null, Random(1), 'لاعب');
    expect(ar, startsWith('لاعب '));
    expect(DisplayName.isValid(ar), isTrue);
  });
}
