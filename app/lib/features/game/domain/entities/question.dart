import 'category.dart';

/// A question as the client may see it before answering: no correct answer.
///
/// Gameplay UI only ever receives this type (BRD 11: never expose the answer
/// before submission). The correct index travels separately and is revealed
/// in [Reveal].
class PublicQuestion {
  const PublicQuestion({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.prompt,
    required this.options,
  });

  final String id;
  final Category category;
  final Difficulty difficulty;
  final String prompt;

  /// Exactly four options, in display order.
  final List<String> options;
}

/// A question with its answer key. Only engines and repositories hold this.
class Question {
  const Question({
    required this.public,
    required this.correctIndex,
    required this.explanation,
  });

  final PublicQuestion public;
  final int correctIndex;

  /// Short fact shown after the answer is revealed.
  final String explanation;

  String get id => public.id;
}
