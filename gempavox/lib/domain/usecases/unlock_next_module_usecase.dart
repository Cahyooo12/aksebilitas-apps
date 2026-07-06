import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';
import '../repositories/module_progress_repository.dart';

/// Use Case untuk membuka modul berikutnya setelah modul sebelumnya selesai.
class UnlockNextModuleUseCase {
  const UnlockNextModuleUseCase(this._repository);

  final ModuleProgressRepository _repository;

  /// Membuka modul berikutnya di urutan enum ModuleId.
  ///
  /// Mengembalikan `Result.success(true)` jika berhasil unlock modul berikutnya,
  /// atau `Result.success(false)` jika tidak ada modul berikutnya (semua modul selesai).
  Future<Result<bool>> call({
    required String userId,
    required ModuleId completedModuleId,
  }) async {
    final nextModule = _getNextModule(completedModuleId);
    if (nextModule == null) {
      return Result.success(false); // Semua modul sudah selesai
    }

    final nextProgressResult = await _repository.getProgress(userId, nextModule);

    return nextProgressResult.flatMapAsync((existing) async {
      // Jika modul berikutnya sudah pernah di-unlock / dimulai, abaikan
      if (existing != null) {
        return Result.success(false);
      }

      // Buat data progres awal untuk modul berikutnya (status: notStarted)
      final newProgress = ModuleProgressEntity(
        moduleId: nextModule,
        userId: userId,
        status: ModuleStatus.notStarted,
        lastAccessedAt: DateTime.now(),
      );

      final saveResult = await _repository.saveProgress(newProgress);
      return saveResult.map((_) => true);
    });
  }

  /// Cari modul berikutnya dari enum.
  ModuleId? _getNextModule(ModuleId current) {
    final index = ModuleId.values.indexOf(current);
    if (index >= 0 && index < ModuleId.values.length - 1) {
      return ModuleId.values[index + 1];
    }
    return null;
  }
}
