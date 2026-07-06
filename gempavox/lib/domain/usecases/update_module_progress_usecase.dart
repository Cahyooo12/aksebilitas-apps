import '../../core/utils/result.dart';
import '../entities/module_progress_entity.dart';
import '../repositories/module_progress_repository.dart';

/// Use Case untuk memperbarui progres modul ketika bagian baru (section) selesai dibaca.
class UpdateModuleProgressUseCase {
  const UpdateModuleProgressUseCase(this._repository);

  final ModuleProgressRepository _repository;

  Future<Result<void>> call({
    required String userId,
    required ModuleId moduleId,
    required String sectionId,
  }) async {
    final progressResult = await _repository.getProgress(userId, moduleId);

    return progressResult.flatMapAsync((existing) async {
      final ModuleProgressEntity updated;

      if (existing != null) {
        // Jika sudah ada, tambahkan sectionId ke daftar completedSections (jika belum ada)
        if (existing.completedSections.contains(sectionId)) {
          return Result.success(null); // tidak ada perubahan
        }

        final updatedSections = [...existing.completedSections, sectionId];
        updated = existing.copyWith(
          completedSections: updatedSections,
          status: ModuleStatus.inProgress,
          lastAccessedAt: DateTime.now(),
        );
      } else {
        // Jika belum ada progres sama sekali, inisialisasi baru
        updated = ModuleProgressEntity(
          moduleId: moduleId,
          userId: userId,
          status: ModuleStatus.inProgress,
          completedSections: [sectionId],
          lastAccessedAt: DateTime.now(),
        );
      }

      return _repository.saveProgress(updated);
    });
  }
}
