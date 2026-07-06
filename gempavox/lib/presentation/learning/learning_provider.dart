import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/entities/module_progress_entity.dart';

/// Provider state untuk LearningScreen.
///
/// Menggunakan FutureProvider agar otomatis menampilkan
/// loading / error / data states di UI.
final learningProgressProvider =
    FutureProvider.autoDispose<List<ModuleProgressEntity>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final useCase = ref.watch(getAllModuleProgressUseCaseProvider);
  final result = await useCase.call(userId);
  return result.fold(
    onSuccess: (data) {
      // Jika belum ada data, buat entry default untuk modul pertama
      if (data.isEmpty) {
        return [
          ModuleProgressEntity(
            moduleId: ModuleId.whatIsEarthquake,
            userId: userId,
            status: ModuleStatus.notStarted,
          ),
        ];
      }
      return data;
    },
    onFailure: (failure) => throw failure as Object,
  );
});

/// Cek apakah modul [moduleId] sudah unlock berdasarkan progress list.
bool isModuleUnlocked(
  List<ModuleProgressEntity> allProgress,
  ModuleId moduleId,
) {
  // Modul pertama selalu unlock
  if (moduleId == ModuleId.whatIsEarthquake) return true;

  // Cek apakah ada entry progress untuk modul ini (berarti sudah unlock)
  final hasEntry = allProgress.any((p) => p.moduleId == moduleId);
  if (hasEntry) return true;

  // Cek apakah modul sebelumnya sudah completed
  final prevModuleIndex = ModuleId.values.indexOf(moduleId) - 1;
  if (prevModuleIndex < 0) return true;

  final prevModule = ModuleId.values[prevModuleIndex];
  final prevProgress = allProgress
      .where((p) => p.moduleId == prevModule)
      .firstOrNull;

  return prevProgress?.isCompleted ?? false;
}

/// Status progress modul untuk UI.
ModuleStatus getModuleStatus(
  List<ModuleProgressEntity> allProgress,
  ModuleId moduleId,
) {
  final entry = allProgress
      .where((p) => p.moduleId == moduleId)
      .firstOrNull;
  return entry?.status ?? ModuleStatus.notStarted;
}
