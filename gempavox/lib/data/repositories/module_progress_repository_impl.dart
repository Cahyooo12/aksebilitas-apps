import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/module_progress_entity.dart';
import '../../domain/repositories/module_progress_repository.dart';
import '../local/hive_boxes.dart';

/// Implementasi ModuleProgressRepository menggunakan HiveBoxes.
class ModuleProgressRepositoryImpl implements ModuleProgressRepository {
  @override
  Future<Result<List<ModuleProgressEntity>>> getAllProgress(String userId) async {
    try {
      final list = HiveBoxes.getAllModuleProgress();
      // Filter progres milik user terkait (MVP lokal: selalu sama)
      final userList = list.where((p) => p.userId == userId).toList();
      return Result.success(userList);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil seluruh progres belajar.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<ModuleProgressEntity?>> getProgress(
    String userId,
    ModuleId moduleId,
  ) async {
    try {
      final progress = HiveBoxes.getModuleProgress(moduleId);
      if (progress != null && progress.userId != userId) {
        return Result.success(null);
      }
      return Result.success(progress);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal mengambil progres modul ${moduleId.name}.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveProgress(ModuleProgressEntity progress) async {
    try {
      await HiveBoxes.saveModuleProgress(progress);
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menyimpan progres belajar.',
          stackTrace: stack,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteProgress(String userId, ModuleId moduleId) async {
    try {
      // Di Hive: key-nya adalah nama modul
      final existing = HiveBoxes.getModuleProgress(moduleId);
      if (existing != null && existing.userId == userId) {
        // Karena HiveBoxes tidak ada deleteModuleProgress spesifik di MVP,
        // kita bisa menimpa dengan status default atau hapus via internal Hive box
        // Sederhananya, simpan progress kosong
        await HiveBoxes.saveModuleProgress(
          ModuleProgressEntity(moduleId: moduleId, userId: userId),
        );
      }
      return Result.success(null);
    } catch (e, stack) {
      return Result.failure(
        LocalStorageFailure(
          message: 'Gagal menghapus progres belajar.',
          stackTrace: stack,
        ),
      );
    }
  }
}
