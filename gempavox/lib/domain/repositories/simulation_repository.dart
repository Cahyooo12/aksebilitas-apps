import '../../core/utils/result.dart';
import '../entities/simulation_session_entity.dart';

/// Kontrak Repository untuk sesi simulasi gempa.
abstract interface class SimulationRepository {
  /// Ambil semua sesi simulasi untuk user dengan limit dan offset (pagination).
  Future<Result<List<SimulationSessionEntity>>> getAllSessions(
    String userId, {
    int limit = 20,
    int offset = 0,
  });

  /// Ambil detail sesi berdasarkan ID sesi.
  Future<Result<SimulationSessionEntity?>> getSession(String sessionId);

  /// Simpan atau update sesi simulasi.
  Future<Result<void>> saveSession(SimulationSessionEntity session);

  /// Hapus sesi simulasi lama.
  Future<Result<void>> deleteSession(String sessionId);
}
