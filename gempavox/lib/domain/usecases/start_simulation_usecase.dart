import '../../core/utils/result.dart';
import '../../core/utils/uuid_generator.dart';
import '../entities/simulation_session_entity.dart';
import '../repositories/simulation_repository.dart';

/// Use Case untuk memulai sesi simulasi gempa yang baru.
class StartSimulationUseCase {
  const StartSimulationUseCase(this._repository);

  final SimulationRepository _repository;

  Future<Result<SimulationSessionEntity>> call({
    required String userId,
    required SimulationLevel level,
  }) async {
    final session = SimulationSessionEntity(
      id: UuidGenerator.generate(),
      userId: userId,
      level: level,
      startedAt: DateTime.now(),
      decisions: const [],
      correctDecisions: 0,
      totalDecisions: 0,
      durationSeconds: 0,
    );

    final saveResult = await _repository.saveSession(session);
    return saveResult.map((_) => session);
  }
}
