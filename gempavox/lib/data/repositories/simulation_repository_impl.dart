import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/simulation_session_entity.dart';
import '../../domain/repositories/simulation_repository.dart';
import '../local/hive_boxes.dart';

/// Implementasi SimulationRepository menggunakan HiveBoxes.
class SimulationRepositoryImpl implements SimulationRepository {
  @override
  Future<Result<List<SimulationSessionEntity>>> getAllSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final list = HiveBoxes.getAllSessions(limit: limit, offset: offset);
      final userSessions = list.where((s) => s.userId == userId).toList();
      return Result.success(userSessions);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil riwayat sesi simulasi.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<SimulationSessionEntity?>> getSession(String sessionId) async {
    try {
      final session = HiveBoxes.getSession(sessionId);
      return Result.success(session);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil detail sesi simulasi.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveSession(SimulationSessionEntity session) async {
    try {
      await HiveBoxes.saveSession(session);
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menyimpan sesi simulasi.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteSession(String sessionId) async {
    try {
      await HiveBoxes.deleteSession(sessionId);
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menghapus sesi simulasi.',
          stackTrace: stack,
        ),
      );
    }
  }
}
