import '../../core/utils/result.dart';
import '../entities/lesson_step.dart';
import '../entities/module_progress_entity.dart';
import '../repositories/module_progress_repository.dart';

/// Use Case generik untuk memajukan tahap lesson (explanation → miniChallenge
/// → quiz) tanpa logika penilaian. Submission kuis punya use case sendiri
/// ([SubmitQuizAttemptUseCase]) karena butuh menghitung skor.
class AdvanceLessonStepUseCase {
  const AdvanceLessonStepUseCase(this._repository);

  final ModuleProgressRepository _repository;

  Future<Result<void>> call({
    required String userId,
    required ModuleId moduleId,
    required LessonStep newStep,
  }) async {
    final progressResult = await _repository.getProgress(userId, moduleId);

    return progressResult.flatMapAsync((existing) async {
      final updated = (existing ??
              ModuleProgressEntity(moduleId: moduleId, userId: userId))
          .copyWith(
        status: ModuleStatus.inProgress,
        currentStep: newStep,
        lastAccessedAt: DateTime.now(),
      );

      return _repository.saveProgress(updated);
    });
  }
}
