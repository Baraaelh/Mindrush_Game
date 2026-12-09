import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/audio/audio_controller.dart';
import '../../../core/audio/sounds.dart';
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
    this._audio,
  });

  /// Room match: quitting leaves the room; results come from the room.
  final bool multiplayer;

  /// Replaces the default "go back" when the player quits.
  final Future<void> Function()? onQuit;

  final GameEngine _engine;
  final ReportRepository _reports;
  final Clock _clock;
  final AudioController? _audio;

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
    _frame = Timer.periodic(const Duration(milliseconds: 100), (_) {
      now.value = _clock.now();
      _cue();
    });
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
    final before = state.value;
    state.value = s;
    if (before is MatchCountdown && s is QuestionActive) _audio?.play(Sfx.go);
    _cue();
    if (s is MatchFinished && navigateOnFinish) {
      unawaited(Get.offNamed<void>(AppRoutes.results, arguments: s.result));
    }
  }

  void select(int index) {
    // Room answers resolve later, at the reveal; confirm the tap now.
    if (multiplayer) _audio?.play(Sfx.tap);
    _engine.submitAnswer(index);
  }

  /// Which countdown the last cue belonged to, and its second.
  Object? _cueKey;
  int? _cueSecond;

  /// Beeps 3-2-1 before the match and ticks in a question's last seconds.
  void _cue() {
    final audio = _audio;
    if (audio == null) return;
    final (key, until, from, sfx) = switch (state.value) {
      MatchCountdown(:final endsAt) => ('countdown', endsAt, 3, Sfx.countdown),
      QuestionActive(:final index, :final deadline, selectedIndex: null) => (
        index,
        deadline,
        tickFrom,
        Sfx.tick,
      ),
      _ => (null, null, 0, null),
    };
    if (key != _cueKey) {
      _cueKey = key;
      _cueSecond = null;
    }
    if (until == null || sfx == null) return;
    final ms = remaining(until).inMilliseconds;
    final second = (ms / 1000).ceil();
    if (second > 0 && second <= from && second != _cueSecond) {
      _cueSecond = second;
      audio.play(sfx);
    }
  }

  /// Ticks start this many seconds before a question's deadline.
  static const tickFrom = 5;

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
