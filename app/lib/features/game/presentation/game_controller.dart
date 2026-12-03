import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/clock/clock.dart';
import '../../../core/errors/result.dart';
import '../domain/engine/game_engine.dart';
import '../domain/entities/match_state.dart';
import '../domain/repositories/report_repository.dart';

/// Presentation state for one game session. Forwards taps to the engine and
/// mirrors its state; the engine owns all game rules.
class GameController extends GetxController {
  GameController({
    required this._engine,
    required this._reports,
    required this._clock,
    this.navigateOnFinish = true,
    this.multiplayer = false,
    this.onQuit,
  });

  /// Room match: quitting leaves the room; results come from the room.
  final bool multiplayer;

  /// Replaces the default "go back" when the player quits.
  final Future<void> Function()? onQuit;

  final GameEngine _engine;
  final ReportRepository _reports;
  final Clock _clock;

  /// Tests can disable navigation to the results route.
  final bool navigateOnFinish;

  final state = Rx<MatchState>(const MatchLoading());
  final loadFailed = false.obs;

  /// Current time, refreshed for countdown rendering.
  final now = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).obs;

  /// Questions already reported this session.
  final reported = <String>{}.obs;

  StreamSubscription<MatchState>? _sub;
  Timer? _frame;

  @override
  void onInit() {
    super.onInit();
    _sub = _engine.states.listen(_onState);
    _frame = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => now.value = _clock.now(),
    );
    now.value = _clock.now();
    unawaited(start());
  }

  Future<void> start() async {
    loadFailed.value = false;
    state.value = const MatchLoading();
    final result = await _engine.start();
    if (result is Err) loadFailed.value = true;
  }

  void _onState(MatchState s) {
    now.value = _clock.now();
    state.value = s;
    if (s is MatchFinished && navigateOnFinish) {
      unawaited(Get.offNamed<void>(AppRoutes.results, arguments: s.result));
    }
  }

  void select(int index) => _engine.submitAnswer(index);

  Future<void> quit() async {
    final custom = onQuit;
    if (custom != null) {
      await custom();
    } else {
      Get.back<void>();
    }
  }

  Future<void> report(
    String questionId,
    ReportReason reason,
    String? note,
  ) async {
    if (!reported.add(questionId)) return;
    await _reports.submit(questionId: questionId, reason: reason, note: note);
  }

  /// Time left until [until], never negative.
  Duration remaining(DateTime until) {
    final d = until.difference(now.value);
    return d.isNegative ? Duration.zero : d;
  }

  @override
  void onClose() {
    _frame?.cancel();
    unawaited(_sub?.cancel());
    _engine.dispose();
    super.onClose();
  }
}
