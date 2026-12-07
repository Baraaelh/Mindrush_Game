import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/clock/clock.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../profile/data/firestore_profile_repository.dart';
import '../../profile/domain/player_profile.dart';
import '../domain/progression.dart';
import '../domain/progression_repository.dart';
import '../domain/reward_planner.dart';

/// Rewards on Cloud Firestore without server code (free plan). Each claim is
/// one transaction: an immutable reward document, the profile update that
/// pays it and, for matches, the leaderboard entry. firestore.rules checks
/// the amounts, so a tampered client can only take what the rules allow.
class FirestoreProgressionRepository implements ProgressionRepository {
  FirestoreProgressionRepository({
    required this._uid,
    required this._clock,
    FirebaseFirestore? firestore,
    Random? random,
    this.wait = Future.delayed,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _random = random ?? Random.secure();

  final String? Function() _uid;
  final Clock _clock;
  final FirebaseFirestore _db;
  final Random _random;

  /// Delays a claim that comes sooner than the rules allow after the last.
  final Future<void> Function(Duration) wait;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);
  DocumentReference<Map<String, dynamic>> _reward(String uid, String id) =>
      _user(uid).collection('rewards').doc(id);
  DocumentReference<Map<String, dynamic>> _entry(String uid) =>
      _db.collection('leaderboard').doc(uid);

  @override
  Future<Result<RewardGrant>> claimMatch(MatchOutcome outcome) =>
      _run((uid) async {
        await _respectGap(uid);
        return _claim(
          uid,
          (p, today) =>
              RewardPlanner.match(p, outcome, today: today, nonce: _nonce()),
        );
      });

  @override
  Future<Result<RewardGrant>> claimDaily() => _run(
    (uid) => _claim(uid, (p, today) => RewardPlanner.daily(p, today: today)),
  );

  @override
  Future<Result<RewardGrant>> claimMission(String missionId) => _run(
    (uid) => _claim(
      uid,
      (p, today) => RewardPlanner.mission(p, missionId, today: today),
    ),
  );

  /// The rules allow one match reward per 20 seconds; a very quick match
  /// waits out the rest instead of failing.
  Future<void> _respectGap(String uid) async {
    final snap = await _user(uid).get();
    final last = snap.data()?['lastMatchAt'];
    if (last is! Timestamp) return;
    final allowed = last.toDate().add(
      RewardRules.minMatchGap + const Duration(seconds: 1),
    );
    final left = allowed.difference(_clock.now());
    if (left > Duration.zero && left <= RewardRules.minMatchGap * 2) {
      await wait(left);
    }
  }

  Future<RewardGrant> _claim(
    String uid,
    RewardPlan? Function(PlayerProfile p, int today) planFor,
  ) => _db.runTransaction((tx) async {
    final userSnap = await tx.get(_user(uid));
    final data = userSnap.data();
    if (data == null) throw const _Rejection('no-profile');
    final profile = FirestoreProfileRepository.fromMap(uid, data);
    final now = _clock.now();
    final plan = planFor(profile, GameCalendar.dayOf(now));
    if (plan == null) throw const _Rejection('already-claimed');

    final rewardRef = _reward(uid, plan.rewardId);
    if ((await tx.get(rewardRef)).exists) {
      throw const _Rejection('already-claimed');
    }
    final entrySnap = plan.isMatch ? await tx.get(_entry(uid)) : null;

    final totalXp = profile.totalXp + plan.xp;
    tx
      ..set(rewardRef, {
        'kind': plan.kind,
        'xp': plan.xp,
        'coins': plan.coins,
        ...plan.details,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(_user(uid), {
        'totalXp': totalXp,
        'coins': profile.coins + plan.coins,
        'lastRewardId': plan.rewardId,
        if (plan.stats case final s?)
          'stats': {
            'gamesPlayed': s.gamesPlayed,
            'wins': s.wins,
            'bestScore': s.bestScore,
          },
        if (plan.today case final t?) 'missions': t.toMap(),
        if (plan.daily case final d?)
          'daily': {'day': d.day, 'streak': d.streak},
        if (plan.isMatch) 'lastMatchAt': FieldValue.serverTimestamp(),
      });

    if (entrySnap != null) {
      final old = entrySnap.data() ?? const <String, dynamic>{};
      final week = GameCalendar.weekOf(now);
      int asInt(Object? v) => v is num ? v.toInt() : 0;
      tx.set(_entry(uid), {
        'name': profile.displayName,
        'avatarKey': profile.avatar.name,
        'frameKey': profile.frame.name,
        'totalXp': totalXp,
        'score': asInt(old['score']) + plan.score,
        'week': week,
        'weekScore':
            (old['week'] == week ? asInt(old['weekScore']) : 0) + plan.score,
        'rewardId': plan.rewardId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return RewardPlanner.grantFor(profile, plan);
  });

  String _nonce() {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes([
      for (var i = 0; i < 16; i++)
        chars.codeUnitAt(_random.nextInt(chars.length)),
    ]);
  }

  Future<Result<T>> _run<T>(Future<T> Function(String uid) action) async {
    final uid = _uid();
    if (uid == null) return const Err(UnauthenticatedFailure());
    try {
      return Ok(await action(uid));
    } on _Rejection catch (e) {
      return Err(RejectedFailure(e.code));
    } on FirebaseException catch (e, st) {
      return switch (e.code) {
        'unavailable' || 'deadline-exceeded' => const Err(NetworkFailure()),
        'permission-denied' => const Err(RejectedFailure('permission-denied')),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }
  }
}

final class _Rejection implements Exception {
  const _Rejection(this.code);
  final String code;
}
