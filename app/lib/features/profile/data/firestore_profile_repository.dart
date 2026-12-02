import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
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
      'level': 1,
      'xp': 0,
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
    String? locale,
  }) => _run(
    () => _doc(uid).update({
      'displayName': ?displayName,
      'avatarKey': ?avatar?.name,
      'locale': ?locale,
    }),
  );

  @override
  Future<Result<void>> delete(String uid) => _run(() => _doc(uid).delete());

  /// Tolerant mapping: missing or malformed fields fall back to defaults.
  static PlayerProfile fromMap(String uid, Map<String, dynamic> m) {
    final stats = m['stats'] is Map ? m['stats'] as Map : const {};
    int asInt(Object? v) => v is num ? v.toInt() : 0;
    return PlayerProfile(
      uid: uid,
      displayName: m['displayName'] as String? ?? 'Player',
      avatar: AvatarKey.values.asNameMap()[m['avatarKey']] ?? AvatarKey.slash,
      level: m['level'] is num ? (m['level'] as num).toInt() : 1,
      xp: asInt(m['xp']),
      coins: asInt(m['coins']),
      stats: PlayerStats(
        gamesPlayed: asInt(stats['gamesPlayed']),
        wins: asInt(stats['wins']),
        bestScore: asInt(stats['bestScore']),
      ),
      locale: m['locale'] as String?,
    );
  }

  static Future<Result<void>> _run(Future<void> Function() action) async {
    try {
      await action();
      return const Ok(null);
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
