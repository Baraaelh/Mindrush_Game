import 'dart:async';

import 'package:get/get.dart';

import '../../../core/clock/clock.dart';
import '../../../core/errors/result.dart';
import '../../auth/presentation/session_controller.dart';
import '../../rewards/domain/progression.dart';
import '../domain/leaderboard.dart';

sealed class BoardState {
  const BoardState();
}

final class BoardLoading extends BoardState {
  const BoardLoading();
}

final class BoardLoaded extends BoardState {
  const BoardLoaded(this.view);
  final LeaderboardView view;
}

final class BoardFailed extends BoardState {
  const BoardFailed();
}

/// Weekly and all-time boards for the Leaderboard tab and the Home teaser.
/// Reloads after each finished game (the profile's game count changes).
class LeaderboardController extends GetxController {
  LeaderboardController({
    required this._repo,
    required this.session,
    required this._clock,
  });

  final LeaderboardRepository _repo;
  final SessionController session;
  final Clock _clock;

  final period = LeaderboardPeriod.weekly.obs;
  final boards = <LeaderboardPeriod, BoardState>{
    LeaderboardPeriod.weekly: const BoardLoading(),
    LeaderboardPeriod.allTime: const BoardLoading(),
  }.obs;

  final _loaded = <LeaderboardPeriod>{};
  int? _games;
  Worker? _worker;

  BoardState get current => boards[period.value]!;
  BoardState get weekly => boards[LeaderboardPeriod.weekly]!;
  String? get myUid => session.user.value?.uid;

  Duration get untilWeekEnds {
    final now = _clock.now();
    return GameCalendar.nextWeekStart(now).difference(now);
  }

  @override
  void onInit() {
    super.onInit();
    _games = session.profile.value?.stats.gamesPlayed;
    _worker = ever(session.profile, (p) {
      final games = p?.stats.gamesPlayed;
      if (games == null || games == _games) return;
      _games = games;
      for (final loaded in [..._loaded]) {
        unawaited(load(loaded, quiet: true));
      }
    });
    unawaited(load(LeaderboardPeriod.weekly));
  }

  void select(LeaderboardPeriod p) {
    period.value = p;
    if (!_loaded.contains(p)) unawaited(load(p));
  }

  /// [quiet] keeps the old list on screen while reloading.
  Future<void> load(LeaderboardPeriod p, {bool quiet = false}) async {
    _loaded.add(p);
    if (!quiet || boards[p] is! BoardLoaded) {
      boards[p] = const BoardLoading();
    }
    final r = await _repo.load(p);
    if (isClosed) return;
    boards[p] = switch (r) {
      Ok(:final value) => BoardLoaded(value),
      Err() =>
        quiet && boards[p] is BoardLoaded ? boards[p]! : const BoardFailed(),
    };
  }

  Future<void> reload() => load(period.value);

  @override
  void onClose() {
    _worker?.dispose();
    super.onClose();
  }
}
