import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/clock/clock.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/leaderboard/data/firestore_leaderboard_repository.dart';
import 'package:mindrush/features/leaderboard/domain/leaderboard.dart';
import 'package:mindrush/features/profile/data/firestore_profile_repository.dart';
import 'package:mindrush/features/rewards/data/firestore_progression_repository.dart';
import 'package:mindrush/features/rewards/domain/progression.dart';
import 'package:mindrush/features/rewards/domain/reward_planner.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FakeClock clock;
  late FirestoreProgressionRepository repo;
  late List<Duration> waits;
  final now = DateTime.utc(2026, 12, 9, 12);
  final today = GameCalendar.dayOf(now);

  setUp(() async {
    db = FakeFirebaseFirestore();
    clock = FakeClock(now);
    waits = [];
    repo = FirestoreProgressionRepository(
      uid: () => 'u1',
      clock: clock,
      firestore: db,
      wait: (d) async => waits.add(d),
    );
    await FirestoreProfileRepository(firestore: db)
        .create('u1', displayName: 'Lina', avatar: AvatarKey.orbit);
  });

  Future<Map<String, dynamic>> user() async =>
      (await db.collection('users').doc('u1').get()).data()!;

  const solo = MatchOutcome(
    kind: MatchKind.solo,
    score: 900,
    correct: 8,
    questions: 10,
    bestStreak: 5,
  );

  test('a match writes the reward, the profile and the leaderboard', () async {
    final r = await repo.claimMatch(solo);
    expect(r.isOk, isTrue);
    final u = await user();
    expect(u['totalXp'], 50);
    expect(u['coins'], 16);
    expect(u['stats'], {'gamesPlayed': 1, 'wins': 0, 'bestScore': 900});
    expect((u['missions'] as Map)['streak'], 5);
    expect((u['missions'] as Map)['day'], today);
    final rid = u['lastRewardId'] as String;
    expect(rid, startsWith('m_'));
    final reward = (await db.doc('users/u1/rewards/$rid').get()).data()!;
    expect(reward['kind'], 'solo');
    expect(reward['xp'], 50);
    final entry = (await db.doc('leaderboard/u1').get()).data()!;
    expect(entry['score'], 900);
    expect(entry['weekScore'], 900);
    expect(entry['week'], GameCalendar.weekOf(now));
    expect(entry['totalXp'], 50);
  });

  test('a second match adds up; a quick one waits for the gap', () async {
    await repo.claimMatch(solo);
    await db.doc('users/u1').update({
      'lastMatchAt': Timestamp.fromDate(
        now.subtract(const Duration(seconds: 5)),
      ),
    });
    await repo.claimMatch(solo);
    expect(waits.single.inSeconds, inInclusiveRange(15, 16));
    final entry = (await db.doc('leaderboard/u1').get()).data()!;
    expect(entry['score'], 1800);
    expect((await user())['totalXp'], 100);
  });

  test('a room match is claimed once', () async {
    const room = MatchOutcome(
      kind: MatchKind.room,
      score: 700,
      correct: 5,
      questions: 5,
      bestStreak: 5,
      won: true,
      roomId: 'r1',
      matchNo: 1,
    );
    expect((await repo.claimMatch(room)).isOk, isTrue);
    final again = await repo.claimMatch(room);
    expect((again as Err).failure, isA<RejectedFailure>());
    final u = await user();
    expect(u['totalXp'], 10 + 25 + 20 + 20);
    expect((u['stats'] as Map)['wins'], 1);
  });

  test('daily reward once a day, streak continues', () async {
    final first = await repo.claimDaily();
    expect((first as Ok<RewardGrant>).value.coins, 20);
    expect((await repo.claimDaily()).isOk, isFalse);
    clock.advance(const Duration(days: 1));
    final second = await repo.claimDaily();
    expect((second as Ok<RewardGrant>).value.coins, 30);
    expect((await user())['daily'], {'day': today + 1, 'streak': 2});
  });

  test('missions pay when done', () async {
    expect((await repo.claimMission('play3')).isOk, isFalse);
    for (var i = 0; i < 3; i++) {
      await db.doc('users/u1').update({'lastMatchAt': null});
      await repo.claimMatch(solo);
    }
    final r = await repo.claimMission('play3');
    expect((r as Ok<RewardGrant>).value.xp, 40);
    expect(((await user())['missions'] as Map)['claimed'], ['play3']);
  });

  test('the leaderboard reads both periods and the player\'s rank', () async {
    final week = GameCalendar.weekOf(now);
    Future<void> add(String uid, int score, int weekScore, int w) =>
        db.doc('leaderboard/$uid').set({
          'name': uid,
          'avatarKey': 'wave',
          'totalXp': 600,
          'score': score,
          'week': w,
          'weekScore': weekScore,
        });
    await add('a', 9000, 500, week);
    await add('b', 8000, 900, week);
    await add('old', 99999, 5000, week - 1);
    await repo.claimMatch(solo);
    final board = FirestoreLeaderboardRepository(
      uid: () => 'u1',
      clock: clock,
      firestore: db,
    );
    final weekly = ((await board.load(
      LeaderboardPeriod.weekly,
    )) as Ok<LeaderboardView>).value;
    expect(weekly.top.map((e) => e.uid), ['b', 'u1', 'a']);
    expect(weekly.myRank, 2);
    expect(weekly.top.first.level, 2);
    final all = ((await board.load(
      LeaderboardPeriod.allTime,
      limit: 2,
    )) as Ok<LeaderboardView>).value;
    expect(all.top.map((e) => e.uid), ['old', 'a']);
    expect(all.me!.score, 900);
    expect(all.myRank, 4);
  });
}
