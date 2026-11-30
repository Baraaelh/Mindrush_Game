import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/features/game/data/repositories/asset_question_repository.dart';
import 'package:mindrush/features/game/domain/entities/category.dart';

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  final repo = AssetQuestionRepository(
    bundle: _FileBundle(),
    random: Random(1),
  );

  group('bundled sample bank', () {
    for (final lang in ['en', 'ar']) {
      test('$lang: every entry valid, 10 per category', () {
        final source = File(AssetQuestionRepository.assetPath(lang))
            .readAsStringSync();
        final questions = AssetQuestionRepository.parse(source);
        expect(questions, hasLength(60));
        for (final c in Category.values) {
          expect(
            questions.where((q) => q.public.category == c),
            hasLength(10),
            reason: c.key,
          );
        }
      });
    }

    test('English and Arabic banks have the same ids and answers', () {
      List<(String, int)> keys(String lang) => [
        for (final q in AssetQuestionRepository.parse(
          File(AssetQuestionRepository.assetPath(lang)).readAsStringSync(),
        ))
          (q.id, q.correctIndex),
      ];
      expect(keys('ar'), keys('en'));
    });
  });

  test(
    'filters by category and keeps the answer key after shuffling',
    () async {
      final result = await repo.fetch(
        languageCode: 'en',
        count: 10,
        category: Category.science,
      );
      final qs = result.valueOrNull!;
      expect(qs, hasLength(10));
      expect(qs.every((q) => q.public.category == Category.science), isTrue);
      final planet = qs.firstWhere((q) => q.id == 'sci-01');
      expect(planet.public.options[planet.correctIndex], 'Mars');
    },
  );

  test('prefers the chosen difficulty, then fills from others', () async {
    final result = await repo.fetch(
      languageCode: 'en',
      count: 6,
      category: Category.history,
      difficulty: Difficulty.hard,
    );
    final qs = result.valueOrNull!;
    expect(qs, hasLength(6));
    final hard = qs.takeWhile((q) => q.public.difficulty == Difficulty.hard);
    expect(hard.length, 3, reason: 'all 3 hard history questions come first');
  });

  test('parse skips malformed entries', () {
    const src = '''
{"questions":[
 {"id":"ok","category":"science","difficulty":"easy","prompt":"P","options":["a","b","c","d"],"correctIndex":2},
 {"id":"dup","category":"science","difficulty":"easy","prompt":"P","options":["a","a","c","d"],"correctIndex":0},
 {"id":"cat","category":"nope","difficulty":"easy","prompt":"P","options":["a","b","c","d"],"correctIndex":0},
 {"id":"idx","category":"science","difficulty":"easy","prompt":"P","options":["a","b","c","d"],"correctIndex":4}
]}''';
    final qs = AssetQuestionRepository.parse(src);
    expect(qs.map((q) => q.id), ['ok']);
  });
}
