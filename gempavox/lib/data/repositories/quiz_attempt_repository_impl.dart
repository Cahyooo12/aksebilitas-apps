import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/entities/quiz_attempt_entity.dart';
import '../../domain/repositories/quiz_attempt_repository.dart';
import '../local/hive_boxes.dart';

/// Implementasi QuizAttemptRepository menggunakan HiveBoxes.
class QuizAttemptRepositoryImpl implements QuizAttemptRepository {
  @override
  Future<Result<void>> saveAttempt(QuizAttemptEntity attempt) async {
    try {
      await HiveBoxes.saveQuizAttempt(attempt);
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menyimpan hasil kuis.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<QuizAttemptEntity?>> getAttempt(String attemptId) async {
    try {
      final attempt = HiveBoxes.getQuizAttempt(attemptId);
      return Result.success(attempt);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil hasil kuis.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<List<QuizAttemptEntity>>> getAttemptsForModule(
    String userId,
    ModuleId moduleId,
  ) async {
    try {
      final attempts = HiveBoxes.getAttemptsForModule(userId, moduleId);
      return Result.success(attempts);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil riwayat kuis modul ${moduleId.name}.',
          stackTrace: stack,
        ),
      );
    }
  }
}
