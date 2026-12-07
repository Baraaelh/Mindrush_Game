import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/profile/data/firestore_profile_repository.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreProfileRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = FirestoreProfileRepository(firestore: db);
  });

  test('create writes the starting document', () async {
    final r = await repo.create(
      'u1',
      displayName: 'Lina',
      avatar: AvatarKey.orbit,
      locale: 'ar',
    );
    expect(r.isOk, isTrue);
    final data = (await db.collection('users').doc('u1').get()).data()!;
    expect(data['displayName'], 'Lina');
    expect(data['avatarKey'], 'orbit');
    expect(data['locale'], 'ar');
    expect(data['totalXp'], 0);
    expect(data.containsKey('level'), isFalse);
    expect(data['coins'], 0);
    expect(data['stats'], {'gamesPlayed': 0, 'wins': 0, 'bestScore': 0});
    expect(data.containsKey('createdAt'), isTrue);
  });

  test('update changes only the given fields', () async {
    await repo.create('u1', displayName: 'Lina', avatar: AvatarKey.orbit);
    await repo.update('u1', avatar: AvatarKey.grid);
    final data = (await db.collection('users').doc('u1').get()).data()!;
    expect(data['avatarKey'], 'grid');
    expect(data['displayName'], 'Lina');
  });

  test('watch emits null, then the profile', () async {
    final events = repo.watch('u1');
    final expectation = expectLater(
      events.map((p) => p?.displayName),
      emitsInOrder([null, 'Lina']),
    );
    await Future<void>.delayed(Duration.zero);
    await repo.create('u1', displayName: 'Lina', avatar: AvatarKey.wave);
    await expectation;
  });

  test('fromMap tolerates missing and wrong fields', () {
    final p = FirestoreProfileRepository.fromMap('u', {
      'displayName': 'X Y Z',
      'avatarKey': 'unknown',
      'level': 'nope',
      'xp': 12.0,
    });
    expect(p.avatar, AvatarKey.slash);
    expect(p.level, 1);
    expect(p.xp, 12);
    expect(p.coins, 0);
    expect(p.stats.gamesPlayed, 0);
  });

  test('delete removes the document', () async {
    await repo.create('u1', displayName: 'Lina', avatar: AvatarKey.wave);
    await repo.delete('u1');
    expect((await db.collection('users').doc('u1').get()).exists, isFalse);
  });
}
