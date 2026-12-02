import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/auth/data/firebase_auth_repository.dart';

void main() {
  test('guest sign-in and sign-out map to AppUser', () async {
    final auth = MockFirebaseAuth();
    final repo = FirebaseAuthRepository(auth: auth);
    expect(repo.currentUser, isNull);

    final r = await repo.signInAsGuest();
    final user = r.valueOrNull!;
    expect(user.isGuest, isTrue);
    expect(repo.currentUser?.uid, user.uid);

    expect((await repo.signOut()).isOk, isTrue);
    expect(repo.currentUser, isNull);
  });

  test('deleting a guest account signs out', () async {
    final auth = MockFirebaseAuth();
    final repo = FirebaseAuthRepository(auth: auth);
    await repo.signInAsGuest();
    expect((await repo.deleteAccount()).isOk, isTrue);
  });
}
