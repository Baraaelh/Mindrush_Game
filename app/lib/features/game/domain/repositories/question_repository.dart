import '../../../../core/errors/result.dart';
import '../entities/category.dart';
import '../entities/question.dart';

abstract interface class QuestionRepository {
  /// Up to [count] questions in random order. Options are already shuffled.
  ///
  /// When [difficulty] is set and there are not enough matching questions,
  /// the rest are filled from other difficulties of the same category.
  Future<Result<List<Question>>> fetch({
    required String languageCode,
    required int count,
    Category? category,
    Difficulty? difficulty,
  });
}

/// Stores the best solo score per mode.
abstract interface class BestScoreRepository {
  Future<int?> best(String modeKey);
  Future<void> save(String modeKey, int score);
}
