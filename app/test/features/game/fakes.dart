import 'package:mindrush/core/errors/result.dart';
import 'package:mindrush/features/game/domain/entities/category.dart';
import 'package:mindrush/features/game/domain/entities/question.dart';
import 'package:mindrush/features/game/domain/repositories/question_repository.dart';

Question fakeQuestion(int i, {int correct = 1}) => Question(
  public: PublicQuestion(
    id: 'q$i',
    category: Category.science,
    difficulty: Difficulty.medium,
    prompt: 'Question $i?',
    options: const ['A', 'B', 'C', 'D'],
  ),
  correctIndex: correct,
  explanation: 'Because $i.',
);

class FakeQuestionRepository implements QuestionRepository {
  FakeQuestionRepository(this.questions);
  final List<Question> questions;
  int calls = 0;

  @override
  Future<Result<List<Question>>> fetch({
    required String languageCode,
    required int count,
    Category? category,
    Difficulty? difficulty,
  }) async {
    calls++;
    return Ok(questions.take(count).toList());
  }
}
