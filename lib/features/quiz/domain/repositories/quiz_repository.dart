import '../entities/quiz_question.dart';

/// Abstract quiz repository.
abstract class QuizRepository {
  Future<List<QuizQuestion>> getQuestionsByType(String type);
  Future<List<Activity>> getActivities();
  Future<void> submitAnswer({
    required String questionId,
    required String answer,
    required bool isCorrect,
    required int xpEarned,
  });
  Future<void> updateActivityProgress(String activityId, int completedTasks);
}
