import '../../core/utils/result.dart';
import '../../core/utils/uuid_generator.dart';
import '../entities/lesson_step.dart';
import '../entities/module_progress_entity.dart';
import '../entities/question_entity.dart';
import '../entities/quiz_attempt_entity.dart';
import '../repositories/module_progress_repository.dart';
import '../repositories/quiz_attempt_repository.dart';

/// Use Case untuk menilai dan menyimpan hasil pengerjaan kuis modul.
///
/// Menghitung skor, menyimpan [QuizAttemptEntity], lalu mengaktifkan
/// `ModuleProgressEntity.quizScore` (sebelumnya field mati) dan memajukan
/// `currentStep` ke [LessonStep.evaluation].
class SubmitQuizAttemptUseCase {
  const SubmitQuizAttemptUseCase(
    this._quizAttemptRepository,
    this._moduleProgressRepository,
  );

  final QuizAttemptRepository _quizAttemptRepository;
  final ModuleProgressRepository _moduleProgressRepository;

  /// Skor minimum (persen) untuk dinyatakan lulus kuis.
  static const int passThreshold = 70;

  Future<Result<QuizAttemptEntity>> call({
    required String userId,
    required ModuleId moduleId,
    required List<QuestionEntity> questions,
    required List<int?> answers,
    required DateTime startedAt,
  }) async {
    final total = questions.length;
    var correct = 0;
    for (var i = 0; i < total; i++) {
      final selected = i < answers.length ? answers[i] : null;
      if (selected != null && selected == questions[i].correctOptionIndex) {
        correct++;
      }
    }
    final score = total == 0 ? 0 : ((correct / total) * 100).round();
    final passed = score >= passThreshold;

    final attempt = QuizAttemptEntity(
      id: UuidGenerator.generate(),
      userId: userId,
      moduleId: moduleId,
      answers: answers,
      score: score,
      passed: passed,
      startedAt: startedAt,
      completedAt: DateTime.now(),
    );

    final saveAttemptResult = await _quizAttemptRepository.saveAttempt(attempt);

    return saveAttemptResult.flatMapAsync((_) async {
      final progressResult =
          await _moduleProgressRepository.getProgress(userId, moduleId);

      return progressResult.flatMapAsync((existing) async {
        final updated = (existing ??
                ModuleProgressEntity(moduleId: moduleId, userId: userId))
            .copyWith(
          status: ModuleStatus.inProgress,
          quizScore: score,
          currentStep: LessonStep.evaluation,
          lastQuizAttemptId: attempt.id,
          lastAccessedAt: DateTime.now(),
        );

        final saveProgressResult =
            await _moduleProgressRepository.saveProgress(updated);
        return saveProgressResult.map((_) => attempt);
      });
    });
  }
}
