import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../entities/simulation_session_entity.dart';
import '../repositories/simulation_repository.dart';

/// Use Case untuk menyelesaikan sesi simulasi gempa dan menghitung skor akhir.
class CompleteSimulationUseCase {
  const CompleteSimulationUseCase(this._repository);

  final SimulationRepository _repository;

  Future<Result<SimulationSessionEntity>> call({
    required String sessionId,
    required SimulationOutcome outcome,
    required int correctDecisions,
    required int totalDecisions,
    required List<String> decisions,
  }) async {
    final sessionResult = await _repository.getSession(sessionId);

    return sessionResult.flatMapAsync((session) async {
      if (session == null) {
        return Result.failure(
          const ValidationFailure(
            message: 'Sesi simulasi tidak ditemukan.',
            field: 'sessionId',
          ),
        );
      }

      final now = DateTime.now();
      final duration = session.startedAt != null
          ? now.difference(session.startedAt!).inSeconds
          : 0;

      final updatedSession = session.copyWith(
        outcome: outcome,
        correctDecisions: correctDecisions,
        totalDecisions: totalDecisions,
        decisions: decisions,
        durationSeconds: duration,
        endedAt: now,
      );

      final saveResult = await _repository.saveSession(updatedSession);
      return saveResult.map((_) => updatedSession);
    });
  }
}

