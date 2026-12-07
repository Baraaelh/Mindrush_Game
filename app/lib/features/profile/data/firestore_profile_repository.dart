import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../rewards/domain/progression.dart';
import '../../shop/domain/cosmetics.dart';
import '../domain/player_profile.dart';
import '../domain/profile_repository.dart';

/// `users/{uid}` in Cloud Firestore. Field rules live in firestore.rules.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<PlayerProfile?> watch(String uid) =>
      _doc(uid)
          .snapshots()
          .map((s) => s.exists ? fromMap(uid, s.data()!) : null);

  @override
  Future<Result<void>> create(
    String uid, {
    required String displayName,
    required AvatarKey avatar,
    String? locale,
  }) => _run(
    () => _doc(uid).set({
      'displayName': displayName,
      'avatarKey': avatar.name,
      'locale': locale,
      'totalXp': 0,
      'coins': 0,
      'stats': {'gamesPlayed': 0, 'wins': 0, 'bestScore': 0},
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<Result<void>> update(
    String uid, {
    String? displayName,
    AvatarKey? avatar,
    FrameKey? frame,
    String? locale,
  }) => _run(
    () => _doc(uid).update({
      'displayName': ?displayName,
      'avatarKey': ?avatar?.name,
      'frameKey': ?frame?.name,
      'locale': ?locale,
    }),
  );

  /// One transaction: the rules accept it only when [item] is appended to
  /// `unlocked` and its exact price comes off `coins`.
  @override
  Future<Result<void>> unlock(String uid, ShopItem item) => _run(
    () => _db.runTransaction((tx) async {
      final snap = await tx.get(_doc(uid));
      final p = fromMap(uid, snap.data() ?? const {});
      if (p.unlocked.contains(item.id)) throw const _Rejection('already-owned');
      if (p.coins < item.price) throw const _Rejection('not-enough-coins');
      tx.update(_doc(uid), {
        'coins': p.coins - item.price,
        'unlocked': [...p.unlocked, item.id],
      });
    }),
  );

  @override
  Future<Result<void>> delete(String uid) => _run(() async {
    // The profile goes first (the rules let reward history go only once the
    // profile is gone), with the leaderboard entry and the first rewards.
    final rewards = (await _doc(uid).collection('rewards').get()).docs;
    const chunk = 450;
    var batch = _db.batch()
      ..delete(_doc(uid))
      ..delete(_db.collection('leaderboard').doc(uid));
    for (var i = 0; i < rewards.length; i++) {
      if (i > 0 && i % chunk == 0) {
        await batch.commit();
        batch = _db.batch();
      }
      batch.delete(rewards[i].reference);
    }
    await batch.commit();
  });

  /// Tolerant mapping: missing or malformed fields fall back to defaults.
  static PlayerProfile fromMap(String uid, Map<String, dynamic> m) {
    Map<dynamic, dynamic> asMap(Object? v) => v is Map ? v : const {};
    int asInt(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
    final stats = asMap(m['stats']);
    final daily = asMap(m['daily']);
    final today = asMap(m['missions']);
    return PlayerProfile(
      uid: uid,
      displayName: m['displayName'] as String? ?? 'Player',
      avatar: AvatarKey.values.asNameMap()[m['avatarKey']] ?? AvatarKey.slash,
      totalXp: m['totalXp'] is num ? asInt(m['totalXp']) : _legacyXp(m),
      coins: asInt(m['coins']),
      stats: PlayerStats(
        gamesPlayed: asInt(stats['gamesPlayed']),
        wins: asInt(stats['wins']),
        bestScore: asInt(stats['bestScore']),
      ),
      locale: m['locale'] as String?,
      daily: DailyStreak(
        day: asInt(daily['day'], -1),
        streak: asInt(daily['streak']),
      ),
      frame: FrameKey.values.asNameMap()[m['frameKey']] ?? FrameKey.none,
      unlocked: [
        for (final id
            in m['unlocked'] is List ? m['unlocked'] as List : const [])
          if (id is String) id,
      ],
      today: DayProgress(
        day: asInt(today['day'], -1),
        correct: asInt(today['correct']),
        games: asInt(today['games']),
        streak: asInt(today['streak']),
        roomWins: asInt(today['roomWins']),
        matchXp: asInt(today['matchXp']),
        claimed: [
          for (final id
              in today['claimed'] is List ? today['claimed'] as List : const [])
            if (id is String) id,
        ],
      ),
    );
  }

  /// Profiles made before M5 stored `level` and `xp` within the level.
  static int _legacyXp(Map<String, dynamic> m) {
    final level = m['level'] is num ? (m['level'] as num).toInt() : 1;
    final xp = m['xp'] is num ? (m['xp'] as num).toInt() : 0;
    var total = xp;
    for (var l = 1; l < level; l++) {
      total += Leveling.xpForLevel(l);
    }
    return total;
  }

  static Future<Result<void>> _run(Future<void> Function() action) async {
    try {
      await action();
      return const Ok(null);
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

class _Rejection implements Exception {
  const _Rejection(this.code);
  final String code;
}
