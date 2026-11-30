import 'dart:async';

import 'package:get/get.dart';

import '../../../core/clock/clock.dart';
import '../../../shared/widgets/answer_option.dart';

/// Drives the interactive demo in the component gallery: a 15-second
/// countdown and a four-option question whose answer is revealed on tap.
/// Development aid only; real gameplay state arrives in M2.
class GalleryController extends GetxController {
  GalleryController({
    required this._clock,
    this.total = const Duration(seconds: 15),
    this.correctIndex = 1,
  });

  final Clock _clock;
  final Duration total;
  final int correctIndex;

  final remaining = Duration.zero.obs;
  final states = List.filled(4, AnswerState.idle).obs;

  Timer? _ticker;
  DateTime? _deadline;

  @override
  void onInit() {
    super.onInit();
    restart();
  }

  void restart() {
    states.assignAll(List.filled(4, AnswerState.idle));
    _deadline = _clock.now().add(total);
    remaining.value = total;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => tick());
  }

  /// Recomputes remaining time from the clock. Public for tests.
  void tick() {
    final left = _deadline!.difference(_clock.now());
    remaining.value = left.isNegative ? Duration.zero : left;
    if (remaining.value == Duration.zero) {
      _ticker?.cancel();
      if (states.every((s) => s == AnswerState.idle)) _reveal(null);
    }
  }

  void select(int index) {
    if (states[index] != AnswerState.idle) return;
    states.assignAll([
      for (var i = 0; i < 4; i++)
        i == index ? AnswerState.selected : AnswerState.disabled,
    ]);
    _ticker?.cancel();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (!isClosed) _reveal(index);
    });
  }

  void _reveal(int? chosen) {
    states.assignAll([
      for (var i = 0; i < 4; i++)
        if (i == correctIndex)
          chosen == correctIndex
              ? AnswerState.correct
              : AnswerState.correctReveal
        else if (i == chosen)
          AnswerState.incorrect
        else
          AnswerState.disabled,
    ]);
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }
}
