import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';

/// Kontrak Repository untuk progres belajar mitigasi.
abstract interface class ModuleProgressRepository {
  /// Ambil semua progres modul untuk user tertentu.
  Future<Result<List<ModuleProgressEntity>>> getAllProgress(String userId);

  /// Ambil progres spesifik untuk modul tertentu.
  Future<Result<ModuleProgressEntity?>> getProgress(
    String userId,
    ModuleId moduleId,
  );

  /// Simpan atau update progres modul.
  Future<Result<void>> saveProgress(ModuleProgressEntity progress);

  /// Hapus progres modul.
  Future<Result<void>> deleteProgress(String userId, ModuleId moduleId);
}
