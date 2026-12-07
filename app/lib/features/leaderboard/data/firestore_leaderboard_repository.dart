import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/clock/clock.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../profile/domain/player_profile.dart';
import '../../rewards/domain/progression.dart';
import '../domain/leaderboard.dart';

/// `leaderboard/{uid}`: one entry per player with an all-time score and the
/// score of the current week. The weekly board filters on the week number,
/// so it starts empty every Monday without any cleanup.
class FirestoreLeaderboardRepository implements LeaderboardRepository {
  FirestoreLeaderboardRepository({
    required this._uid,
    required this._clock,
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final String? Function() _uid;
  final Clock _clock;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _entries =>
      _db.collection('leaderboard');

  @override
  Future<Result<LeaderboardView>> load(
    LeaderboardPeriod period, {
    int limit = 50,
  }) async {
    final uid = _uid();
    if (uid == null) return const Err(UnauthenticatedFailure());
    final week = GameCalendar.weekOf(_clock.now());
    final weekly = period == LeaderboardPeriod.weekly;
    final scoreField = weekly ? 'weekScore' : 'score';
    try {
      Query<Map<String, dynamic>> q = _entries;
      if (weekly) q = q.where('week', isEqualTo: week);
      final snap = await q
          .orderBy(scoreField, descending: true)
          .limit(limit)
          .get();
      final top = [
        for (final d in snap.docs) _entry(d.id, d.data(), scoreField),
      ];

      final mine = await _entries.doc(uid).get();
      final data = mine.data();
      LeaderboardEntry? me;
      if (data != null && (!weekly || data['week'] == week)) {
        me = _entry(uid, data, scoreField);
        if (me.score <= 0) me = null;
      }
      int? rank;
      if (me != null) {
        final index = top.indexWhere((e) => e.uid == uid);
        if (index >= 0) {
          rank = index + 1;
        } else {
          var above = _entries.where(scoreField, isGreaterThan: me.score);
          if (weekly) above = above.where('week', isEqualTo: week);
          final count = await above.count().get();
          rank = (count.count ?? 0) + 1;
        }
      }
      return Ok(LeaderboardView(top: top, me: me, myRank: rank));
    } on FirebaseException catch (e, st) {
      return switch (e.code) {
        'unavailable' || 'deadline-exceeded' => const Err(NetworkFailure()),
        _ => Err(UnexpectedFailure(e, st)),
      };
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }
  }

  @override
  Future<void> syncProfile(PlayerProfile profile) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _entries.doc(profile.uid);
        final snap = await tx.get(ref);
        if (!snap.exists) return;
        tx.update(ref, {
          'name': profile.displayName,
          'avatarKey': profile.avatar.name,
          'frameKey': profile.frame.name,
          'totalXp': profile.totalXp,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on Object {
      // Best effort: the next match refreshes the entry anyway.
    }
  }

  static LeaderboardEntry _entry(
    String uid,
    Map<String, dynamic> m,
    String scoreField,
  ) => LeaderboardEntry(
    uid: uid,
    name: m['name'] as String? ?? 'Player',
    avatar: AvatarKey.values.asNameMap()[m['avatarKey']] ?? AvatarKey.slash,
    frame: FrameKey.values.asNameMap()[m['frameKey']] ?? FrameKey.none,
    totalXp: m['totalXp'] is num ? (m['totalXp'] as num).toInt() : 0,
    score: m[scoreField] is num ? (m[scoreField] as num).toInt() : 0,
  );
}
