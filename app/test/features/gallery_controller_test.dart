import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/features/gallery/presentation/gallery_controller.dart';
import 'package:mindrush/shared/widgets/answer_option.dart';

void main() {
  late FakeClock clock;
  late GalleryController controller;

  setUp(() {
    clock = FakeClock(DateTime.utc(2026));
    controller = GalleryController(clock: clock)..onInit();
  });

  tearDown(() => controller.onClose());

  test('counts down from the clock, not from ticks', () {
    expect(controller.remaining.value, const Duration(seconds: 15));
    clock.advance(const Duration(seconds: 4, milliseconds: 500));
    controller.tick();
    expect(
      controller.remaining.value,
      const Duration(seconds: 10, milliseconds: 500),
    );
  });

  test('selecting locks the choice and disables the rest', () {
    controller.select(2);
    expect(controller.states, [
      AnswerState.disabled,
      AnswerState.disabled,
      AnswerState.selected,
      AnswerState.disabled,
    ]);
    // A second tap is ignored.
    controller.select(0);
    expect(controller.states[0], AnswerState.disabled);
  });

  test('timeout reveals the correct answer', () {
    clock.advance(const Duration(seconds: 16));
    controller.tick();
    expect(controller.remaining.value, Duration.zero);
    expect(
      controller.states[controller.correctIndex],
      AnswerState.correctReveal,
    );
  });
}
