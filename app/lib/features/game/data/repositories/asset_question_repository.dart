import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';

/// Reads the bundled sample bank (`assets/questions/questions_<lang>.json`).
///
/// Development content for offline solo play until questions are served
/// from the backend. Malformed entries are skipped rather than crashing.
class AssetQuestionRepository implements QuestionRepository, QuestionBank {
  AssetQuestionRepository({AssetBundle? bundle, Random? random})
    : _bundle = bundle ?? rootBundle,
      _random = random ?? Random();

  final AssetBundle _bundle;
  final Random _random;
  final Map<String, List<Question>> _cache = {};

  @override
  Future<List<Question>> all(String languageCode) async =>
      _cache[languageCode] ??= parse(
        await _bundle.loadString(assetPath(languageCode)),
      );

  static String assetPath(String languageCode) =>
      'assets/questions/questions_$languageCode.json';

  @override
  Future<Result<List<Question>>> fetch({
    required String languageCode,
    required int count,
    Category? category,
    Difficulty? difficulty,
  }) async {
    final List<Question> all;
    try {
      all = _cache[languageCode] ??= parse(
        await _bundle.loadString(assetPath(languageCode)),
      );
    } on Object catch (e, st) {
      return Err(UnexpectedFailure(e, st));
    }

    final pool = [
      for (final q in all)
        if (category == null || q.public.category == category) q,
    ]..shuffle(_random);

    final List<Question> picked;
    if (difficulty == null) {
      picked = pool.take(count).toList();
    } else {
      final matching = pool.where((q) => q.public.difficulty == difficulty);
      final others = pool.where((q) => q.public.difficulty != difficulty);
      picked = [...matching, ...others].take(count).toList();
    }
    return Ok([for (final q in picked) _shuffleOptions(q)]);
  }

  Question _shuffleOptions(Question q) {
    final order = List<int>.generate(q.public.options.length, (i) => i)
      ..shuffle(_random);
    final p = q.public;
    return Question(
      public: PublicQuestion(
        id: p.id,
        category: p.category,
        difficulty: p.difficulty,
        prompt: p.prompt,
        options: [for (final i in order) p.options[i]],
      ),
      correctIndex: order.indexOf(q.correctIndex),
      explanation: q.explanation,
    );
  }

  /// Parses and validates a question bank file. Public for tests.
  static List<Question> parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final items = json['questions'] as List<dynamic>;
    final out = <Question>[];
    for (final item in items.cast<Map<String, dynamic>>()) {
      final category = Category.fromKey(item['category'] as String? ?? '');
      final difficulty = Difficulty.fromKey(
        item['difficulty'] as String? ?? '',
      );
      final options = (item['options'] as List<dynamic>?)?.cast<String>();
      final correct = item['correctIndex'] as int?;
      final prompt = item['prompt'] as String?;
      final valid =
          category != null &&
          difficulty != null &&
          prompt != null &&
          prompt.isNotEmpty &&
          options != null &&
          options.length == 4 &&
          options.toSet().length == 4 &&
          correct != null &&
          correct >= 0 &&
          correct < 4;
      if (!valid) continue;
      out.add(
        Question(
          public: PublicQuestion(
            id: item['id'] as String,
            category: category,
            difficulty: difficulty,
            prompt: prompt,
            options: options,
          ),
          correctIndex: correct,
          explanation: item['explanation'] as String? ?? '',
        ),
      );
    }
    return out;
  }
}

/// Personal bests kept for the app session. Replaced by persisted storage
/// with the profile work in M3.
class InMemoryBestScoreRepository implements BestScoreRepository {
  final Map<String, int> _best = {};

  @override
  Future<int?> best(String modeKey) async => _best[modeKey];

  @override
  Future<void> save(String modeKey, int score) async {
    final current = _best[modeKey];
    if (current == null || score > current) _best[modeKey] = score;
  }
}

/// Personal bests stored on the device. Local practice scores are not
/// server-verified, so they stay local and never feed leaderboards.
class PrefsBestScoreRepository implements BestScoreRepository {
  PrefsBestScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String modeKey) => 'best.$modeKey';

  @override
  Future<int?> best(String modeKey) async => _prefs.getInt(_key(modeKey));

  @override
  Future<void> save(String modeKey, int score) async {
    final current = _prefs.getInt(_key(modeKey));
    if (current == null || score > current) {
      await _prefs.setInt(_key(modeKey), score);
    }
  }
}
