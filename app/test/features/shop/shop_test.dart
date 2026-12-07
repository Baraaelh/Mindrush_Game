import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/mindrush_app.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/core/ui/material.dart';
import 'package:mindrush/features/profile/data/firestore_profile_repository.dart';
import 'package:mindrush/features/profile/domain/player_profile.dart';
import 'package:mindrush/features/shop/domain/cosmetics.dart';
import 'package:mindrush/features/shop/presentation/shop_page.dart';
import 'package:mindrush/shared/widgets/mr_avatar.dart';

import '../../helpers/fakes.dart';

void main() {
  group('catalog', () {
    test('ids are unique and prices match firestore.rules', () {
      final ids = Cosmetics.all.map((i) => i.id).toList();
      expect(ids.toSet().length, ids.length);
      final rules = File('../firebase/firestore.rules').readAsStringSync();
      final table = RegExp(r"'((?:avatar|frame):\w+)': (\d+)")
          .allMatches(rules)
          .map((m) => MapEntry(m[1]!, int.parse(m[2]!)));
      expect(Map.fromEntries(table), {
        for (final i in Cosmetics.all) i.id: i.price,
      });
    });

    test('free avatars and no frame are always owned', () {
      const p = PlayerProfile(
        uid: 'u',
        displayName: 'Lina',
        avatar: AvatarKey.orbit,
        unlocked: ['frame:gold'],
      );
      expect(Cosmetics.ownsAvatar(p, AvatarKey.wave), isTrue);
      expect(Cosmetics.ownsAvatar(p, AvatarKey.crown), isFalse);
      expect(Cosmetics.ownsFrame(p, FrameKey.none), isTrue);
      expect(Cosmetics.ownsFrame(p, FrameKey.gold), isTrue);
      expect(Cosmetics.ownsFrame(p, FrameKey.spectrum), isFalse);
      expect(Cosmetics.isEquipped(p, Cosmetics.frameTab.first), isTrue);
    });
  });

  group('FirestoreProfileRepository.unlock', () {
    late FakeFirebaseFirestore db;
    late FirestoreProfileRepository repo;
    final nova = Cosmetics.forAvatar(AvatarKey.nova)!;

    setUp(() async {
      db = FakeFirebaseFirestore();
      repo = FirestoreProfileRepository(firestore: db);
      await db.collection('users').doc('u1').set({
        'displayName': 'Lina',
        'avatarKey': 'orbit',
        'coins': 400,
        'unlocked': ['frame:violet'],
      });
    });

    Future<Map<String, dynamic>> doc() async =>
        (await db.collection('users').doc('u1').get()).data()!;

    test('takes the price and appends the item', () async {
      expect((await repo.unlock('u1', nova)).isOk, isTrue);
      final d = await doc();
      expect(d['coins'], 100);
      expect(d['unlocked'], ['frame:violet', 'avatar:nova']);
    });

    test('rejects items already owned or too expensive', () async {
      final owned = await repo.unlock(
        'u1',
        Cosmetics.forFrame(FrameKey.violet)!,
      );
      expect(
        (owned as Err).failure,
        isA<RejectedFailure>().having((f) => f.code, 'code', 'already-owned'),
      );
      final pricey = await repo.unlock(
        'u1',
        Cosmetics.forAvatar(AvatarKey.crown)!,
      );
      expect(
        (pricey as Err).failure,
        isA<RejectedFailure>().having(
          (f) => f.code,
          'code',
          'not-enough-coins',
        ),
      );
      expect((await doc())['coins'], 400);
    });

    test('equips a frame and reads it back', () async {
      await repo.update('u1', frame: FrameKey.violet);
      final p = FirestoreProfileRepository.fromMap('u1', await doc());
      expect(p.frame, FrameKey.violet);
      expect(p.unlocked, ['frame:violet']);
    });
  });

  group('shop screen', () {
    late InMemoryProfileRepository profiles;

    tearDown(Get.reset);

    Future<void> launch(WidgetTester t, {int coins = 1250}) async {
      t.view.physicalSize = const Size(390 * 3, 844 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      profiles = InMemoryProfileRepository()
        ..put(
          PlayerProfile(
            uid: signedInGuest.uid,
            displayName: 'Lina',
            avatar: AvatarKey.orbit,
            coins: coins,
          ),
        );
      await t.pumpWidget(
        MindRushApp(
          settings: AppSettingsController(),
          services: fakeServices(
            auth: FakeAuthRepository(signedIn: signedInGuest),
            profiles: profiles,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('coin-pill')));
      await t.pumpAndSettle();
      expect(find.byType(ShopPage), findsOneWidget);
    }

    PlayerProfile me() => profiles.docs[signedInGuest.uid]!;

    Future<void> tapItem(WidgetTester t, String id) async {
      final item = find.byKey(Key('shop-item-$id'));
      await t.scrollUntilVisible(item, 200);
      await t.ensureVisible(item);
      await t.pumpAndSettle();
      await t.tap(item);
      await t.pumpAndSettle();
    }

    Future<void> tapAction(WidgetTester t) async {
      final action = find.byKey(const Key('shop-action'));
      await t.scrollUntilVisible(action, -200);
      await t.ensureVisible(action);
      await t.pumpAndSettle();
      await t.tap(action, warnIfMissed: false);
      await t.pumpAndSettle();
    }

    testWidgets('buy an avatar: coins go down and it is equipped', (t) async {
      await launch(t);
      await tapItem(t, 'avatar:crown');
      expect(find.text('Unlock for 1,200'), findsOneWidget);

      await tapAction(t);
      expect(find.text('Unlock Crown?'), findsOneWidget);
      await t.tap(find.byKey(const Key('shop-confirm')));
      await t.pumpAndSettle();

      expect(me().coins, 50);
      expect(me().unlocked, ['avatar:crown']);
      expect(me().avatar, AvatarKey.crown);
      expect(find.text('Crown unlocked'), findsOneWidget);
    });

    testWidgets('a frame you cannot afford shows what is missing', (t) async {
      await launch(t, coins: 50);
      await t.tap(find.text('Frames'));
      await t.pumpAndSettle();
      await tapItem(t, 'frame:gold');
      expect(find.text('Need 550 more coins'), findsOneWidget);
      await tapAction(t);
      expect(me().coins, 50);
      expect(me().unlocked, isEmpty);
    });

    testWidgets('free and owned items are equipped without paying', (t) async {
      await launch(t);
      await tapItem(t, 'avatar:wave');
      expect(find.text('Equip'), findsOneWidget);
      await tapAction(t);
      expect(me().avatar, AvatarKey.wave);
      expect(me().coins, 1250);
      expect(find.text('Equipped'), findsWidgets);
    });
  });
}
