import 'dart:async';

import 'package:mindrush/app/app_services.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/auth/domain/app_user.dart';
import 'package:mindrush/features/auth/domain/auth_repository.dart';
import 'package:mindrush/features/game/data/repositories/asset_question_repository.dart';
import 'package:mindrush/features/game/data/repositories/local_report_repository.dart';
import 'package:mindrush/features/game/domain/repositories/question_repository.dart';
import 'package:mindrush/features/leaderboard/domain/leaderboard.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/profile/domain/profile_repository.dart';
import 'package:mindrush/features/rewards/domain/progression_repository.dart';
import 'package:mindrush/features/rooms/domain/rooms_repository.dart';
import 'package:mindrush/features/shop/domain/cosmetics.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

import 'fake_progression.dart';
import 'fake_rooms.dart';

/// Scriptable auth: set [nextResult] to make the next sign-in fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn}) : _user = signedIn;

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  int _ids = 0;

  /// Failure returned by the next auth call, then cleared.
  Failure? nextFailure;
  int googleCalls = 0;

  @override
  Stream<AppUser?> authStateChanges() {
    StreamSubscription<AppUser?>? sub;
    late final StreamController<AppUser?> c;
    c = StreamController<AppUser?>(
      onListen: () {
        sub = _controller.stream.listen(c.add);
        c.add(_user);
      },
      onCancel: () => sub?.cancel(),
    );
    return c.stream;
  }

  @override
  AppUser? get currentUser => _user;

  void _set(AppUser? u) {
    _user = u;
    _controller.add(u);
  }

  Result<T>? _fail<T>() {
    final f = nextFailure;
    nextFailure = null;
    return f == null ? null : Err(f);
  }

  @override
  Future<Result<AppUser>> signInAsGuest() async {
    final f = _fail<AppUser>();
    if (f != null) return f;
    final u = AppUser(uid: 'guest-${_ids++}', provider: AuthProvider.anonymous);
    _set(u);
    return Ok(u);
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    googleCalls++;
    final f = _fail<AppUser>();
    if (f != null) return f;
    final u = AppUser(
      uid: 'google-${_ids++}',
      provider: AuthProvider.google,
      email: 'player@example.com',
      displayName: 'Rania Mansour',
    );
    _set(u);
    return Ok(u);
  }

  @override
  Future<Result<AppUser>> linkGoogle() async {
    final f = _fail<AppUser>();
    if (f != null) return f;
    final u = AppUser(
      uid: _user!.uid,
      provider: AuthProvider.google,
      email: 'player@example.com',
    );
    _set(u);
    return Ok(u);
  }

  @override
  Future<Result<void>> signOut() async {
    final f = _fail<void>();
    if (f != null) return f;
    _set(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    final f = _fail<void>();
    if (f != null) return f;
    _set(null);
    return const Ok(null);
  }
}

class InMemoryProfileRepository implements ProfileRepository {
  final Map<String, PlayerProfile> docs = {};
  final _changes = StreamController<String>.broadcast();
  Failure? nextFailure;

  Result<void>? _fail() {
    final f = nextFailure;
    nextFailure = null;
    return f == null ? null : Err(f);
  }

  /// Replaces a profile and notifies watchers.
  void put(PlayerProfile p) {
    docs[p.uid] = p;
    _changes.add(p.uid);
  }

  @override
  Stream<PlayerProfile?> watch(String uid) {
    StreamSubscription<String>? sub;
    late final StreamController<PlayerProfile?> c;
    c = StreamController<PlayerProfile?>(
      onListen: () {
        // Subscribe before emitting so no change is missed.
        sub = _changes.stream
            .where((id) => id == uid)
            .listen((id) => c.add(docs[id]));
        c.add(docs[uid]);
      },
      onCancel: () => sub?.cancel(),
    );
    return c.stream;
  }

  @override
  Future<Result<void>> create(
    String uid, {
    required String displayName,
    required AvatarKey avatar,
    String? locale,
  }) async {
    final f = _fail();
    if (f != null) return f;
    docs[uid] = PlayerProfile(
      uid: uid,
      displayName: displayName,
      avatar: avatar,
      locale: locale,
    );
    _changes.add(uid);
    return const Ok(null);
  }

  @override
  Future<Result<void>> update(
    String uid, {
    String? displayName,
    AvatarKey? avatar,
    FrameKey? frame,
    String? locale,
  }) async {
    final f = _fail();
    if (f != null) return f;
    docs[uid] = docs[uid]!.copyWith(
      displayName: displayName,
      avatar: avatar,
      frame: frame,
      locale: locale,
    );
    _changes.add(uid);
    return const Ok(null);
  }

  @override
  Future<Result<void>> unlock(String uid, ShopItem item) async {
    final f = _fail();
    if (f != null) return f;
    final p = docs[uid]!;
    if (p.unlocked.contains(item.id)) {
      return const Err(RejectedFailure('already-owned'));
    }
    if (p.coins < item.price) {
      return const Err(RejectedFailure('not-enough-coins'));
    }
    put(
      p.copyWith(
        coins: p.coins - item.price,
        unlocked: [...p.unlocked, item.id],
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> delete(String uid) async {
    final f = _fail();
    if (f != null) return f;
    docs.remove(uid);
    _changes.add(uid);
    return const Ok(null);
  }
}

/// Services wired with fakes. Pass [auth] to start signed in.
AppServices fakeServices({
  FakeAuthRepository? auth,
  InMemoryProfileRepository? profiles,
  QuestionRepository? questions,
  Clock? clock,
  RoomsRepository? rooms,
  ProgressionRepository? progression,
  LeaderboardRepository? leaderboard,
}) {
  final c = clock ?? FakeClock(DateTime.utc(2026));
  final a = auth ?? FakeAuthRepository();
  final p = profiles ?? InMemoryProfileRepository();
  final board = leaderboard ?? FakeLeaderboardRepository();
  return AppServices(
    auth: a,
    profiles: p,
    questions: questions ?? AssetQuestionRepository(),
    bestScores: InMemoryBestScoreRepository(),
    reports: LocalReportRepository(),
    clock: c,
    rooms:
        rooms ??
        FakeRoomsRepository(
          clock: c is FakeClock ? c : FakeClock(DateTime.utc(2026)),
          myUid: auth?.currentUser?.uid ?? 'me',
        ),
    progression:
        progression ??
        InMemoryProgressionRepository(
          profiles: p,
          uid: () => a.currentUser?.uid,
          clock: c,
          leaderboard: board is FakeLeaderboardRepository ? board : null,
        ),
    leaderboard: board,
    appVersion: '1.0.0',
  );
}

const signedInGuest = AppUser(uid: 'guest-x', provider: AuthProvider.anonymous);
