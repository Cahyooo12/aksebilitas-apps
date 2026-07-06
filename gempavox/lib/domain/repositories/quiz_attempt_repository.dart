import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';
import '../entities/quiz_attempt_entity.dart';

/// Kontrak Repository untuk percobaan kuis modul.
abstract interface class QuizAttemptRepository {
  /// Simpan atau update satu percobaan kuis.
  Future<Result<void>> saveAttempt(QuizAttemptEntity attempt);

  /// Ambil detail percobaan berdasarkan ID.
  Future<Result<QuizAttemptEntity?>> getAttempt(String attemptId);

  /// Ambil seluruh percobaan kuis untuk [moduleId] milik [userId].
  Future<Result<List<QuizAttemptEntity>>> getAttemptsForModule(
    String userId,
    ModuleId moduleId,
  );
}
